package discord

import (
	"context"
	"encoding/binary"
	"errors"
	"fmt"
	"math/rand/v2"
	"net"
	"sync"
	"sync/atomic"
	"time"
)

// Reason says why a link ended.
type Reason string

// The reasons.
const (
	// ReasonClosed: the phone system closed it (the last caller left).
	ReasonClosed Reason = "closed"
	// ReasonBotRemoved: someone took the bot out of the channel or the
	// server, deleted the channel, or the admin removed the bot.
	ReasonBotRemoved Reason = "bot_removed"
	// ReasonLost: the connection to Discord's voice server broke and
	// joining again failed.
	ReasonLost Reason = "lost"
)

// LinkRequest names the channel to join.
type LinkRequest struct {
	BotID     int64
	GuildID   string
	ChannelID string
	// Nick is the bot's nickname in the server while it is in the
	// channel: it says that a phone is connected.
	Nick string
	// AsteriskHost is the address the bridge listens on for Asterisk's
	// audio; "" is 127.0.0.1.
	AsteriskHost string
}

// Link is the bot in one voice channel, bridged to a mixing bridge in
// Asterisk through one external media channel: Asterisk sends the mix of
// the callers there and plays what the bridge sends back to all of them.
// The format both ways is RTP with 16 kHz 16-bit linear audio (Asterisk's
// slin16), 20 ms per packet.
type Link struct {
	m       *Manager
	bot     *Bot
	guild   string
	channel string

	vc   atomic.Pointer[voiceConn]
	swap chan struct{}

	media *net.UDPConn
	// peer is where Asterisk's packets come from and where the channel's
	// audio goes; it is learnt from the first packet.
	peer atomic.Pointer[net.UDPAddr]
	pt   atomic.Uint32

	nickMu  sync.Mutex
	nick    string
	nickSet chan struct{}

	stats struct {
		toPhone, toDiscord atomic.Int64
	}

	once   sync.Once
	reason Reason
	err    error
	done   chan struct{}
	ctx    context.Context
	cancel context.CancelFunc
	moving atomic.Bool
}

// Open joins a voice channel for callers. It tries the channel's own bot
// first and then any other bot of the phone system in the same server
// that is not in another of its channels.
func (m *Manager) Open(ctx context.Context, req LinkRequest) (*Link, error) {
	ctx, cancel := context.WithTimeout(ctx, m.o.JoinTimeout)
	defer cancel()
	m.mu.Lock()
	if m.links[req.ChannelID] != nil {
		m.mu.Unlock()
		return nil, ErrChannelBusy
	}
	m.mu.Unlock()
	bots := m.candidates(req.BotID, req.GuildID)
	if len(bots) == 0 {
		return nil, ErrBotOff
	}
	var firstErr error
	for _, b := range bots {
		l, err := m.openWith(ctx, b, req)
		if err == nil {
			return l, nil
		}
		if firstErr == nil || (errors.Is(firstErr, ErrChannelBusy) && !errors.Is(err, ErrChannelBusy)) {
			firstErr = err
		}
		if ctx.Err() != nil {
			break
		}
	}
	return nil, firstErr
}

