package discord_test

import (
	"context"
	"encoding/binary"
	"errors"
	"fmt"
	"io"
	"log/slog"
	"math"
	"net"
	"os"
	"sync"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/discord"
	"github.com/neodeskapp/neopbx/neopbx-server/discord/discordfake"
)

func testLog() *slog.Logger {
	if os.Getenv("DISCORD_TEST_LOG") != "" {
		return slog.New(slog.NewTextHandler(os.Stderr, &slog.HandlerOptions{Level: slog.LevelDebug}))
	}
	return slog.New(slog.NewTextHandler(io.Discard, nil))
}

func startFake(t *testing.T, o discordfake.Options) *discordfake.Fake {
	t.Helper()
	f, err := discordfake.New(o)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(f.Close)
	return f
}

func startManager(t *testing.T, f *discordfake.Fake, token string) *discord.Manager {
	t.Helper()
	m := discord.NewManager(discord.Options{API: f.API(), Gateway: f.Gateway(), Log: testLog(), Version: "test"})
	m.SetBots([]discord.BotConfig{{ID: 1, Token: token}})
	t.Cleanup(m.Close)
	return m
}

func waitFor(t *testing.T, what string, d time.Duration, ok func() bool) {
	t.Helper()
	deadline := time.Now().Add(d)
	for !ok() {
		if time.Now().After(deadline) {
			t.Fatalf("waited %v for %s", d, what)
		}
		time.Sleep(20 * time.Millisecond)
	}
}

// phone plays Asterisk's part: it sends a tone as RTP with 16 kHz linear
// audio to the link and keeps what comes back.
type phone struct {
	diag  func() string
	conn  *net.UDPConn
	mu    sync.Mutex
	heard []int16
	hz    float64
	muted bool
	stop  chan struct{}
}

func newPhone(t *testing.T, to string, hz float64) *phone {
	t.Helper()
	raddr, err := net.ResolveUDPAddr("udp", to)
	if err != nil {
		t.Fatal(err)
	}
	conn, err := net.DialUDP("udp", nil, raddr)
	if err != nil {
		t.Fatal(err)
	}
	p := &phone{conn: conn, hz: hz, stop: make(chan struct{}), diag: func() string { return "" }}
	go p.send()
	go p.recv()
	t.Cleanup(func() { close(p.stop); conn.Close() })
	return p
}

func (p *phone) setMuted(m bool) {
	p.mu.Lock()
	p.muted = m
	p.mu.Unlock()
}

func (p *phone) send() {
	tk := time.NewTicker(20 * time.Millisecond)
	defer tk.Stop()
	var seq uint16
	var ts uint32
	phase := 0.0
	for {
		select {
		case <-p.stop:
			return
		case <-tk.C:
		}
		p.mu.Lock()
		muted := p.muted
		p.mu.Unlock()
		pkt := make([]byte, 12+discord.FrameLen*2)
		pkt[0], pkt[1] = 0x80, 118
		binary.BigEndian.PutUint16(pkt[2:], seq)
		binary.BigEndian.PutUint32(pkt[4:], ts)
		binary.BigEndian.PutUint32(pkt[8:], 0x1234)
		for i := 0; i < discord.FrameLen; i++ {
			v := 0.0
			if !muted {
				v = 8000 * math.Sin(phase)
			}
			phase += 2 * math.Pi * p.hz / discord.SampleRate
			binary.BigEndian.PutUint16(pkt[12+2*i:], uint16(int16(v)))
		}
		seq++
		ts += discord.FrameLen
		_, _ = p.conn.Write(pkt)
	}
}

func (p *phone) recv() {
	buf := make([]byte, 2048)
	for {
		n, err := p.conn.Read(buf)
		if err != nil {
			return
		}
		if n < 12 {
			continue
		}
		p.mu.Lock()
		for i := 12; i+1 < n; i += 2 {
			p.heard = append(p.heard, int16(binary.BigEndian.Uint16(buf[i:])))
		}
		if len(p.heard) > 3*discord.SampleRate {
			p.heard = append([]int16(nil), p.heard[len(p.heard)-3*discord.SampleRate:]...)
		}
		p.mu.Unlock()
	}
}

func (p *phone) last(d time.Duration) []int16 {
	p.mu.Lock()
	defer p.mu.Unlock()
	n := int(d.Seconds() * discord.SampleRate)
	if n > len(p.heard) {
		n = len(p.heard)
	}
	return append([]int16(nil), p.heard[len(p.heard)-n:]...)
}

func (p *phone) clear() {
	p.mu.Lock()
	p.heard = nil
	p.mu.Unlock()
}

// hears waits until the last half second of what the phone got holds hz.
func phoneHears(t *testing.T, p *phone, hz float64) {
	t.Helper()
	deadline := time.Now().Add(10 * time.Second)
	for {
		heard := p.last(500 * time.Millisecond)
		level := discordfake.Level(heard, discord.SampleRate, hz)
		if level > 0.2 {
			return
		}
		if time.Now().After(deadline) {
			var peak int16
			for _, v := range heard {
				peak = max(peak, v, -v)
			}
			t.Fatalf("the phone does not hear %v Hz: level %.3f in %d samples, peak %d, link %s", hz, level, len(heard), peak, p.diag())
		}
		time.Sleep(20 * time.Millisecond)
	}
}

