//go:build calls

package calls_test

import (
	"context"
	"fmt"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/calls"
	"github.com/neodeskapp/neopbx/neopbx-server/carriersim"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/incoming"
	"github.com/neodeskapp/neopbx/neopbx-server/ivr"
	"github.com/neodeskapp/neopbx/neopbx-server/phonefarm"
	"github.com/neodeskapp/neopbx/neopbx-server/queues/queuestore"
	"github.com/neodeskapp/neopbx/neopbx-server/ringgroups"
	"github.com/neodeskapp/neopbx/neopbx-server/voicemail"
)

// The console's line "what happens when someone calls" (package incoming)
// against real calls: for numbers set up in different ways, a call from
// the carrier simulator ends where the number's path says, while the
// office hours are closed.

// pathRecords gives package incoming the menus the engine runs; the test
// has no other records.
type pathRecords struct{ menus menuStore }

func (r pathRecords) Menu(ctx context.Context, id int64) (ivr.Menu, error) {
	return r.menus.Menu(ctx, id)
}
func (pathRecords) RingGroup(context.Context, int64) (ringgroups.RingGroup, error) {
	return ringgroups.RingGroup{}, ringgroups.ErrRingGroupNotFound
}
func (pathRecords) Queue(context.Context, int64) (queuestore.Queue, error) {
	return queuestore.Queue{}, queuestore.ErrQueueNotFound
}
func (pathRecords) Extension(context.Context, int64) (calling.Extension, error) {
	return calling.Extension{}, calling.ErrExtensionNotFound
}
func (pathRecords) Box(context.Context, int64) (voicemail.Box, error) {
	return voicemail.Box{}, voicemail.ErrNoBox
}

func extRef(id string) *calling.Destination {
	return &calling.Destination{Kind: calling.KindExtension, ID: id}
}