func (m *Manager) openWith(ctx context.Context, b *Bot, req LinkRequest) (*Link, error) {
	if err := b.waitReady(ctx); err != nil {
		return nil, err
	}
	b.mu.Lock()
	busy := b.links[req.GuildID] != nil
	b.mu.Unlock()
	if busy {
		return nil, ErrChannelBusy
	}
	if err := b.check(ctx, req.GuildID, req.ChannelID); err != nil {
		return nil, err
	}
	host := req.AsteriskHost
	if host == "" {
		host = "127.0.0.1"
	}
	media, err := net.ListenUDP("udp", &net.UDPAddr{IP: net.ParseIP(host)})
	if err != nil {
		return nil, err
	}
	lctx, lcancel := context.WithCancel(context.Background())
	l := &Link{m: m, bot: b, guild: req.GuildID, channel: req.ChannelID, swap: make(chan struct{}, 1), media: media,
		nick: req.Nick, nickSet: make(chan struct{}, 1), done: make(chan struct{}), ctx: lctx, cancel: lcancel}
	// Claim the server's voice slot of this bot before joining, so a
	// second channel of the same server waits for it.
	b.mu.Lock()
	if b.links[req.GuildID] != nil {
		b.mu.Unlock()
		media.Close()
		lcancel()
		return nil, ErrChannelBusy
	}
	b.links[req.GuildID] = l
	b.mu.Unlock()
	m.mu.Lock()
	if m.links[req.ChannelID] != nil {
		m.mu.Unlock()
		l.unregister()
		media.Close()
		lcancel()
		return nil, ErrChannelBusy
	}
	m.links[req.ChannelID] = l
	m.mu.Unlock()

	// The nickname first: people see who joins as soon as the bot shows.
	if req.Nick != "" {
		if err := b.rest.SetNick(ctx, req.GuildID, req.Nick); err != nil {
			l.fail()
			if errors.Is(err, ErrForbidden) {
				return nil, &PermissionError{Missing: []string{"change_nickname"}}
			}
			return nil, err
		}
	}
	vc, err := b.joinVoice(ctx, req.GuildID, req.ChannelID)
	if err != nil {
		l.fail()
		return nil, err
	}
	l.vc.Store(vc)
	go l.uplink()
	go l.downlink()
	go l.watch()
	go l.nicknames()
	b.log.Info("joined a Discord voice channel for a call", "guild", req.GuildID, "channel", req.ChannelID)
	return l, nil
}

// fail undoes a link that did not get to the channel.
func (l *Link) fail() {
	l.unregister()
	l.media.Close()
	l.cancel()
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	_ = l.bot.rest.SetNick(ctx, l.guild, "")
}

func (l *Link) unregister() {
	l.bot.mu.Lock()
	if l.bot.links[l.guild] == l {
		delete(l.bot.links, l.guild)
	}
	l.bot.mu.Unlock()
	l.m.mu.Lock()
	if l.m.links[l.channel] == l {
		delete(l.m.links, l.channel)
	}
	l.m.mu.Unlock()
}

// Address is where Asterisk sends the callers' audio (the external
// media channel's host).
func (l *Link) Address() string { return l.media.LocalAddr().String() }

// Ready reports whether audio flows end-to-end encrypted.
func (l *Link) Ready() bool {
	vc := l.vc.Load()
	return vc != nil && vc.ready()
}

// Done is closed when the link ended.
func (l *Link) Done() <-chan struct{} { return l.done }

// Reason says why the link ended.
func (l *Link) Reason() Reason {
	select {
	case <-l.done:
		return l.reason
	default:
		return ""
	}
}

// Err is the error that ended the link, if any.
func (l *Link) Err() error {
	select {
	case <-l.done:
		return l.err
	default:
		return nil
	}
}

// Humans counts the people in the channel besides the bot.
func (l *Link) Humans() int { return l.bot.HumansIn(l.guild, l.channel) }

// SetNick changes the bot's nickname while it is in the channel.
func (l *Link) SetNick(nick string) {
	l.nickMu.Lock()
	changed := l.nick != nick
	l.nick = nick
	l.nickMu.Unlock()
	if changed {
		select {
		case l.nickSet <- struct{}{}:
		default:
		}
	}
}

// nicknames sends nickname changes, at most one every two seconds
// (Discord limits how often a member may change it).
func (l *Link) nicknames() {
	for {
		select {
		case <-l.ctx.Done():
			return
		case <-l.nickSet:
		}
		l.nickMu.Lock()
		nick := l.nick
		l.nickMu.Unlock()
		ctx, cancel := context.WithTimeout(l.ctx, 10*time.Second)
		if err := l.bot.rest.SetNick(ctx, l.guild, nick); err != nil {
			l.bot.log.Info("could not change the bot's nickname", "err", err)
		}
		cancel()
		select {
		case <-time.After(2 * time.Second):
		case <-l.ctx.Done():
			return
		}
	}
}

