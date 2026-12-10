package discordfake

import (
	"encoding/binary"
	"encoding/json"
	"math"
	"sync"
	"sync/atomic"
	"time"

	"github.com/darui3018823/opus"
	"github.com/disgoorg/godave"
	davesession "github.com/thomas-vilte/dave-go/session"
)

// Speaker is a fake person in a voice channel: a DAVE member that says a
// tone while it talks and keeps what it hears of the bot.
type Speaker struct {
	f      *Fake
	guild  string
	UserID string
	Hz     float64

	mu sync.Mutex
	c  *call
	// cur is c for the DAVE session's callbacks.
	cur atomic.Pointer[call]
	// garble breaks the speaker's frames (SendUndecryptable).
	garble atomic.Bool
	// undecrypted counts the bot's frames the speaker could not decrypt.
	undecrypted atomic.Int64
	ssrc        uint32
	dave        *davesession.Session
	enc         *opus.Encoder
	dec         *opus.Decoder
	talking     bool
	heard       []int16
	frames      int
	sent        int
	// tone are the speaker's Opus frames, encoded once and played in a
	// loop, so the fake costs little time under the race detector.
	tone   [][]byte
	toneAt int
	seq    uint16
	ts     uint32

	inbox chan func()
	quit  chan struct{}
	once  sync.Once
}

// SampleRate is the rate of what speakers hear (Heard).
const SampleRate = 48000

// AddSpeaker puts a person into a voice channel who says a tone of hz
// while talking (on from the start). The bot sees the person's voice
// state; when the bot is in the channel the two join one DAVE group.
func (f *Fake) AddSpeaker(guild, channel, userID string, hz float64) *Speaker {
	enc, _ := opus.NewEncoder(SampleRate, 1, opus.ApplicationVOIP)
	dec, _ := opus.NewDecoder(SampleRate, 1)
	s := &Speaker{f: f, guild: guild, UserID: userID, Hz: hz, enc: enc, dec: dec, talking: true,
		inbox: make(chan func(), 1024), quit: make(chan struct{})}
	s.tone = toneFrames(enc, hz)
	f.mu.Lock()
	f.speakers = append(f.speakers, s)
	f.mu.Unlock()
	go s.run()
	go s.audio()
	f.setVoice(guild, userID, channel, "speaker-"+userID)
	f.mu.Lock()
	idx := f.voiceOf[guild]
	f.mu.Unlock()
	s.rejoin(f.voices[idx].callFor(guild, channel))
	return s
}

// rejoin puts the speaker into a call with a fresh DAVE session, as a
// client does after its channel moved.
func (s *Speaker) rejoin(c *call) {
	s.mu.Lock()
	if s.dave != nil {
		_ = s.dave.Close()
	}
	s.c = c
	s.cur.Store(c)
	s.ssrc = c.v.nextSSRC()
	d := davesession.New(godave.UserID(s.UserID), speakerCallbacks{s}, davesession.WithLogger(s.f.o.Log.With("speaker", s.UserID)),
		// Like Discord's clients, switch the send key at execute.
		davesession.WithSendRetention(0))
	s.dave = d
	s.mu.Unlock()
	id := mustUint(c.channel)
	s.deliver(func() {
		d.SetChannelID(godave.ChannelID(id))
		d.AssignSsrcToCodec(s.ssrc, godave.CodecOpus)
		d.OnSelectProtocolAck(1)
	})
	c.join(s)
}

func mustUint(s string) uint64 {
	var v uint64
	for _, r := range s {
		v = v*10 + uint64(r-'0')
	}
	return v
}

// Talk starts or stops the tone.
func (s *Speaker) Talk(on bool) {
	s.mu.Lock()
	s.talking = on
	s.mu.Unlock()
}

// Leave takes the speaker out of the channel.
func (s *Speaker) Leave() {
	s.mu.Lock()
	c := s.c
	s.c = nil
	s.cur.Store(nil)
	s.mu.Unlock()
	if c != nil {
		c.leave(s.UserID)
	}
	s.f.setVoice(s.guild, s.UserID, "", "")
	s.f.mu.Lock()
	for i, x := range s.f.speakers {
		if x == s {
			s.f.speakers = append(s.f.speakers[:i], s.f.speakers[i+1:]...)
			break
		}
	}
	s.f.mu.Unlock()
	s.once.Do(func() { close(s.quit) })
}

// LeaveButListen takes the speaker out of the channel as Leave does, but
// the speaker keeps getting the bot's frames and tries to decrypt them
// with the keys it had, as if the voice server went on forwarding them to
// someone who left. Frames counts what it could still decode.
func (s *Speaker) LeaveButListen() {
	s.mu.Lock()
	c := s.c
	s.mu.Unlock()
	if c != nil {
		c.mu.Lock()
		c.listeners = append(c.listeners, s)
		c.mu.Unlock()
	}
	s.Leave()
}

