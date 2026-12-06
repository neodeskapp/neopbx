package engine

import (
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/fake"
)

// probe is a companion that notes what the engine tells it and, when asked,
// records the bridge or snoops on each party.
type probe struct {
	changed  int
	parties  []int
	ended    int
	events   []string
	snoop    bool
	recorded []string
	seq      int
}

func (p *probe) Name() string { return "probe" }

func (p *probe) Changed(c *Call) {
	p.changed++
	p.parties = append(p.parties, len(c.Parties()))
	if p.changed > 1 {
		return
	}
	if !p.snoop {
		name := c.ID + "-mix"
		if err := c.RecordFor(p, asterisk.RecordRequest{Name: name, Format: "wav"}); err == nil {
			p.recorded = append(p.recorded, name)
		}
		return
	}
	for _, l := range c.Parties() {
		p.seq++
		id := asterisk.ChannelID(c.ID + "-snoop" + string(rune('0'+p.seq)))
		_ = c.SnoopFor(p, l, id, asterisk.DirectionIn)
	}
}

func (p *probe) Event(c *Call, leg *Leg, ev asterisk.Event) {
	switch e := ev.(type) {
	case asterisk.StasisStart:
		if leg == nil {
			p.events = append(p.events, "snoop-start "+string(e.Channel.ID))
			name := string(e.Channel.ID) + "-rec"
			if err := c.RecordFor(p, asterisk.RecordRequest{Name: name, Channel: e.Channel.ID, Format: "wav"}); err == nil {
				p.recorded = append(p.recorded, name)
			}
		}
	case asterisk.RecordingStarted:
		p.events = append(p.events, "recording-started "+e.Recording.Name)
	case asterisk.RecordingFinished:
		p.events = append(p.events, "recording-finished "+e.Recording.Name)
	case asterisk.ChannelDTMF:
		p.events = append(p.events, "dtmf "+e.Digit)
	}
}

func (p *probe) End(c *Call) {
	p.ended++
	for _, name := range p.recorded {
		_ = c.StopRecordingFor(name)
	}
}

func has(list []string, s string) bool {
	for _, x := range list {
		if x == s {
			return true
		}
	}
	return false
}

func TestCompanionRunsFromTheAnswerToTheEnd(t *testing.T) {
	p := &probe{}
	h := newHarness(t, func(c *Config) {
		c.Companions = func(*Call) []Companion { return []Companion{p} }
	})
	alice := h.user("alice", "201", "Alice")
	bob := h.user("bob", "202", "Bob")
	a1 := h.device(alice, "a1", fake.Behaviour{})
	h.device(bob, "b1", fake.Behaviour{AnswerAfter: 2 * time.Second, HangUpAfter: 20 * time.Second})
	a1.Dial("202")
	h.advance(time.Second)
	if p.changed != 0 {
		t.Fatalf("the companion ran before the answer: %d", p.changed)
	}
	h.advance(2 * time.Second)
	if p.changed != 1 || p.parties[0] != 2 {
		t.Fatalf("after the answer: changed %d times with parties %v", p.changed, p.parties)
	}
	if !h.ast.Did("record c1-mix bridge:c1 wav") {
		t.Fatalf("the bridge was not recorded: %v", h.ast.Actions())
	}
	a1.SendDTMF("5")
	h.advance(25 * time.Second)
	if p.ended != 1 {
		t.Fatalf("End ran %d times", p.ended)
	}
	if !has(p.events, "recording-started c1-mix") || !has(p.events, "recording-finished c1-mix") {
		t.Errorf("events: %v", p.events)
	}
	if !has(p.events, "dtmf 5") {
		t.Errorf("the companion did not get the leg's DTMF: %v", p.events)
	}
	if got := h.ast.Stored(); len(got) != 1 || got[0] != "c1-mix" {
		t.Errorf("stored recordings: %v", got)
	}
	h.assertClean()
}

func TestSnoopChannelsGoToTheirCompanionAndNotToANewCall(t *testing.T) {
	p := &probe{snoop: true}
	h := newHarness(t, func(c *Config) {
		c.Companions = func(*Call) []Companion { return []Companion{p} }
	})
	alice := h.user("alice", "201", "Alice")
	bob := h.user("bob", "202", "Bob")
	a1 := h.device(alice, "a1", fake.Behaviour{})
	h.device(bob, "b1", fake.Behaviour{AnswerAfter: time.Second, HangUpAfter: 10 * time.Second})
	a1.Dial("202")
	h.advance(2 * time.Second)
	if n := len(h.journal.All()); n != 1 {
		t.Fatalf("snoop channels made calls of their own: %d calls", n)
	}
	if !has(p.events, "snoop-start c1-snoop1") || !has(p.events, "snoop-start c1-snoop2") {
		t.Fatalf("snoop channels did not reach the companion: %v", p.events)
	}
	if len(p.recorded) != 2 {
		t.Fatalf("recorded %v", p.recorded)
	}
	st, _ := h.eng.Stats(t.Context())
	if st.Snoops != 2 {
		t.Errorf("the engine knows %d snoop channels", st.Snoops)
	}
	// A reconnect must not take the snoop channels for orphans.
	h.ast.Disconnect()
	h.ast.Reconnect()
	h.advance(3 * time.Second)
	if h.ast.Did("hangup c1-snoop") {
		t.Errorf("the orphan check hung up a snoop channel: %v", h.ast.Actions())
	}
	if len(p.parties) == 0 {
		t.Fatal("no Changed")
	}
	h.advance(10 * time.Second)
	if got := h.ast.Stored(); len(got) != 2 {
		t.Errorf("stored recordings: %v", got)
	}
	h.assertClean()
}