func TestTheIncomingPathSaysWhereTheCallGoes(t *testing.T) {
	t.Parallel()
	menus := menuStore{
		// 1 rings Bob; no key sends the caller to Alice.
		1: {ID: 1, Number: "500", DepartmentID: 1, Name: "Main", TimeoutSeconds: 10, MaxInvalid: 3, Repeats: 2,
			Greetings:          []ivr.Greeting{{Prompt: "ivr.welcome"}},
			Options:            []ivr.Option{{Key: "1", Action: ivr.ActionDestination, Destination: extRef("bob")}},
			TimeoutDestination: extRef("alice")},
		// No key at all: after one wait the call goes to Alice.
		2: {ID: 2, Number: "501", DepartmentID: 1, Name: "Quick", TimeoutSeconds: 1, MaxInvalid: 1, Repeats: 0,
			Greetings:          []ivr.Greeting{{Prompt: "ivr.welcome"}},
			Options:            []ivr.Option{{Key: "1", Action: ivr.ActionDestination, Destination: extRef("bob")}},
			TimeoutDestination: extRef("alice")},
	}
	ref := func(kind, id string) engine.Ref { return engine.Ref{Kind: engine.DestinationKind(kind), ID: id} }
	alice, bob := ref(calling.KindExtension, "alice"), ref(calling.KindExtension, "bob")
	office := engine.Hours{Schedule: "office"}
	var routing *engine.Routing
	reg := func(n int) string { return carriersim.RegistrationDID(n) }
	pbx := startIVR(t, ivrSetup(menus, func(r *engine.Routing) {
		routing = r
		r.Hours = fixedHours{"office": engine.HoursClosed}
		did := func(number, trunk string, dest engine.Ref, hours engine.Hours) {
			r.DIDs[number] = engine.DID{Number: number, TrunkID: trunk, DepartmentID: "d1", Destination: dest, Hours: hours}
		}
		did(reg(1), calls.TrunkRegistration, ref(ivr.Kind, "1"), engine.Hours{})
		// Closed office hours with a destination of their own.
		did(reg(2), calls.TrunkRegistration, alice, engine.Hours{Schedule: "office", Closed: bob})
		// Closed office hours without one: the call goes where it goes anyway.
		did(reg(3), calls.TrunkRegistration, alice, office)
		// A rule for every caller with closed office hours beats the DID.
		did(reg(4), calls.TrunkRegistration, bob, engine.Hours{})
		r.Inbound = append(r.Inbound, engine.InboundRule{ID: "r1", DID: reg(4), Pattern: "*", Destination: bob,
			Hours: engine.Hours{Schedule: "office", Closed: alice}})
		// A caller rule for one number only does not change the path.
		r.Inbound = append(r.Inbound, engine.InboundRule{ID: "r2", DID: reg(4), Pattern: "+4930999*", Destination: bob})
		// No destination: the trunk's default takes the call.
		did(reg(5), calls.TrunkRegistration, engine.Ref{}, engine.Hours{})
		t := r.Trunks[calls.TrunkRegistration]
		t.Default = bob
		r.Trunks[calls.TrunkRegistration] = t
		did(reg(6), calls.TrunkRegistration, ref(ivr.Kind, "2"), engine.Hours{})
		// No destination on a trunk without a default: refused.
		did(carriersim.AddressDID(3), calls.TrunkAddress, engine.Ref{}, engine.Hours{})
	}))

	path := func(number string) []incoming.Step {
		t.Helper()
		paths, err := incoming.Paths(context.Background(), incoming.Sources{Routing: routing, Records: pathRecords{menus}, Now: time.Now()},
			[]calling.DID{{ID: 1, Number: number}})
		if err != nil {
			t.Fatal(err)
		}
		// The office is closed: the path outside office hours, or the one
		// path when office hours change nothing.
		if paths[0].Closed != nil {
			return paths[0].Closed
		}
		return paths[0].Open
	}
	device := map[string]string{"alice": "a1", "bob": "b1"}

	ctx := pbx.WaitRegistered()
	outside, err := pbx.Carrier.RegisterPhone(ctx, pbx.Farm, "outside")
	must(t, err)
	callID := 0
	// answerAt calls a number, lets key press keys after the greeting, and
	// checks that the step's extension answers.
	answerAt := func(number string, step incoming.Step, key func(ctx context.Context, out *phonefarm.Call)) {
		t.Helper()
		callID++
		id := fmt.Sprintf("c%d", callID)
		ctx := pbx.Context()
		if step.Kind != calling.KindExtension || device[step.ID] == "" {
			t.Fatalf("%s: the path ends at %+v", number, step)
		}
		out, err := outside.Dial(ctx, number)
		must(t, err)
		if key != nil {
			key(ctx, out)
		}
		in, err := pbx.Phone(device[step.ID]).WaitCall(ctx)
		if err != nil {
			t.Fatalf("%s: %s did not ring: %v", number, step.ID, err)
		}
		must(t, in.Answer(ctx))
		must(t, out.WaitAnswered(ctx))
		if _, err := pbx.WaitRecord(ctx, id, func(r engine.CallRecord) bool { return !r.AnsweredAt.IsZero() }); err != nil {
			t.Fatal(err)
		}
		must(t, out.Hangup(ctx))
		rec, err := pbx.WaitEnded(ctx, id)
		must(t, err)
		if rec.AnsweredBy == nil || rec.AnsweredBy.DeviceID != device[step.ID] {
			t.Errorf("%s: answered by %+v, the path says %s", number, rec.AnsweredBy, step.ID)
		}
		pbx.AssertIdle(ctx)
	}

	// The menu: its first key rings Bob, as the line says.
	p := path(reg(1))
	if len(p) != 2 || p[0].Kind != ivr.Kind || len(p[0].Keys) != 1 || p[0].Keys[0].Key != "1" {
		t.Fatalf("menu path %+v", p)
	}
	answerAt(reg(1), p[0].Keys[0].Step, func(ctx context.Context, out *phonefarm.Call) {
		must(t, out.WaitAnswered(ctx))
		must(t, out.Hears(ctx, greetingTone))
		must(t, out.SendDTMF(ctx, "1"))
	})
	for _, number := range []string{reg(2), reg(3), reg(4), reg(5)} {
		p := path(number)
		if len(p) == 0 {
			t.Fatalf("%s: no path", number)
		}
		answerAt(number, p[0], nil)
	}
	// No key pressed: the call goes to the menu's no-key step.
	p = path(reg(6))
	if len(p) != 2 || p[1].When != incoming.WhenNoKey {
		t.Fatalf("quick menu path %+v", p)
	}
	answerAt(reg(6), p[1], nil)

	// Refused: the caller gets a failure and nothing rings.
	p = path(carriersim.AddressDID(3))
	if len(p) != 1 || p[0].Kind != incoming.KindRefuse || p[0].Reason != incoming.ReasonNotSet {
		t.Fatalf("refused path %+v", p)
	}
	callID++
	out, err := outside.Dial(ctx, carriersim.AddressDID(3))
	must(t, err)
	if _, err := out.WaitFailed(ctx); err != nil {
		t.Fatal(err)
	}
	rec, err := pbx.WaitEnded(ctx, fmt.Sprintf("c%d", callID))
	must(t, err)
	if rec.Outcome != engine.OutcomeUnknownNumber {
		t.Errorf("refused call %+v", rec)
	}
	pbx.AssertIdle(ctx)
}
