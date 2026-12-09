package callflows

import (
	"fmt"
	"slices"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
)

// A flow that checks office hours keeps its call log segment (#1012): the
// hours check is a segment of its own, and the flow's segment ends with
// its result and its whole path.
func TestAFlowThatChecksHoursKeepsItsSegment(t *testing.T) {
	d := newFlow().node("start", TypeStart, StartConfig{}).node("hours", TypeOfficeHours, OfficeHoursConfig{ScheduleID: "9"}).
		node("sales", TypeTransfer, TransferConfig{Target: "destination", Destination: toBob()}).node("bye", TypeDisconnect, bye()).
		edge("start", "next", "hours").edge("hours", "open", "sales").edge("hours", "closed", "bye").
		edge("hours", "break", "bye").edge("hours", "holiday", "bye").Document
	h := newHarness(t, d)
	h.hours["9"] = engine.HoursOpen
	h.callIn()
	if !h.bob.Ringing() {
		t.Fatalf("bob does not ring; ports %s", h.ports())
	}
	h.trunk.HangUp()
	h.settle()
	rec := h.record("c1")
	seg := h.flowSegment(rec)
	if seg.Result != ResultTransfer || seg.Detail != "start,hours,sales" {
		t.Errorf("flow segment %q %q", seg.Result, seg.Detail)
	}
	found := false
	for _, s := range rec.Segments {
		found = found || s.Kind == engine.SegmentHours && s.Result == string(engine.HoursOpen)
	}
	if !found {
		t.Errorf("no hours segment in %+v", rec.Segments)
	}
	h.clean()
}

// A flow that sends the call to itself is warned about, and a call that
// goes round ends at the fallback after MaxVisits entries (#1013).
func TestAFlowThatSendsTheCallToItself(t *testing.T) {
	d := newFlow().node("start", TypeStart, StartConfig{}).node("hello", TypePlay, PlayConfig{Prompts: prompt("ivr.welcome")}).
		node("again", TypeTransfer, TransferConfig{Target: "destination", Destination: &calling.Destination{Kind: Kind, ID: "1"}}).
		edge("start", "next", "hello").edge("hello", "next", "again").Document
	d.Fallback = toBob()
	_, fs := Check(d, Env{Self: "1"})
	if len(fs) != 1 || fs[0].Code != FindSelfTransfer || fs[0].Severity != SeverityWarning || fs[0].NodeID != "again" {
		t.Fatalf("findings %s", show(fs))
	}
	if _, fs := Check(d, Env{Self: "2"}); len(fs) != 0 {
		t.Errorf("another flow's findings %s", show(fs))
	}
	h := newHarness(t, d)
	h.callIn()
	h.advance(time.Duration(MaxVisits+2) * 3 * time.Second)
	if !h.bob.Ringing() {
		t.Fatal("the fallback does not take the call")
	}
	h.trunk.HangUp()
	h.settle()
	var last engine.Segment
	n := 0
	for _, s := range h.record("c1").Segments {
		if s.Kind == SegmentCallFlow {
			last = s
			n++
		}
	}
	if n != MaxVisits+1 || last.Result != ResultLoopLimit {
		t.Errorf("%d flow segments, the last %+v", n, last)
	}
	h.clean()
}

// Flows that send the call round, each the next one's fallback too, end
// at the visit limit with "not available" and hang up: the fallback at the
// limit is never a call flow, so the engine's loop does not go round for
// ever. A pair and a ring of five; the run must finish.
func TestFlowsThatAreEachOthersFallbackEndTheCall(t *testing.T) {
	for _, n := range []int{2, 5} {
		t.Run(fmt.Sprintf("%d flows", n), func(t *testing.T) {
			docs := make([]Document, n)
			for i := range docs {
				next := &calling.Destination{Kind: Kind, ID: fmt.Sprint((i+1)%n + 1)}
				d := newFlow().node("start", TypeStart, StartConfig{}).
					node("on", TypeTransfer, TransferConfig{Target: "destination", Destination: next}).
					edge("start", "next", "on").Document
				d.Fallback = next
				docs[i] = d
			}
			done := make(chan struct{})
			var h *harness
			go func() {
				defer close(done)
				h = newHarness(t, docs...)
				h.callIn()
				h.advance(10 * time.Second)
			}()
			select {
			case <-done:
			case <-time.After(20 * time.Second):
				t.Fatal("the engine's loop did not come back: the call goes round without end")
			}
			if got := h.plays(); !slices.Contains(got, "1400") {
				t.Errorf("the caller did not hear that the service is not available: %v", got)
			}
			if h.trunk.Calls() != 0 {
				t.Error("the call goes on")
			}
			segs := 0
			for _, s := range h.record("c1").Segments {
				if s.Kind == SegmentCallFlow {
					segs++
				}
			}
			if segs != MaxVisits+1 {
				t.Errorf("%d flow segments", segs)
			}
			h.clean()
		})
	}
}