// SendUndecryptable makes the speaker's frames fail end-to-end decryption
// (on) or work again (off), as a member with a broken client does.
func (s *Speaker) SendUndecryptable(on bool) { s.garble.Store(on) }

// Ready reports whether the speaker's DAVE session is up.
func (s *Speaker) Ready() bool {
	d := s.session()
	return d != nil && d.Ready() && d.State().EpochID > 0
}

// Heard returns the last d of what the speaker heard from the bot, at
// SampleRate.
func (s *Speaker) Heard(d time.Duration) []int16 {
	s.mu.Lock()
	defer s.mu.Unlock()
	n := int(d.Seconds() * SampleRate)
	if n > len(s.heard) {
		n = len(s.heard)
	}
	return append([]int16(nil), s.heard[len(s.heard)-n:]...)
}

// Frames counts the bot's frames the speaker decoded; Sent counts the
// frames the speaker sent to the bot.
func (s *Speaker) Frames() int {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.frames
}

func (s *Speaker) Sent() int {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.sent
}

// Undecrypted counts the bot's frames the speaker could not decrypt.
func (s *Speaker) Undecrypted() int { return int(s.undecrypted.Load()) }

// Clear forgets what the speaker heard so far.
func (s *Speaker) Clear() {
	s.mu.Lock()
	s.heard = nil
	s.mu.Unlock()
}

func (s *Speaker) run() {
	for {
		select {
		case <-s.quit:
			return
		case fn := <-s.inbox:
			fn()
		}
	}
}

func (s *Speaker) deliver(fn func()) {
	select {
	case s.inbox <- fn:
	case <-s.quit:
	}
}

func (s *Speaker) userID() string { return s.UserID }

func (s *Speaker) session() *davesession.Session {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.dave
}

// sendJSON delivers a voice gateway message to the speaker's session.
func (s *Speaker) sendJSON(op int, d any) {
	data, _ := json.Marshal(d)
	sess := s.session()
	s.deliver(func() {
		switch op {
		case 11:
			var v struct {
				UserIDs []string `json:"user_ids"`
			}
			_ = json.Unmarshal(data, &v)
			for _, u := range v.UserIDs {
				sess.AddUser(godave.UserID(u))
			}
		case 13:
			var v struct {
				UserID string `json:"user_id"`
			}
			_ = json.Unmarshal(data, &v)
			sess.RemoveUser(godave.UserID(v.UserID))
		case 21:
			var v struct {
				TransitionID    uint16 `json:"transition_id"`
				ProtocolVersion uint16 `json:"protocol_version"`
			}
			_ = json.Unmarshal(data, &v)
			sess.OnDavePrepareTransition(v.TransitionID, v.ProtocolVersion)
		case 22:
			var v struct {
				TransitionID uint16 `json:"transition_id"`
			}
			_ = json.Unmarshal(data, &v)
			sess.OnDaveExecuteTransition(v.TransitionID)
		case 24:
			var v struct {
				Epoch           int    `json:"epoch"`
				ProtocolVersion uint16 `json:"protocol_version"`
			}
			_ = json.Unmarshal(data, &v)
			sess.OnDavePrepareEpoch(v.Epoch, v.ProtocolVersion)
		}
	})
}

func (s *Speaker) sendBinary(op int, payload []byte) {
	payload = append([]byte(nil), payload...)
	sess := s.session()
	s.deliver(func() {
		switch op {
		case 25:
			sess.OnDaveMLSExternalSenderPackage(payload)
		case 27:
			sess.OnDaveMLSProposals(payload)
		case 29:
			if len(payload) >= 2 {
				sess.OnDaveMLSPrepareCommitTransition(binary.BigEndian.Uint16(payload), payload[2:])
			}
		case 30:
			if len(payload) >= 2 {
				sess.OnDaveMLSWelcome(binary.BigEndian.Uint16(payload), payload[2:])
			}
		}
	})
}

type speakerCallbacks struct{ s *Speaker }

// call is the speaker's call. The DAVE session calls back with its own
// lock held, so this must not take the speaker's lock, which is held
// while the speaker calls into the session.
func (cb speakerCallbacks) call() *call { return cb.s.cur.Load() }

func (cb speakerCallbacks) SendMLSKeyPackage(kp []byte) error {
	if c := cb.call(); c != nil {
		c.keyPackage(cb.s.UserID, kp)
	}
	return nil
}

