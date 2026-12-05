package queues

import (
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/fake"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
)

// A caller sent from one queue on to another waits in a new holding bridge;
// the first one's late BridgeDestroyed must not be taken for the second's,
// or the second is left in Asterisk after the call.
func TestOverflowIntoAnotherQueueLeavesNoHoldingBridge(t *testing.T) {
	h := newHarness(t)
	ag := h.agents(1, fake.Behaviour{})
	k := h.callers(1)
	q1 := h.queue("q1", "801", RingAll, 0, func(q *Queue) {
		q.MaxWait = 10 * time.Second
		q.Timeout = engine.Ref{Kind: Kind, ID: "q2"}
	})
	q2 := h.queue("q2", "802", RingAll, 1)
	h.load(q1, q2)
	k[0].Dial("801")
	h.advance(10 * time.Second)
	if !ag[0].Ringing() {
		t.Fatal("the agent of q2 does not ring")
	}
	ag[0].Answer()
	h.settle()
	if !k[0].TalksTo(ag[0]) {
		t.Fatal("the caller does not talk to the agent of q2")
	}
	k[0].HangUp()
	h.settle()
	h.assertClean()
}
