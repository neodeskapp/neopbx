package discordfake

import (
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"encoding/binary"
	"fmt"
	"log/slog"
	"os"
	"strconv"
	"strings"
	"sync"
	"time"

	"github.com/thomas-vilte/mls-go/ciphersuite"
	"github.com/thomas-vilte/mls-go/credentials"
	"github.com/thomas-vilte/mls-go/framing"
	"github.com/thomas-vilte/mls-go/group"
	"github.com/thomas-vilte/mls-go/keypackages"
)

// member is someone in a call: the bot's connection or a fake speaker.
type member interface {
	userID() string
	sendJSON(op int, d any)
	sendBinary(op int, payload []byte)
}

// call is one voice channel on a voice server. The fake plays the voice
// gateway's part in DAVE (docs: Discord's DAVE protocol, "Voice gateway
// responsibilities"): it is the MLS group's only external sender, sends
// Add and Remove proposals, picks the first commit of an epoch and
// announces it, hands out welcomes, and executes a transition when every
// member is ready. Joins and leaves are handled one at a time.
type call struct {
	v       *voiceServer
	guild   string
	channel string

	events chan func()
	quit   chan struct{}
	once   sync.Once

	mu       sync.Mutex
	members  map[string]member
	speakers map[string]*Speaker
	botc     *botConn

	// The group, owned by the loop.
	groupID []byte
	ext     *ecdsa.PrivateKey
	extPkg  []byte
	inGroup map[string]bool
	leaves  map[string]uint32
	epoch   uint64
	kps     map[string][]byte
	queue   []string
	pending *transition
	nextTID uint16
	// Transitions counts the executed transitions, for tests.
	transitions int
}

type transition struct {
	id        uint16
	adds      []string
	committed bool
	waiting   map[string]bool
	timer     *time.Timer
}

func newCall(v *voiceServer, guild, channel string) *call {
	ext, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	pub, _ := ext.PublicKey.ECDH()
	id, _ := strconv.ParseUint(channel, 10, 64)
	gid := make([]byte, 8)
	binary.BigEndian.PutUint64(gid, id)
	c := &call{v: v, guild: guild, channel: channel, events: make(chan func(), 1024), quit: make(chan struct{}),
		members: map[string]member{}, speakers: map[string]*Speaker{}, groupID: gid, ext: ext,
		inGroup: map[string]bool{}, leaves: map[string]uint32{}, kps: map[string][]byte{}, nextTID: 1}
	c.extPkg = append(vl(pub.Bytes()), credentials.NewBasicCredentialFromUint64(1).Marshal()...)
	go c.loop()
	return c
}

// vl writes an MLS variable-length vector.
func vl(b []byte) []byte {
	n := len(b)
	var h []byte
	switch {
	case n < 1<<6:
		h = []byte{byte(n)}
	case n < 1<<14:
		h = []byte{0x40 | byte(n>>8), byte(n)}
	default:
		h = []byte{0x80 | byte(n>>24), byte(n >> 16), byte(n >> 8), byte(n)}
	}
	return append(h, b...)
}

func (c *call) loop() {
	for {
		select {
		case <-c.quit:
			return
		case fn := <-c.events:
			fn()
		}
	}
}

func (c *call) post(fn func()) {
	select {
	case c.events <- fn:
	case <-c.quit:
	}
}

func (c *call) stop() { c.once.Do(func() { close(c.quit) }) }

func (c *call) bot() *botConn {
	c.mu.Lock()
	defer c.mu.Unlock()
	return c.botc
}

func (c *call) speakerList() []*Speaker {
	c.mu.Lock()
	defer c.mu.Unlock()
	out := make([]*Speaker, 0, len(c.speakers))
	for _, s := range c.speakers {
		out = append(out, s)
	}
	return out
}

func (c *call) member(u string) member {
	c.mu.Lock()
	defer c.mu.Unlock()
	return c.members[u]
}

func (c *call) others(u string) []member {
	c.mu.Lock()
	defer c.mu.Unlock()
	var out []member
	for id, m := range c.members {
		if id != u {
			out = append(out, m)
		}
	}
	return out
}

