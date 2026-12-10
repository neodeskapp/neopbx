package discord_test

import (
	"context"
	"fmt"
	"os"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/discord"
	"github.com/neodeskapp/neopbx/neopbx-server/discord/discordfake"
)

// bothWays waits until, within d, a phone and the speakers carry audio
// both ways for hold without a break: the phone hears every speaker's
// tone and every speaker hears the phone. It returns how long it took
// until the audio was up.
func bothWays(p *phone, speakers []*discordfake.Speaker, d, hold time.Duration) (time.Duration, error) {
	const window = 300 * time.Millisecond
	began := time.Now()
	var up time.Time
	for {
		p.clear()
		for _, s := range speakers {
			s.Clear()
		}
		time.Sleep(window)
		heard := p.last(window)
		ok := len(heard) >= int(window.Seconds()*discord.SampleRate)/2
		var missing string
		for _, s := range speakers {
			if level := discordfake.Level(heard, discord.SampleRate, s.Hz); !ok || level < 0.05 {
				ok, missing = false, fmt.Sprintf("the phone does not hear %s (%d samples, level %.3f)", s.UserID, len(heard), level)
				break
			}
			got := s.Heard(window)
			if level := discordfake.Level(got, discordfake.SampleRate, p.hz); len(got) < int(window.Seconds()*discordfake.SampleRate)/2 || level < 0.2 {
				ok, missing = false, fmt.Sprintf("%s does not hear the phone (%d samples, level %.3f)", s.UserID, len(got), level)
				break
			}
		}
		if !ok && missing == "" {
			missing = "the phone hears nothing"
		}
		switch {
		case ok && up.IsZero():
			up = time.Now()
		case !ok && !up.IsZero():
			return 0, fmt.Errorf("audio broke off %v after it came back: %s", time.Since(up).Round(10*time.Millisecond), missing)
		}
		if !up.IsZero() && time.Since(up) >= hold {
			return up.Sub(began), nil
		}
		if up.IsZero() && time.Since(began) > d {
			return 0, fmt.Errorf("no audio both ways within %v: %s", d, missing)
		}
	}
}

// roomAudio watches a room for its whole life: audio must start both ways
// within start, and from then on every window must bring new audio with
// the speaker's tone to the phone and new audio with the phone's tone to
// the speaker. What arrived before a window does not count, so audio that
// stops is seen at once.
func roomAudio(p *phone, s *discordfake.Speaker, life, start time.Duration) error {
	const window = 300 * time.Millisecond
	carries := func(pcm []int16, rate int, hz float64) bool {
		return len(pcm) >= int(window.Seconds()*float64(rate))/2 && discordfake.Level(pcm, rate, hz) > 0.2
	}
	began := time.Now()
	var up time.Time
	for {
		p.clear()
		s.Clear()
		time.Sleep(window)
		toPhone := carries(p.last(window), discord.SampleRate, 700)
		toSpeaker := carries(s.Heard(window), discordfake.SampleRate, 1100)
		if up.IsZero() {
			if toPhone && toSpeaker {
				up = time.Now()
			} else if time.Since(began) > start {
				return fmt.Errorf("no audio after %v (to the phone %v, to the channel %v)", start, toPhone, toSpeaker)
			}
			continue
		}
		if !toPhone || !toSpeaker {
			return fmt.Errorf("audio stopped %v after it started (to the phone %v, to the channel %v)", time.Since(up).Round(10*time.Millisecond), toPhone, toSpeaker)
		}
		if time.Since(up) >= life {
			return nil
		}
	}
}

// The bot leaves and joins the same channel again right away, room after
// room: every room carries audio both ways for its whole life (#1047).
// NEOPBX_DISCORD_REJOIN_MINUTES runs the loop for that long.
func TestQuickRejoinsKeepTheAudio(t *testing.T) {
	f := startFake(t, discordfake.Options{})
	alice := f.AddSpeaker(discordfake.GuildID, discordfake.ChannelSupport, "1600000000000000001", 700)
	defer alice.Leave()
	m := startManager(t, f, discordfake.Token)
	rooms, until := 6, time.Time{}
	if v := os.Getenv("NEOPBX_DISCORD_REJOIN_MINUTES"); v != "" {
		d, err := time.ParseDuration(v + "m")
		if err != nil {
			t.Fatal(err)
		}
		rooms, until = 1<<30, time.Now().Add(d)
	}
	req := discord.LinkRequest{BotID: 1, GuildID: discordfake.GuildID, ChannelID: discordfake.ChannelSupport, Nick: "Phone connected"}
	n := 0
	for ; n < rooms && (until.IsZero() || time.Now().Before(until)); n++ {
		ctx, cancel := context.WithTimeout(context.Background(), 20*time.Second)
		l, err := m.Open(ctx, req)
		cancel()
		if err != nil {
			t.Fatalf("room %d: %v", n, err)
		}
		p := newPhone(t, l, 1100)
		life := time.Duration(1500+n%5*500) * time.Millisecond
		if err := roomAudio(p, alice, life, 5*time.Second); err != nil {
			toPhone, toDiscord := l.Stats()
			t.Fatalf("room %d: %v; frames to the phone %d, to Discord %d; %s", n, err, toPhone, toDiscord, f.Debug())
		}
		p.hangup()
		l.Close()
	}
	t.Logf("%d rooms carried audio both ways for their whole life", n)
}

// People come into and leave the channel while a phone talks, in four
// channels one after the other: every new person is added to the group,
// and the audio keeps flowing both ways (#1047; under load the fake once
// locked up a speaker's DAVE session and the call's group with it). The
// channels do not run at once: four of them on a CI runner with the race
// detector starve each other's audio for longer than a window.
func TestPeopleComingAndGoingKeepTheAudio(t *testing.T) {
	for i := 0; i < 4; i++ {
		t.Run(fmt.Sprint(i), func(t *testing.T) {
			f := startFake(t, discordfake.Options{})
			alice := f.AddSpeaker(discordfake.GuildID, discordfake.ChannelSupport, "1600000000000000001", 700)
			defer alice.Leave()
			m := startManager(t, f, discordfake.Token)
			l := open(t, m, discordfake.ChannelSupport)
			p := newPhone(t, l, 1100)
			for n := 0; n < 4; n++ {
				bob := f.AddSpeaker(discordfake.GuildID, discordfake.ChannelSupport, fmt.Sprintf("16000000000000001%02d", n), 1500)
				if _, err := bothWays(p, []*discordfake.Speaker{alice, bob}, 10*time.Second, 1500*time.Millisecond); err != nil {
					t.Fatalf("person %d: %v; %s", n, err, f.Debug())
				}
				bob.Leave()
			}
		})
	}
}