// Close leaves the channel: the last caller hung up.
func (l *Link) Close() { l.end(ReasonClosed) }

// end leaves the channel once, for a reason.
func (l *Link) end(r Reason) { l.endErr(r, nil) }

func (l *Link) endErr(r Reason, err error) {
	l.once.Do(func() {
		l.reason, l.err = r, err
		l.cancel()
		l.unregister()
		if vc := l.vc.Load(); vc != nil {
			vc.quiet()
			vc.close()
		}
		l.media.Close()
		if r != ReasonBotRemoved {
			l.bot.leaveVoice(l.guild)
		}
		ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		if err := l.bot.rest.SetNick(ctx, l.guild, ""); err != nil && r != ReasonBotRemoved {
			l.bot.log.Info("could not take the bot's nickname back", "err", err)
		}
		cancel()
		l.bot.log.Info("left a Discord voice channel", "guild", l.guild, "channel", l.channel, "reason", string(r))
		close(l.done)
	})
}

// moveTo connects to the voice server the channel moved to.
func (l *Link) moveTo(endpoint, token string) {
	old := l.vc.Load()
	if old == nil || l.ctx.Err() != nil {
		return
	}
	l.moving.Store(true)
	defer l.moving.Store(false)
	p := old.p
	p.Endpoint, p.Token = endpoint, token
	ctx, cancel := context.WithTimeout(l.ctx, 15*time.Second)
	defer cancel()
	vc, err := dialVoice(ctx, p, l.bot.log.With("guild", l.guild))
	if err != nil {
		l.endErr(ReasonLost, err)
		return
	}
	l.vc.Store(vc)
	old.close()
	select {
	case l.swap <- struct{}{}:
	default:
	}
	l.bot.log.Info("followed the Discord voice channel to another voice server", "guild", l.guild)
}

// watch rejoins when the voice connection ends on its own, unless Discord
// says the bot was removed or the channel moved.
func (l *Link) watch() {
	for {
		vc := l.vc.Load()
		select {
		case <-l.ctx.Done():
			return
		case <-vc.done:
		}
		// Give Discord's gateway two seconds to say why: a move swaps
		// the connection, a removal ends the link.
		select {
		case <-l.ctx.Done():
			return
		case <-time.After(2 * time.Second):
		}
		if l.vc.Load() != vc || l.moving.Load() {
			continue
		}
		ctx, cancel := context.WithTimeout(l.ctx, 20*time.Second)
		nvc, err := l.bot.joinVoice(ctx, l.guild, l.channel)
		cancel()
		if err != nil {
			l.endErr(ReasonLost, fmt.Errorf("joining again after %v: %w", vc.err, err))
			return
		}
		l.vc.Store(nvc)
		select {
		case l.swap <- struct{}{}:
		default:
		}
	}
}