// join adds a member; the external sender package follows, and the
// member answers with its key package.
func (c *call) join(m member) {
	c.post(func() {
		u := m.userID()
		c.mu.Lock()
		c.members[u] = m
		if b, ok := m.(*botConn); ok {
			c.botc = b
		}
		if s, ok := m.(*Speaker); ok {
			c.speakers[u] = s
		}
		var others []string
		for id := range c.members {
			if id != u {
				others = append(others, id)
			}
		}
		speakers := make([]*Speaker, 0, len(c.speakers))
		for _, s := range c.speakers {
			speakers = append(speakers, s)
		}
		bot := c.botc
		c.mu.Unlock()
		for _, o := range c.others(u) {
			o.sendJSON(11, map[string]any{"user_ids": []string{u}})
		}
		if len(others) > 0 {
			m.sendJSON(11, map[string]any{"user_ids": others})
		}
		if bot != nil {
			for _, s := range speakers {
				if s.UserID == u || m == member(bot) {
					bot.sendJSON(5, map[string]any{"user_id": s.UserID, "ssrc": s.ssrc, "speaking": 1})
				}
			}
		}
		m.sendBinary(25, c.extPkg)
		if c.kps[u] != nil && !c.inGroup[u] {
			c.queue = append(c.queue, u)
			c.process()
		}
	})
}

// leave takes a member out.
func (c *call) leave(u string) {
	c.post(func() { c.leaveNow(u) })
}

func (c *call) leaveNow(u string) {
	c.mu.Lock()
	_, was := c.members[u]
	delete(c.members, u)
	delete(c.speakers, u)
	if c.botc != nil && u == BotUserID {
		c.botc = nil
	}
	c.mu.Unlock()
	if !was {
		return
	}
	for _, o := range c.others(u) {
		o.sendJSON(13, map[string]any{"user_id": u})
	}
	delete(c.kps, u)
	for i, q := range c.queue {
		if q == u {
			c.queue = append(c.queue[:i], c.queue[i+1:]...)
			break
		}
	}
	c.dropFromGroup(u)
	c.process()
}

// dropFromGroup removes u from the MLS group: a Remove proposal to the
// others, or the sole member reset when one is left.
func (c *call) dropFromGroup(u string) {
	if !c.inGroup[u] {
		return
	}
	leaf := c.leaves[u]
	delete(c.inGroup, u)
	delete(c.leaves, u)
	if c.pending != nil {
		if c.pending.timer != nil {
			c.pending.timer.Stop()
		}
		for _, a := range c.pending.adds {
			if a != u && c.kps[a] != nil && !c.inGroup[a] {
				c.queue = append(c.queue, a)
			}
		}
		c.pending = nil
	}
	switch len(c.inGroup) {
	case 0:
		c.epoch = 0
	case 1:
		var last string
		for id := range c.inGroup {
			last = id
		}
		c.inGroup, c.leaves, c.epoch = map[string]bool{}, map[string]uint32{}, 0
		if m := c.member(last); m != nil {
			// Sole member reset: a new group, a new key package.
			m.sendJSON(24, map[string]any{"epoch": 1, "protocol_version": 1})
			m.sendBinary(25, c.extPkg)
		}
	default:
		prop := c.proposal(group.NewRemoveProposal(group.LeafNodeIndex(leaf)))
		if prop == nil {
			return
		}
		c.pending = &transition{}
		c.armTimeout(c.pending)
		batch := append([]byte{0}, vl(prop)...)
		for id := range c.inGroup {
			if m := c.member(id); m != nil {
				m.sendBinary(27, batch)
			}
		}
	}
}

func (c *call) keyPackage(u string, kp []byte) {
	c.post(func() {
		c.kps[u] = append([]byte(nil), kp...)
		if c.member(u) == nil {
			// A speaker's key package can overtake its join; join
			// queues it.
			return
		}
		for _, q := range c.queue {
			if q == u {
				return
			}
		}
		c.queue = append(c.queue, u)
		c.process()
	})
}

