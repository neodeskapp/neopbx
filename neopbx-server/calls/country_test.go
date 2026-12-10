//go:build calls

package calls_test

import (
	"fmt"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/calls"
	"github.com/neodeskapp/neopbx/neopbx-server/carriersim"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
)

// A server in Austria sends Austria's emergency numbers to the emergency
// trunk, also with an outside-line 0 in front, and the carrier's
// emergency sink answers them. The simulator stands in for the carrier;
// no call leaves the sandbox.
func TestAnAustrianServerRoutesAustriasEmergencyNumbers(t *testing.T) {
	t.Parallel()
	setup := outsideSetup(nil)
	setup.Country = "AT"
	pbx := calls.Start(t, setup)
	ctx := pbx.WaitRegistered()
	a1 := pbx.Phone("a1")
	for i, tc := range []struct{ dial, number string }{{"133", "133"}, {"0144", "144"}} {
		out, err := a1.Dial(ctx, tc.dial)
		must(t, err)
		must(t, out.WaitAnswered(ctx))
		must(t, out.HearsOnly(ctx, carriersim.EmergencyTone))
		sim, err := pbx.Carrier.WaitRecord(ctx, func(r carriersim.Record) bool { return r.Emergency() && r.Number == tc.number })
		must(t, err)
		if sim.Trunk != carriersim.Address {
			t.Errorf("%s went through %q, want the emergency trunk", tc.dial, sim.Trunk)
		}
		must(t, out.Hangup(ctx))
		rec, err := pbx.WaitEnded(ctx, fmt.Sprintf("c%d", i+1))
		must(t, err)
		if !rec.Emergency || rec.Direction != engine.DirectionEmergency || rec.To.Number != tc.number {
			t.Errorf("%s: record %+v", tc.dial, rec)
		}
	}
	pbx.AssertIdle(ctx)
}

// With the engine down, the failsafe of a Swiss server still sends
// Switzerland's 144 to the emergency trunk.
func TestTheFailsafeOfASwissServerRoutesSwitzerlandsEmergencyNumbers(t *testing.T) {
	t.Parallel()
	pbx := calls.Start(t, calls.Setup{
		Extensions:        failsafeUsers(),
		Carrier:           &carriersim.Options{},
		Country:           "CH",
		EmergencyCallerID: serverEmergencyCallerID,
	})
	ctx := pbx.Context()
	pbx.StopEngine()
	out, err := pbx.Phone("a1").Dial(ctx, "144")
	must(t, err)
	must(t, out.WaitAnswered(ctx))
	must(t, out.HearsOnly(ctx, carriersim.EmergencyTone))
	sim, err := pbx.Carrier.WaitRecord(ctx, func(r carriersim.Record) bool { return r.Emergency() })
	must(t, err)
	if sim.Number != "144" || sim.Trunk != carriersim.Address {
		t.Errorf("the sink saw %q through %q", sim.Number, sim.Trunk)
	}
	must(t, out.Hangup(ctx))
}