// uplink carries the callers' audio to Discord: RTP from Asterisk, the
// speech gate, Opus, DAVE, the voice server.
func (l *Link) uplink() {
	enc, err := newEncoder()
	if err != nil {
		l.endErr(ReasonLost, err)
		return
	}
	buf := make([]byte, 2048)
	pcm := make([]int16, 0, FrameLen*4)
	frame := make([]int16, FrameLen)
	var g gate
	stereo := make([]int16, FrameLen*2)
	for {
		n, from, err := l.media.ReadFromUDP(buf)
		if err != nil {
			return
		}
		payload, pt, ok := rtpPayload(buf[:n])
		if !ok {
			continue
		}
		if peer := l.peer.Load(); peer == nil || !peer.IP.Equal(from.IP) || peer.Port != from.Port {
			if peer != nil && !from.IP.IsLoopback() && !peer.IP.Equal(from.IP) {
				continue // only Asterisk talks to this socket
			}
			l.peer.Store(from)
			l.pt.Store(uint32(pt))
		}
		for i := 0; i+1 < len(payload); i += 2 {
			pcm = append(pcm, int16(binary.BigEndian.Uint16(payload[i:])))
		}
		for len(pcm) >= FrameLen {
			copy(frame, pcm[:FrameLen])
			pcm = append(pcm[:0], pcm[FrameLen:]...)
			for i, v := range frame {
				stereo[2*i], stereo[2*i+1] = v, v
			}
			opusFrame, err := enc.Encode(stereo, FrameLen)
			if err != nil {
				continue
			}
			out := g.feed(append([]byte(nil), opusFrame...), rms(frame))
			vc := l.vc.Load()
			if vc == nil {
				continue
			}
			if len(out) == 0 {
				if !g.open {
					vc.quiet()
					vc.skip()
				}
				continue
			}
			for _, f := range out {
				if err := vc.send(f); err == nil {
					l.stats.toDiscord.Add(1)
				}
			}
		}
	}
}

// downlink carries the channel's audio to the callers: frames from the
// voice connection, a jitter buffer and decoder per speaker, the mix,
// RTP to Asterisk every 20 ms.
func (l *Link) downlink() {
	mix := newMixer()
	t := time.NewTicker(FrameMillis * time.Millisecond)
	defer t.Stop()
	seq := uint16(rand.Uint32())
	ts := rand.Uint32()
	ssrc := rand.Uint32()
	pkt := make([]byte, 12+FrameLen*2)
	ssrcs := map[string]uint32{}
	for {
		vc := l.vc.Load()
		select {
		case <-l.ctx.Done():
			return
		case <-l.swap:
			// Another voice server: the speakers' SSRCs start over.
			mix = newMixer()
			ssrcs = map[string]uint32{}
		case f := <-vc.frames:
			ssrcs[f.UserID] = f.SSRC
			mix.push(f.SSRC, f.Seq, f.Opus)
		case user := <-vc.left:
			if s, ok := ssrcs[user]; ok {
				mix.drop(s)
				delete(ssrcs, user)
			}
		case <-t.C:
			pcm := mix.next()
			ts += FrameLen
			if pcm == nil {
				continue
			}
			peer := l.peer.Load()
			if peer == nil {
				continue
			}
			pkt[0], pkt[1] = 0x80, byte(l.pt.Load()&0x7f)
			binary.BigEndian.PutUint16(pkt[2:4], seq)
			binary.BigEndian.PutUint32(pkt[4:8], ts)
			binary.BigEndian.PutUint32(pkt[8:12], ssrc)
			seq++
			for i, v := range pcm {
				binary.BigEndian.PutUint16(pkt[12+2*i:], uint16(v))
			}
			if _, err := l.media.WriteToUDP(pkt, peer); err == nil {
				l.stats.toPhone.Add(1)
			}
		}
	}
}

// rtpPayload returns an RTP packet's payload and payload type.
func rtpPayload(b []byte) ([]byte, int, bool) {
	if len(b) < 12 || b[0]>>6 != 2 {
		return nil, 0, false
	}
	pt := int(b[1] & 0x7f)
	if pt >= 72 && pt <= 76 {
		return nil, 0, false // RTCP
	}
	n := 12 + 4*int(b[0]&0x0f)
	if b[0]&0x10 != 0 {
		if len(b) < n+4 {
			return nil, 0, false
		}
		n += 4 + 4*int(binary.BigEndian.Uint16(b[n+2:n+4]))
	}
	end := len(b)
	if b[0]&0x20 != 0 && end > n {
		end -= int(b[end-1])
	}
	if n > end {
		return nil, 0, false
	}
	return b[n:end], pt, true
}

// Stats counts the frames that went to the phone and to Discord.
func (l *Link) Stats() (toPhone, toDiscord int64) {
	return l.stats.toPhone.Load(), l.stats.toDiscord.Load()
}