// A call's steps over all its flows have a budget of their own: flows
// that run many steps each and send the call on to each other stop there,
// without a fallback.
func TestACallsStepsInAllItsFlowsHaveABudget(t *testing.T) {
	old := maxCallSteps
	maxCallSteps = 50
	defer func() { maxCallSteps = old }()
	docs := make([]Document, 2)
	for i := range docs {
		f := newFlow().variable("n", "number", "0").node("start", TypeStart, StartConfig{})
		prev := "start"
		for j := 0; j < 10; j++ {
			id := fmt.Sprintf("s%d", j)
			f = f.node(id, TypeSet, SetConfig{Assignments: []Assignment{{Variable: "n", Value: "n + 1"}}}).edge(prev, "next", id)
			prev = id
		}
		next := &calling.Destination{Kind: Kind, ID: fmt.Sprint((i+1)%2 + 1)}
		d := f.node("on", TypeTransfer, TransferConfig{Target: "destination", Destination: next}).edge(prev, "next", "on").Document
		d.Fallback = toBob()
		docs[i] = d
	}
	h := newHarness(t, docs...)
	h.callIn()
	h.advance(10 * time.Second)
	if h.bob.Ringing() {
		t.Error("the budget sent the call to the fallback")
	}
	var last engine.Segment
	n := 0
	for _, s := range h.record("c1").Segments {
		if s.Kind == SegmentCallFlow {
			last = s
			n++
		}
	}
	if last.Result != ResultLimit || n < 4 || n > 6 {
		t.Errorf("%d flow segments, the last %+v", n, last)
	}
	h.clean()
}

// The check warns at a transfer or a fallback into a flow whose published
// version sends the call back, also round a ring (#1057).
func TestTheCheckWarnsAboutFlowsThatSendTheCallBack(t *testing.T) {
	to := func(id string) *calling.Destination { return &calling.Destination{Kind: Kind, ID: id} }
	d := newFlow().node("start", TypeStart, StartConfig{}).
		node("on", TypeTransfer, TransferConfig{Target: "destination", Destination: to("2")}).edge("start", "next", "on").Document
	ring := map[string][]string{"2": {"3"}, "3": {"4"}, "4": {"1"}}
	for _, tc := range []struct {
		name  string
		sends map[string][]string
		want  bool
	}{
		{"a pair", map[string][]string{"2": {"1"}}, true},
		{"a ring of four", ring, true},
		{"a chain that ends", map[string][]string{"2": {"3"}}, false},
		{"a ring without this flow", map[string][]string{"2": {"3"}, "3": {"2"}}, false},
	} {
		env := Env{Self: "1", SendsTo: func(id string) []string { return tc.sends[id] }}
		_, fs := Check(d, env)
		got := len(fs) == 1 && fs[0].Code == FindFlowRound && fs[0].NodeID == "on" && fs[0].Severity == SeverityWarning
		if got != tc.want || (!tc.want && len(fs) != 0) {
			t.Errorf("%s: findings %s", tc.name, show(fs))
		}
	}
	// The fallback too
	fb := newFlow().node("start", TypeStart, StartConfig{}).node("bye", TypeDisconnect, bye()).edge("start", "next", "bye").Document
	fb.Fallback = to("2")
	_, fs := Check(fb, Env{Self: "1", SendsTo: func(id string) []string { return map[string][]string{"2": {"1"}}[id] }})
	if len(fs) != 1 || fs[0].Code != FindFlowRound || fs[0].Field != "fallback" {
		t.Errorf("fallback: findings %s", show(fs))
	}
	if got := FlowTargets(d); !slices.Equal(got, []string{"2"}) {
		t.Errorf("targets %v", got)
	}
}
