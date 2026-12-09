package callflows

import (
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
