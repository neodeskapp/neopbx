package callflows

import (
	"fmt"
	"slices"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
)

// within runs f and stops the test binary when f does not come back in
// time. A call that goes round without end holds the engine's loop; a
// t.Fatal (the harness's own, too) would then wait for it in the
// harness's cleanup until go test's time-out. A panic on the timer's
// goroutine ends the run in seconds, with the message and every stack.
// The timer is stopped only when f returns, not when the test fails.
func within(t *testing.T, d time.Duration, f func()) {
	t.Helper()
	name := t.Name()
	timer := time.AfterFunc(d, func() {
		panic(fmt.Sprintf("%s: the run did not come back within %s: the call goes round without end", name, d))
	})
	f()
	timer.Stop()
}

func flowSegments(h *harness) (int, engine.Segment) {
	var last engine.Segment
	n := 0
	for _, s := range h.record("c1").Segments {
		if s.Kind == SegmentCallFlow {
			last = s
			n++
		}
	}
	return n, last
}

// A flow that sends the call to itself and is its own fallback: at the
// visit limit the fallback is a call flow, so the caller hears "not
// available" and the call ends.
func TestAFlowThatIsItsOwnFallbackEndsTheCall(t *testing.T) {
	self := &calling.Destination{Kind: Kind, ID: "1"}
	d := newFlow().node("start", TypeStart, StartConfig{}).
		node("again", TypeTransfer, TransferConfig{Target: "destination", Destination: self}).
		edge("start", "next", "again").Document
	d.Fallback = self
	var h *harness
	within(t, 10*time.Second, func() {
		h = newHarness(t, d)
		h.callIn()
		h.advance(10 * time.Second)
	})
	if !slices.Contains(h.plays(), "1400") {
		t.Errorf("the caller did not hear that the service is not available: %v", h.plays())
	}
	if h.trunk.Calls() != 0 {
		t.Error("the call goes on")
	}
	if n, last := flowSegments(h); n != MaxVisits+1 || last.Result != ResultLoopLimit {
		t.Errorf("%d flow segments, the last %+v", n, last)
	}
	h.clean()
}

// A flow whose fallback is not a call flow but sends the call back to it
// (a ring group, queue or voice menu that ends at the flow) takes that
// fallback once at the visit limit; the next entry ends the call.
func TestTheLimitFallbackThatSendsTheCallBackIsTakenOnce(t *testing.T) {
	d := newFlow().node("start", TypeStart, StartConfig{}).
		node("again", TypeTransfer, TransferConfig{Target: "destination", Destination: &calling.Destination{Kind: Kind, ID: "1"}}).
		edge("start", "next", "again").Document
	d.Fallback = &calling.Destination{Kind: KindExternal, ID: "back:1"}
	var h *harness
	within(t, 10*time.Second, func() {
		h = newHarness(t, d)
		h.callIn()
		h.advance(10 * time.Second)
	})
	back := 0
	for _, r := range h.externals {
		if r == KindExternal+":back:1" {
			back++
		}
	}
	if back != 1 {
		t.Errorf("the fallback took the call %d times, want once: %v", back, h.externals)
	}
	if !slices.Contains(h.plays(), "1400") {
		t.Errorf("the caller did not hear that the service is not available: %v", h.plays())
	}
	if h.trunk.Calls() != 0 {
		t.Error("the call goes on")
	}
	if n, last := flowSegments(h); n != MaxVisits+2 || last.Result != ResultLoopLimit {
		t.Errorf("%d flow segments, the last %+v", n, last)
	}
	h.clean()
}

// The longest stretch a call holds the engine's loop without waiting:
// every flow it enters runs its quick steps up to the limit and sends the
// call to the next one. It must stay short, so one looping call cannot
// starve the others.
func TestTheLongestQuickStretchOfACallIsShort(t *testing.T) {
	docs := make([]Document, 2)
	for i := range docs {
		f := newFlow().variable("n", "number", "0").node("start", TypeStart, StartConfig{})
		prev := "start"
		for j := 0; j < MaxQuickSteps-3; j++ {
			id := "s" + string(rune('a'+j/26)) + string(rune('a'+j%26))
			f = f.node(id, TypeSet, SetConfig{Assignments: []Assignment{{Variable: "n", Value: "n + 1"}}}).edge(prev, "next", id)
			prev = id
		}
		next := &calling.Destination{Kind: Kind, ID: []string{"2", "1"}[i]}
		d := f.node("on", TypeTransfer, TransferConfig{Target: "destination", Destination: next}).edge(prev, "next", "on").Document
		docs[i] = d
	}
	var h *harness
	var took time.Duration
	within(t, 10*time.Second, func() {
		h = newHarness(t, docs...)
		start := time.Now()
		h.callIn()
		took = time.Since(start)
		h.advance(10 * time.Second)
	})
	steps := len(h.traces)
	t.Logf("%d trace events in %s", steps, took)
	if n, _ := flowSegments(h); n != MaxVisits+1 {
		t.Errorf("%d flow segments", n)
	}
	if took > 2*time.Second {
		t.Errorf("the call held the engine for %s", took)
	}
	h.clean()
}
