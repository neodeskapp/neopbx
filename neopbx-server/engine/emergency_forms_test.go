package engine

import (
	"context"
	"testing"
)

// The country's international forms of its emergency numbers are
// emergency calls (#1183): Decide takes the emergency path for them, past
// barring and block lists, and the number that goes out is the bare one.
func TestInternationalFormsOfAnEmergencyNumberAreEmergencyCalls(t *testing.T) {
	h := newRoutingHarness(t, func(r *Routing) {
		r.Blocked = []Block{{Pattern: "*", Direction: "outbound"}}
	})
	alice := h.alice
	alice.OutboundCalls = OutboundInternal
	h.dir.AddExtension(alice)
	ctx := context.Background()
	for in, want := range map[string]string{
		"+49112": "112", "0049112": "112", "+490112": "112", "+49 (0) 110": "110", "49112": "112", "#31#+49112": "112",
	} {
		d, err := h.eng.Route(ctx, "alice", "a1", in, false)
		if err != nil || d.Kind != DecideEmergency || d.Number != want || len(d.Trunks) == 0 {
			t.Errorf("Route(%q) = %s %q %v, want the emergency path to %s", in, d.Kind, d.Number, err, want)
		}
	}
	for _, in := range []string{"+491120", "1120", "+43112"} {
		if d, _ := h.eng.Route(ctx, "alice", "a1", in, false); d.Kind == DecideEmergency {
			t.Errorf("Route(%q) took the emergency path", in)
		}
	}
	h.assertClean()
}
