//go:build calls

package calls_test

import (
	"strings"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/calls"
	"github.com/neodeskapp/neopbx/neopbx-server/carriersim"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/phonefarm"
)

// Calls between NeoPBX and the outside world. Every trunk is the carrier
// simulator; no test sends anything anywhere else (docs/call-tests.md).

func outsideUsers() []calls.Extension {
	return []calls.Extension{
		{ID: "alice", Number: "201", Name: "Alice Example", DepartmentID: "d1", OutboundCallerID: carriersim.AddressDID(1),
			Devices: []calls.Device{{ID: "a1"}}},
		{ID: "bob", Number: "202", Name: "Bob Example", DepartmentID: "d1", Devices: []calls.Device{{ID: "b1"}}},
	}
}

func outsideSetup(change func(r *engine.Routing)) calls.Setup {
	return calls.Setup{
		Extensions: outsideUsers(),
		Carrier:    &carriersim.Options{Phones: []carriersim.Phone{{User: "outside"}}},
		Routing: func(p *calls.PBX) *engine.Routing {
			r := calls.SimRouting(p, map[string]string{carriersim.RegistrationDID(1): "alice", carriersim.AddressDID(2): "bob"})
			if change != nil {
				change(r)
			}
			return r
		},
	}
}

func TestDIDCallFromTheSimulatorRingsTheExtension(t *testing.T) {
	t.Parallel()
	pbx := calls.Start(t, outsideSetup(nil))
	ctx := pbx.Context()
	must(t, pbx.Carrier.WaitRegistered(ctx, carriersim.RegistrationUser))
	outside, err := pbx.Carrier.RegisterPhone(ctx, pbx.Farm, "outside")
	must(t, err)
	out, err := outside.Dial(ctx, carriersim.RegistrationDID(1))
	must(t, err)
	in, err := pbx.Phone("a1").WaitCall(ctx)
	must(t, err)
	must(t, in.Answer(ctx))
	must(t, out.WaitAnswered(ctx))
	must(t, out.HearsOnly(ctx, pbx.Phone("a1").Tone()))
	must(t, in.HearsOnly(ctx, outside.Tone()))
	must(t, out.Hangup(ctx))
	rec, err := pbx.WaitEnded(ctx, "c1")
	must(t, err)
	number := pbx.Carrier.Phones()[0].Number
	if rec.Direction != engine.DirectionInbound || rec.DID != carriersim.RegistrationDID(1) || rec.TrunkID != calls.TrunkRegistration ||
		rec.From.Number != number || rec.Outcome != engine.OutcomeAnswered || rec.AnsweredBy == nil || rec.AnsweredBy.DeviceID != "a1" {
		t.Errorf("record %+v", rec)
	}
	pbx.AssertIdle(ctx)
}

func TestOutboundCallReachesTheSimulatorWithTheCallerID(t *testing.T) {
	t.Parallel()
	pbx := calls.Start(t, outsideSetup(nil))
	ctx := pbx.Context()
	outside, err := pbx.Carrier.RegisterPhone(ctx, pbx.Farm, "outside")
	must(t, err)
	number := pbx.Carrier.Phones()[0].Number
	out, err := pbx.Phone("a1").Dial(ctx, carriersim.National(number))
	must(t, err)
	in, err := outside.WaitCall(ctx)
	must(t, err)
	must(t, in.Answer(ctx))
	must(t, out.WaitAnswered(ctx))
	must(t, out.HearsOnly(ctx, outside.Tone()))
	must(t, in.HearsOnly(ctx, pbx.Phone("a1").Tone()))
	sim, err := pbx.Carrier.WaitRecord(ctx, func(r carriersim.Record) bool { return r.Source == "pbx" })
	must(t, err)
	// The rule's first trunk, the number in the trunk's national form,
	// Alice's own number in E.164 in From and P-Asserted-Identity.
	if sim.Trunk != carriersim.Address || sim.Number != carriersim.National(number) || sim.CallerNumber != carriersim.AddressDID(1) ||
		!strings.Contains(sim.FromHeader, carriersim.AddressDID(1)) || !strings.Contains(sim.PAI, carriersim.AddressDID(1)) {
		t.Errorf("the simulator saw %+v", sim)
	}
	must(t, out.Hangup(ctx))
	rec, err := pbx.WaitEnded(ctx, "c1")
	must(t, err)
	if rec.Direction != engine.DirectionOutbound || rec.TrunkID != calls.TrunkAddress || rec.CallerIDPresented != carriersim.AddressDID(1) ||
		rec.To.Number != number || rec.Outcome != engine.OutcomeAnswered {
		t.Errorf("record %+v", rec)
	}
	pbx.AssertIdle(ctx)
}

