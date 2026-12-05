package engine

import (
	"context"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/fake"
)

// announce is a small application of the kind voicemail will be: it
// answers, plays a prompt and hangs up when the prompt is over.
type announce struct {
	media    string
	playback asterisk.PlaybackID
	finished bool
}

func (a *announce) Name() string { return "announce" }

func (a *announce) Enter(c *Call) {
	if err := c.Answer(); err != nil {
		c.End(OutcomeFailed, EndedBySystem, asterisk.CauseFailure)
		return
	}
	id, err := c.Play(c.Caller(), a.media)
	if err != nil {
		c.End(OutcomeFailed, EndedBySystem, asterisk.CauseFailure)
		return
	}
	a.playback = id
}

func (a *announce) Event(c *Call, leg *Leg, ev asterisk.Event) {
	if f, ok := ev.(asterisk.PlaybackFinished); ok && f.Playback.ID == a.playback {
		a.finished = true
		c.End(OutcomeNoAnswer, EndedBySystem, asterisk.CauseNormal)
	}
}

func (a *announce) Timer(c *Call, name string) {}
func (a *announce) Leave(c *Call)              {}

func TestNextSendsTheCallOnWhenTheRingingGivesUp(t *testing.T) {
	var seen []Outcome
	app := &announce{media: "sound:vm-nobodyavail"}
	h := newHarness(t, func(cfg *Config) {
		cfg.Next = func(c *Call, o Outcome) Application {
			seen = append(seen, o)
			if o == OutcomeNoAnswer {
				return app
			}
			return nil
		}
	})
	alice := h.user("alice", "201", "Alice")
	bob := h.user("bob", "202", "Bob")
	a1 := h.device(alice, "a1", fake.Behaviour{})
	b1 := h.device(bob, "b1", fake.Behaviour{})
	ch := a1.Dial("202")
	h.advance(30 * time.Second)
	if b1.Ringing() {
		t.Fatal("b1 still rings after the call moved on")
	}
	if !h.ast.Did("answer "+string(ch)) || !h.ast.Did("play c1-p2 channel:"+string(ch)+" sound:vm-nobodyavail") {
		t.Fatalf("announcement not played: %v", h.ast.Actions())
	}
	if a1.Calls() != 1 {
		t.Fatal("call ended before the announcement was over")
	}
	h.advance(2 * time.Second) // the fake plays each media for two seconds
	if !app.finished || a1.Calls() != 0 {
		t.Fatalf("call did not end after the announcement (finished %v)", app.finished)
	}
	if len(seen) != 1 || seen[0] != OutcomeNoAnswer {
		t.Errorf("Next saw %v", seen)
	}
	h.assertClean()
}

// recordUntilHash answers, records the caller and stops when the caller
// presses #, the way a greeting is recorded.
type recordUntilHash struct {
	name     string
	duration time.Duration
}

func (r *recordUntilHash) Name() string { return "record_until_hash" }

func (r *recordUntilHash) Enter(c *Call) {
	c.Answer()
	if err := c.StartRecording(c.Caller(), asterisk.RecordRequest{Name: r.name, Format: "wav"}); err != nil {
		c.End(OutcomeFailed, EndedBySystem, asterisk.CauseFailure)
	}
}

func (r *recordUntilHash) Event(c *Call, leg *Leg, ev asterisk.Event) {
	switch ev := ev.(type) {
	case asterisk.ChannelDTMF:
		if ev.Digit == "#" {
			c.Do("stop recording", func(ctx context.Context, p asterisk.Port) error { return p.StopRecording(ctx, r.name) })
		}
	case asterisk.RecordingFinished:
		r.duration = ev.Recording.Duration
		c.End(OutcomeAnswered, EndedBySystem, asterisk.CauseNormal)
	}
}

func (r *recordUntilHash) Timer(c *Call, name string) {}
func (r *recordUntilHash) Leave(c *Call)              {}

func TestApplicationsGetDTMFAndRecordingEvents(t *testing.T) {
	app := &recordUntilHash{name: "greeting-alice"}
	h := newHarness(t, func(cfg *Config) {
		cfg.Route = func(c *Call, d Destination) Application {
			if d.Number == "*97" {
				return app
			}
			return nil
		}
	})
	alice := h.user("alice", "201", "Alice")
	h.dir.AddExtension(Extension{ID: "greeting", Number: "*97"})
	a1 := h.device(alice, "a1", fake.Behaviour{})
	a1.Dial("*97")
	h.advance(7 * time.Second)
	a1.SendDTMF("1#")
	h.settle()
	if a1.Calls() != 0 || app.duration != 7*time.Second {
		t.Fatalf("calls %d, recorded %v; want the call ended after 7s of recording", a1.Calls(), app.duration)
	}
	h.assertClean()
}