func speakerHears(t *testing.T, s *discordfake.Speaker, hz float64) {
	t.Helper()
	waitFor(t, "the speaker to hear the phone's tone", 10*time.Second, func() bool {
		return discordfake.Level(s.Heard(500*time.Millisecond), discordfake.SampleRate, hz) > 0.2
	})
}

func open(t *testing.T, m *discord.Manager, channel string) *discord.Link {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	defer cancel()
	l, err := m.Open(ctx, discord.LinkRequest{BotID: 1, GuildID: discordfake.GuildID, ChannelID: channel, Nick: "Phone connected"})
	if err != nil {
		t.Fatalf("open: %v", err)
	}
	t.Cleanup(l.Close)
	return l
}

// A phone's tone reaches a person in the channel, and two people's tones
// reach the phone, both through DAVE and the transport encryption; the
// bot shows a nickname while it is there and takes it back after.
func TestAudioFlowsBothWaysThroughDAVE(t *testing.T) {
	for _, mode := range []string{"aead_aes256_gcm_rtpsize", "aead_xchacha20_poly1305_rtpsize"} {
		t.Run(mode, func(t *testing.T) {
			f := startFake(t, discordfake.Options{Modes: []string{mode}})
			alice := f.AddSpeaker(discordfake.GuildID, discordfake.ChannelSupport, "1600000000000000001", 700)
			defer alice.Leave()
			m := startManager(t, f, discordfake.Token)
			l := open(t, m, discordfake.ChannelSupport)
			if got := f.BotNick(discordfake.GuildID); got != "Phone connected" {
				t.Fatalf("the bot's nickname is %q while it is in the channel", got)
			}
			waitFor(t, "end-to-end encryption", 10*time.Second, l.Ready)
			p := newPhone(t, l.Address(), 1100)
			p.diag = func() string {
				toPhone, toDiscord := l.Stats()
				return fmt.Sprintf("to phone %d, to Discord %d, alice sent %d heard %d", toPhone, toDiscord, alice.Sent(), alice.Frames())
			}
			phoneHears(t, p, 700)
			speakerHears(t, alice, 1100)

			bob := f.AddSpeaker(discordfake.GuildID, discordfake.ChannelSupport, "1600000000000000002", 1500)
			defer bob.Leave()
			alt := p.diag
			p.diag = func() string {
				return fmt.Sprintf("%s, bob ready %v sent %d heard %d, %s", alt(), bob.Ready(), bob.Sent(), bob.Frames(), f.Debug())
			}
			phoneHears(t, p, 1500)
			phoneHears(t, p, 700)
			speakerHears(t, bob, 1100)
			speakerHears(t, alice, 1100)

			l.Close()
			waitFor(t, "the bot to leave", 5*time.Second, func() bool { return f.BotChannel(discordfake.GuildID) == "" })
			if got := f.BotNick(discordfake.GuildID); got != "" {
				t.Fatalf("the bot kept the nickname %q after leaving", got)
			}
		})
	}
}

// While the phone is silent the bot sends nothing, so Discord shows it as
// silent; it speaks again when the phone does.
func TestSilenceOnThePhoneSendsNothing(t *testing.T) {
	f := startFake(t, discordfake.Options{})
	alice := f.AddSpeaker(discordfake.GuildID, discordfake.ChannelSupport, "1600000000000000001", 700)
	defer alice.Leave()
	m := startManager(t, f, discordfake.Token)
	l := open(t, m, discordfake.ChannelSupport)
	waitFor(t, "end-to-end encryption", 10*time.Second, l.Ready)
	p := newPhone(t, l.Address(), 1100)
	speakerHears(t, alice, 1100)
	p.setMuted(true)
	time.Sleep(800 * time.Millisecond)
	before := alice.Frames()
	time.Sleep(600 * time.Millisecond)
	if got := alice.Frames() - before; got > 0 {
		t.Fatalf("the bot sent %d frames while the phone was silent", got)
	}
	p.setMuted(false)
	speakerHears(t, alice, 1100)
}

// The bot follows a channel to another voice server and the audio goes on.
func TestTheBotFollowsAMovedVoiceServer(t *testing.T) {
	f := startFake(t, discordfake.Options{})
	alice := f.AddSpeaker(discordfake.GuildID, discordfake.ChannelSupport, "1600000000000000001", 700)
	defer alice.Leave()
	m := startManager(t, f, discordfake.Token)
	l := open(t, m, discordfake.ChannelSupport)
	waitFor(t, "end-to-end encryption", 10*time.Second, l.Ready)
	p := newPhone(t, l.Address(), 1100)
	phoneHears(t, p, 700)
	f.MoveVoiceServer(discordfake.GuildID)
	p.clear()
	alice.Clear()
	phoneHears(t, p, 700)
	speakerHears(t, alice, 1100)
	select {
	case <-l.Done():
		t.Fatalf("the link ended after the move: %s %v", l.Reason(), l.Err())
	default:
	}
}