func TestAnonymousCallHidesTheNumberAtTheSimulator(t *testing.T) {
	t.Parallel()
	pbx := calls.Start(t, outsideSetup(nil))
	ctx := pbx.Context()
	tone := phonefarm.Tones[5]
	out, err := pbx.Phone("a1").Dial(ctx, "#31#"+carriersim.National(carriersim.ToneNumber(tone)))
	must(t, err)
	must(t, out.WaitAnswered(ctx))
	must(t, out.HearsOnly(ctx, tone))
	sim, err := pbx.Carrier.WaitRecord(ctx, func(r carriersim.Record) bool { return r.Source == "pbx" })
	must(t, err)
	if !strings.Contains(strings.ToLower(sim.FromHeader), "anonymous") || !strings.Contains(sim.Privacy, "id") ||
		strings.Contains(sim.FromHeader, carriersim.AddressDID(1)) {
		t.Errorf("the simulator saw From %q, Privacy %q", sim.FromHeader, sim.Privacy)
	}
	must(t, out.Hangup(ctx))
	rec, err := pbx.WaitEnded(ctx, "c1")
	must(t, err)
	if !rec.Anonymous || rec.CallerIDPresented != "anonymous" {
		t.Errorf("record %+v", rec)
	}
	pbx.AssertIdle(ctx)
}

func TestOutboundFailsOverOn503AndNotOn486(t *testing.T) {
	t.Parallel()
	pbx := calls.Start(t, outsideSetup(nil))
	ctx := pbx.Context()
	must(t, pbx.Carrier.WaitRegistered(ctx, carriersim.RegistrationUser))
	failing := carriersim.National(carriersim.FailingNumber(503))
	out, err := pbx.Phone("a1").Dial(ctx, failing)
	must(t, err)
	must(t, out.WaitEnded(ctx))
	rec, err := pbx.WaitEnded(ctx, "c1")
	must(t, err)
	tried := map[carriersim.Trunk]bool{}
	recs, err := pbx.Carrier.Records(ctx)
	must(t, err)
	for _, r := range recs {
		if r.Source == "pbx" && r.Number == failing {
			tried[r.Trunk] = true
		}
	}
	// 503 on the first trunk: the second one is tried too.
	if !tried[carriersim.Address] || !tried[carriersim.Registration] || rec.Outcome != engine.OutcomeTrunksFailed {
		t.Errorf("tried %v, outcome %s", tried, rec.Outcome)
	}

	busy := carriersim.National(carriersim.BusyNumber(1))
	out, err = pbx.Phone("a1").Dial(ctx, busy)
	must(t, err)
	must(t, out.WaitEnded(ctx))
	rec, err = pbx.WaitEnded(ctx, "c2")
	must(t, err)
	recs, err = pbx.Carrier.Records(ctx)
	must(t, err)
	n := 0
	for _, r := range recs {
		if r.Source == "pbx" && r.Number == busy {
			n++
		}
	}
	if n != 1 || rec.Outcome != engine.OutcomeBusy {
		t.Errorf("a busy number went to %d trunks, outcome %s", n, rec.Outcome)
	}
	pbx.AssertIdle(ctx)
}

func TestBlockedNumberNeverReachesATrunk(t *testing.T) {
	t.Parallel()
	blocked := carriersim.ToneNumber(phonefarm.Tones[3])
	pbx := calls.Start(t, outsideSetup(func(r *engine.Routing) {
		r.Blocked = []engine.Block{{Pattern: blocked, Direction: "outbound"}}
	}))
	ctx := pbx.Context()
	out, err := pbx.Phone("a1").Dial(ctx, carriersim.National(blocked))
	must(t, err)
	must(t, out.WaitEnded(ctx))
	rec, err := pbx.WaitEnded(ctx, "c1")
	must(t, err)
	if rec.Outcome != engine.OutcomeBlocked {
		t.Errorf("outcome %s", rec.Outcome)
	}
	recs, err := pbx.Carrier.Records(ctx)
	must(t, err)
	for _, r := range recs {
		if r.Source == "pbx" {
			t.Errorf("the simulator got a call: %+v", r)
		}
	}
	pbx.AssertIdle(ctx)
}

