package engine

import (
	"context"
	"testing"
)

// A call the API made has its caller answered before the callee rings, so
// Asterisk plays the ringing to it in-band; the call must stop it when the
// callee answers, or the caller hears ringing over the talk.
func TestRingingStopsWhenACallerWhoIsUpAlreadyIsConnected(t *testing.T) {
	h := newRoutingHarness(t)
	if _, err := h.eng.MakeCall(context.Background(), CallRequest{ExtensionID: "alice", DeviceID: "a2", Number: "202"}); err != nil {
		t.Fatal(err)
	}
	h.settle()
	h.a2.Answer()
	h.settle()
	if !h.ast.Did("ring c1-") {
		t.Fatal("the caller got no ringing while Bob rang")
	}
	h.b1.Answer()
	h.settle()
	if !h.ast.Did("stop-ring c1-") {
		t.Fatalf("the ringing was not stopped: %v", h.ast.Actions())
	}
	if err := h.eng.HangUp(context.Background(), "c1"); err != nil {
		t.Fatal(err)
	}
	h.settle()
}