func (cb speakerCallbacks) SendMLSCommitWelcome(cw []byte) error {
	if c := cb.call(); c != nil {
		c.commitWelcome(cb.s.UserID, cw)
	}
	return nil
}

func (cb speakerCallbacks) SendReadyForTransition(id uint16) error {
	if c := cb.call(); c != nil {
		c.transitionReady(cb.s.UserID, id)
	}
	return nil
}

func (cb speakerCallbacks) SendInvalidCommitWelcome(id uint16) error {
	if c := cb.call(); c != nil {
		c.invalid(cb.s.UserID, id)
	}
	return nil
}

// audio sends the tone to the bot every 20 ms while the speaker talks and
// the bot is there, through DAVE and the bot's transport encryption, as
// Discord's servers forward it.
func (s *Speaker) audio() {
	t := time.NewTicker(20 * time.Millisecond)
	defer t.Stop()
	for {
		select {
		case <-s.quit:
			return
		case <-t.C:
		}
		s.mu.Lock()
		c, talking, d := s.c, s.talking, s.dave
		s.mu.Unlock()
		if c == nil || !talking || d == nil || !d.Ready() || d.State().EpochID == 0 {
			continue
		}
		b := c.bot()
		if b == nil {
			continue
		}
		b.mu.Lock()
		addr := b.addr
		b.mu.Unlock()
		if addr == nil {
			continue
		}
		s.mu.Lock()
		frame := s.tone[s.toneAt%len(s.tone)]
		s.toneAt++
		frame = append([]byte(nil), frame...)
		seq, ts, ssrc := s.seq, s.ts, s.ssrc
		s.seq++
		s.ts += SampleRate / 50
		s.mu.Unlock()
		// Not under the speaker's lock: the session's callbacks run under
		// its own lock (speakerCallbacks.call).
		enc := make([]byte, d.MaxEncryptedFrameSize(len(frame)))
		n, err := d.Encrypt(ssrc, frame, enc)
		if err != nil {
			continue
		}
		if s.garble.Load() && n > 0 {
			enc[0] ^= 0xff
		}
		pkt := b.seal(ssrc, seq, ts, enc[:n])
		if pkt == nil {
			continue
		}
		if _, err := c.v.udp.WriteToUDP(pkt, addr); err == nil {
			s.mu.Lock()
			s.sent++
			s.mu.Unlock()
		}
	}
}

// toneFrames encodes one second of a tone. The tones the tests use have
// a whole number of periods in 20 ms, so the second loops without a step.
func toneFrames(enc *opus.Encoder, hz float64) [][]byte {
	n := SampleRate / 50
	pcm := make([]int16, n)
	var out [][]byte
	phase := 0.0
	for f := 0; f < 50; f++ {
		for i := range pcm {
			pcm[i] = int16(6000 * math.Sin(phase))
			phase += 2 * math.Pi * hz / SampleRate
		}
		frame, err := enc.Encode(pcm, n)
		if err != nil {
			continue
		}
		out = append(out, append([]byte(nil), frame...))
	}
	return out
}

// receive decrypts and decodes a frame the bot sent.
func (s *Speaker) receive(frame []byte) {
	d := s.session()
	if d == nil {
		return
	}
	out := make([]byte, d.MaxDecryptedFrameSize(godave.UserID(BotUserID), len(frame)))
	n, err := d.Decrypt(godave.UserID(BotUserID), frame, out)
	if err != nil {
		s.undecrypted.Add(1)
		return
	}
	if n <= 3 {
		return
	}
	pcm := make([]int16, SampleRate/50*6)
	s.mu.Lock()
	defer s.mu.Unlock()
	m, err := s.dec.Decode(out[:n], pcm)
	if err != nil {
		return
	}
	s.frames++
	s.heard = append(s.heard, pcm[:m]...)
	if max := 3 * SampleRate; len(s.heard) > max {
		s.heard = append([]int16(nil), s.heard[len(s.heard)-max:]...)
	}
}

// Level is the power of a frequency in a signal relative to the signal's
// whole power (Goertzel), between 0 and about 1: a clean tone of hz gives
// close to 1, its absence close to 0.
func Level(pcm []int16, rate int, hz float64) float64 {
	if len(pcm) == 0 {
		return 0
	}
	w := 2 * math.Pi * hz / float64(rate)
	coeff := 2 * math.Cos(w)
	var s1, s2, total float64
	for _, x := range pcm {
		f := float64(x)
		total += f * f
		s := f + coeff*s1 - s2
		s2, s1 = s1, s
	}
	if total == 0 {
		return 0
	}
	power := s1*s1 + s2*s2 - coeff*s1*s2
	return power / (total * float64(len(pcm)) / 2)
}