// process starts the next join.
func (c *call) process() {
	dbg("process", "queue", c.queue, "pending", c.pending != nil, "inGroup", c.inGroup, "epoch", c.epoch)
	for c.pending == nil && len(c.queue) > 0 {
		u := c.queue[0]
		c.queue = c.queue[1:]
		m := c.member(u)
		kp := c.kps[u]
		if m == nil || kp == nil || c.inGroup[u] {
			continue
		}
		if len(c.inGroup) == 0 {
			c.inGroup[u], c.leaves[u], c.epoch = true, 0, 0
			m.sendJSON(21, map[string]any{"transition_id": 0, "protocol_version": 1})
			continue
		}
		key, err := keypackages.UnmarshalKeyPackage(kp)
		if err != nil {
			dbg("bad key package", "err", err)
			continue
		}
		prop := c.proposal(group.NewAddProposal(key))
		if prop == nil {
			dbg("no proposal")
			continue
		}
		dbg("add proposal", "user", u)
		c.pending = &transition{adds: []string{u}}
		c.armTimeout(c.pending)
		batch := append([]byte{0}, vl(prop)...)
		for id := range c.inGroup {
			if mm := c.member(id); mm != nil {
				mm.sendBinary(27, batch)
			}
		}
	}
}

// armTimeout gives up a transition that stalls.
func (c *call) armTimeout(t *transition) {
	t.timer = time.AfterFunc(5*time.Second, func() {
		c.post(func() {
			if c.pending != t {
				return
			}
			if t.committed {
				c.execute()
				return
			}
			c.pending = nil
			c.queue = append(c.queue, t.adds...)
			c.process()
		})
	})
}

// proposal signs a proposal as the external sender for the current epoch.
func (c *call) proposal(p *group.Proposal) []byte {
	content := framing.FramedContent{
		GroupID:           c.groupID,
		Epoch:             c.epoch,
		Sender:            framing.Sender{Type: framing.SenderTypeExternal, SenderIndex: 0},
		AuthenticatedData: []byte{},
		Body:              framing.ProposalBody{Data: group.ProposalMarshal(p)},
	}
	pm, err := framing.NewPublicMessage(content, ciphersuite.NewSignaturePrivateKey(c.ext), nil, nil, ciphersuite.MLS128DHKEMP256)
	if err != nil {
		return nil
	}
	return framing.NewMLSMessagePublic(pm).Marshal()
}

// commitWelcome takes a member's commit (and welcome); the first for the
// current epoch wins.
func (c *call) commitWelcome(u string, payload []byte) {
	payload = append([]byte(nil), payload...)
	c.post(func() {
		t := c.pending
		dbg("commit in", "from", u, "pending", t != nil, "committed", t != nil && t.committed, "in", c.inGroup[u], "len", len(payload))
		if t == nil || t.committed || !c.inGroup[u] {
			return
		}
		msg, commit := splitCommit(payload)
		if msg == nil || msg.PublicMessage == nil || msg.PublicMessage.Content.Epoch != c.epoch {
			dbg("commit refused", "epoch", c.epoch)
			return
		}
		dbg("commit", "from", u)
		welcome := payload[len(commit):]
		if len(t.adds) > 0 && len(welcome) == 0 {
			return
		}
		t.committed = true
		t.id = c.nextTID
		c.nextTID++
		if c.nextTID == 0 {
			c.nextTID = 1
		}
		tid := make([]byte, 2)
		binary.BigEndian.PutUint16(tid, t.id)
		for id := range c.inGroup {
			if m := c.member(id); m != nil {
				m.sendBinary(29, append(append([]byte(nil), tid...), commit...))
			}
		}
		c.epoch++
		for _, a := range t.adds {
			c.inGroup[a] = true
			c.leaves[a] = c.freeLeaf(a)
			if m := c.member(a); m != nil {
				m.sendBinary(30, append(append([]byte(nil), tid...), welcome...))
			}
		}
		t.waiting = map[string]bool{}
		for id := range c.inGroup {
			t.waiting[id] = true
		}
	})
}

func (c *call) freeLeaf(self string) uint32 {
	used := map[uint32]bool{}
	for id, l := range c.leaves {
		if id != self {
			used[l] = true
		}
	}
	for i := uint32(0); ; i++ {
		if !used[i] {
			return i
		}
	}
}