// A dropped gateway is resumed, and the call in the channel goes on.
func TestADroppedGatewayIsResumed(t *testing.T) {
	f := startFake(t, discordfake.Options{})
	alice := f.AddSpeaker(discordfake.GuildID, discordfake.ChannelSupport, "1600000000000000001", 700)
	defer alice.Leave()
	m := startManager(t, f, discordfake.Token)
	l := open(t, m, discordfake.ChannelSupport)
	waitFor(t, "end-to-end encryption", 10*time.Second, l.Ready)
	p := newPhone(t, l.Address(), 1100)
	phoneHears(t, p, 700)
	f.DropGateway()
	waitFor(t, "a resume", 15*time.Second, func() bool { return f.Resumes() >= 1 })
	p.clear()
	phoneHears(t, p, 700)
	if f.Identifies() != 1 {
		t.Fatalf("the bot identified %d times; a drop must resume", f.Identifies())
	}
	if s := m.Status(1); s.State != discord.StateConnected {
		t.Fatalf("after the resume the bot is %s", s.State)
	}
}

// Removing the bot from the channel ends the link with that reason.
func TestRemovingTheBotEndsTheLink(t *testing.T) {
	f := startFake(t, discordfake.Options{})
	m := startManager(t, f, discordfake.Token)
	l := open(t, m, discordfake.ChannelSupport)
	f.KickBot(discordfake.GuildID)
	select {
	case <-l.Done():
	case <-time.After(10 * time.Second):
		t.Fatal("the link did not end after the bot was removed")
	}
	if l.Reason() != discord.ReasonBotRemoved {
		t.Fatalf("the link ended with %q", l.Reason())
	}
}

// A refused token, a missing permission and a second channel of the same
// server each fail with their own error.
func TestRefusals(t *testing.T) {
	t.Run("token", func(t *testing.T) {
		f := startFake(t, discordfake.Options{})
		f.RefuseToken(true)
		m := startManager(t, f, discordfake.Token)
		waitFor(t, "the bot to be refused", 10*time.Second, func() bool { return m.Status(1).State == discord.StateRefused })
		ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer cancel()
		if err := m.Test(ctx, 1, discordfake.GuildID, discordfake.ChannelSupport, 0); !errors.Is(err, discord.ErrTokenRefused) && !errors.Is(err, discord.ErrBotOff) {
			t.Fatalf("a refused token tested as %v", err)
		}
	})
	t.Run("connect permission", func(t *testing.T) {
		f := startFake(t, discordfake.Options{})
		f.DenyInChannel(discordfake.GuildID, discordfake.ChannelSupport, discordfake.PermConnect)
		m := startManager(t, f, discordfake.Token)
		ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
		defer cancel()
		err := m.Test(ctx, 1, discordfake.GuildID, discordfake.ChannelSupport, 0)
		var pe *discord.PermissionError
		if !errors.As(err, &pe) || len(pe.Missing) != 1 || pe.Missing[0] != "connect" {
			t.Fatalf("a channel without the connect permission tested as %v", err)
		}
		// The other channel still works.
		if err := m.Test(ctx, 1, discordfake.GuildID, discordfake.ChannelLounge, 100*time.Millisecond); err != nil {
			t.Fatalf("the lounge: %v", err)
		}
	})
	t.Run("nickname permission", func(t *testing.T) {
		f := startFake(t, discordfake.Options{})
		f.SetBotPerms(discordfake.GuildID, discordfake.PermViewChannel|discordfake.PermConnect|discordfake.PermSpeak)
		m := startManager(t, f, discordfake.Token)
		ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
		defer cancel()
		err := m.Test(ctx, 1, discordfake.GuildID, discordfake.ChannelSupport, 0)
		var pe *discord.PermissionError
		if !errors.As(err, &pe) || len(pe.Missing) != 1 || pe.Missing[0] != "change_nickname" {
			t.Fatalf("a bot that cannot show it is a phone tested as %v", err)
		}
		if f.BotChannel(discordfake.GuildID) != "" {
			t.Fatal("the bot joined although nobody could see that a phone listens")
		}
	})
	t.Run("busy", func(t *testing.T) {
		f := startFake(t, discordfake.Options{})
		m := startManager(t, f, discordfake.Token)
		open(t, m, discordfake.ChannelSupport)
		ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
		defer cancel()
		_, err := m.Open(ctx, discord.LinkRequest{BotID: 1, GuildID: discordfake.GuildID, ChannelID: discordfake.ChannelLounge})
		if !errors.Is(err, discord.ErrChannelBusy) {
			t.Fatalf("a second channel of the same server opened with %v", err)
		}
	})
}