func TestEmergencyCallFromABarredDeviceThroughTheEngine(t *testing.T) {
	t.Parallel()
	setup := outsideSetup(func(r *engine.Routing) {
		r.Blocked = []engine.Block{{Pattern: "*", Direction: "outbound"}}
	})
	setup.Extensions[0].OutboundCalls = engine.OutboundInternal
	setup.Extensions[0].Devices[0].EmergencyCallerID = aliceEmergencyCallerID
	setup.Carrier = &carriersim.Options{Phones: []carriersim.Phone{{User: "operator"}}, EmergencyOperator: "operator"}
	pbx := calls.Start(t, setup)
	ctx := pbx.Context()
	operator, err := pbx.Carrier.RegisterPhone(ctx, pbx.Farm, "operator")
	must(t, err)
	a1 := pbx.Phone("a1")
	// An outside-line 0 before 112, as people dial out of habit.
	out, err := a1.Dial(ctx, "0112")
	must(t, err)
	in, err := operator.WaitCall(ctx)
	must(t, err)
	must(t, in.Answer(ctx))
	must(t, out.WaitAnswered(ctx))
	must(t, out.HearsOnly(ctx, operator.Tone()))
	must(t, in.HearsOnly(ctx, a1.Tone()))
	sim, err := pbx.Carrier.WaitRecord(ctx, func(r carriersim.Record) bool { return r.Emergency() })
	must(t, err)
	if sim.Number != "112" || sim.Trunk != carriersim.Address || sim.CallerNumber != aliceEmergencyCallerID ||
		!strings.Contains(sim.PAI, aliceEmergencyCallerID) {
		t.Errorf("the emergency sink saw %+v", sim)
	}
	must(t, out.Hangup(ctx))
	rec, err := pbx.WaitEnded(ctx, "c1")
	must(t, err)
	if !rec.Emergency || rec.Direction != engine.DirectionEmergency || rec.To.Number != "112" || rec.Outcome != engine.OutcomeAnswered {
		t.Errorf("record %+v", rec)
	}
	pbx.AssertIdle(ctx)
}

func TestTrunkCallLimitSendsTheNextCallToTheNextTrunk(t *testing.T) {
	t.Parallel()
	pbx := calls.Start(t, outsideSetup(func(r *engine.Routing) {
		tr := r.Trunks[calls.TrunkAddress]
		tr.CallLimit = 1
		r.Trunks[calls.TrunkAddress] = tr
	}))
	ctx := pbx.Context()
	must(t, pbx.Carrier.WaitRegistered(ctx, carriersim.RegistrationUser))
	first, err := pbx.Phone("a1").Dial(ctx, carriersim.National(carriersim.RingingNumber(1)))
	must(t, err)
	must(t, first.WaitRinging(ctx))
	second, err := pbx.Phone("b1").Dial(ctx, carriersim.National(carriersim.RingingNumber(2)))
	must(t, err)
	must(t, second.WaitRinging(ctx))
	recs, err := pbx.Carrier.Records(ctx)
	must(t, err)
	trunks := map[string]carriersim.Trunk{}
	for _, r := range recs {
		if r.Source == "pbx" {
			trunks[r.Number] = r.Trunk
		}
	}
	if trunks[carriersim.National(carriersim.RingingNumber(1))] != carriersim.Address ||
		trunks[carriersim.National(carriersim.RingingNumber(2))] != carriersim.Registration {
		t.Errorf("trunks %v", trunks)
	}
	must(t, first.Hangup(ctx))
	must(t, second.Hangup(ctx))
	for _, id := range []string{"c1", "c2"} {
		if _, err := pbx.WaitEnded(ctx, id); err != nil {
			t.Fatal(err)
		}
	}
	pbx.AssertIdle(ctx)
}