func (c *call) transitionReady(u string, tid uint16) {
	c.post(func() {
		dbg("ready", "user", u, "tid", tid)
		t := c.pending
		if t == nil || !t.committed || t.id != tid {
			return
		}
		delete(t.waiting, u)
		if len(t.waiting) == 0 {
			c.execute()
		}
	})
}

func (c *call) execute() {
	t := c.pending
	if t == nil {
		return
	}
	if t.timer != nil {
		t.timer.Stop()
	}
	for id := range c.inGroup {
		if m := c.member(id); m != nil {
			m.sendJSON(22, map[string]any{"transition_id": t.id})
		}
	}
	c.pending = nil
	c.transitions++
	c.process()
}

// invalid: a member could not process a commit or welcome; it is removed
// and added again with its next key package.
func (c *call) invalid(u string, tid uint16) {
	c.post(func() {
		delete(c.kps, u)
		c.dropFromGroup(u)
		c.process()
	})
}

// botGone runs when the bot's websocket closed; without a resume within
// five seconds the bot leaves the call.
func (c *call) botGone(b *botConn, ws any) {
	time.AfterFunc(5*time.Second, func() {
		b.mu.Lock()
		same := any(b.ws) == ws
		b.mu.Unlock()
		if same {
			c.leave(BotUserID)
		}
	})
}

// botAudio hands a frame the bot sent to every speaker.
func (c *call) botAudio(frame []byte) {
	for _, s := range c.speakerList() {
		s.receive(frame)
	}
}

// splitCommit finds the commit at the start of a commit-and-welcome
// message. The parser does not accept the welcome behind the commit, so
// the welcome is found from its shape instead: the cipher suite (2) and
// two vectors (the secrets and the encrypted group info) that end exactly
// at the end of the message. The commit before it must then parse.
func splitCommit(payload []byte) (*framing.MLSMessage, []byte) {
	if msg, err := framing.UnmarshalMLSMessage(payload); err == nil && len(msg.Marshal()) == len(payload) {
		return msg, payload
	}
	for p := 16; p+2 < len(payload); p++ {
		if payload[p] != 0 || payload[p+1] != 2 {
			continue
		}
		q, ok := skipVL(payload, p+2)
		if !ok {
			continue
		}
		if q, ok = skipVL(payload, q); !ok || q != len(payload) {
			continue
		}
		if msg, err := framing.UnmarshalMLSMessage(payload[:p]); err == nil {
			return msg, payload[:p]
		}
	}
	return nil, nil
}

// skipVL returns the offset after the variable-length vector at i.
func skipVL(b []byte, i int) (int, bool) {
	if i >= len(b) {
		return 0, false
	}
	var n, h int
	switch b[i] >> 6 {
	case 0:
		n, h = int(b[i]&0x3f), 1
	case 1:
		if i+2 > len(b) {
			return 0, false
		}
		n, h = int(b[i]&0x3f)<<8|int(b[i+1]), 2
	case 2:
		if i+4 > len(b) {
			return 0, false
		}
		n, h = int(b[i]&0x3f)<<24|int(b[i+1])<<16|int(b[i+2])<<8|int(b[i+3]), 4
	default:
		return 0, false
	}
	if i+h+n > len(b) {
		return 0, false
	}
	return i + h + n, true
}

var dbgOn = os.Getenv("DISCORD_FAKE_LOG") != ""

func dbg(msg string, args ...any) {
	if dbgOn {
		slog.Info("fake: "+msg, args...)
	}
}

// Debug describes the calls' groups, for test failures.
func (f *Fake) Debug() string {
	var out []string
	for _, v := range f.voices {
		v.mu.Lock()
		calls := make([]*call, 0, len(v.calls))
		for _, c := range v.calls {
			calls = append(calls, c)
		}
		v.mu.Unlock()
		for _, c := range calls {
			done := make(chan string, 1)
			c.post(func() {
				done <- fmt.Sprintf("voice %d channel %s: epoch %d, members %v, queue %v, pending %v, transitions %d", v.idx, c.channel, c.epoch, c.inGroup, c.queue, c.pending != nil, c.transitions)
			})
			select {
			case s := <-done:
				out = append(out, s)
			case <-time.After(time.Second):
				out = append(out, "call loop stuck")
			}
		}
	}
	return strings.Join(out, "; ")
}
