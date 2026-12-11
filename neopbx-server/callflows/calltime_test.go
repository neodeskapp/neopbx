package callflows

import (
	"slices"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
)

// waitingFlow asks for a key without end and sends the call to the other
// flow when its time is up.
func waitingFlow(seconds int, other string) Document {
	d := newFlow().node("start", TypeStart, StartConfig{}).
		node("menu", TypeMenu, MenuConfig{Prompts: prompt("ivr.welcome"), Options: []string{"1"}, TimeoutSeconds: 5}).
		node("bye", TypeDisconnect, bye()).
		edge("start", "next", "menu").edge("menu", "1", "bye").edge("menu", "timeout", "menu").edge("menu", "invalid", "menu").Document
	d.Limits.MaxSeconds = seconds
	d.Fallback = &calling.Destination{Kind: Kind, ID: other}
	return d
}

// Two flows that wait for a key and send the call to each other when their
// time is up: the call's time over all its flows ends at the longest of
// their max_seconds from the first entry (#1268), so the second flow gets
// what is left of it and the caller hears "not available" then, not after
// each flow's own time again and again.
func TestACallsTimeInAllItsFlowsEndsAtTheLongestLimit(t *testing.T) {
	var h *harness
	within(t, 20*time.Second, func() {
		h = newHarness(t, waitingFlow(60, "2"), waitingFlow(90, "1"))
		h.callIn()
		h.advance(61 * time.Second)
		if h.trunk.Calls() == 0 {
			t.Fatal("the call ended at the first flow's limit")
		}
		// The second flow's 90 seconds count from the first entry
		h.advance(35 * time.Second)
	})
	if h.trunk.Calls() != 0 {
		t.Fatal("the call goes on past 90 seconds from its first entry")
	}
	if !slices.Contains(h.plays(), "1400") {
		t.Errorf("the caller did not hear that the service is not available: %v", h.plays())
	}
	if n, last := flowSegments(h); n != 2 || last.Result != ResultLimit {
		t.Errorf("%d flow segments, the last %+v", n, last)
	}
	h.clean()
}
