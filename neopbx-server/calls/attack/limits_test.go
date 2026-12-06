//go:build calls

package attack_test

import (
	"context"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calls"
	"github.com/neodeskapp/neopbx/neopbx-server/carriersim"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store/storetest"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/phonefarm"
	"github.com/neodeskapp/neopbx/neopbx-server/security"
)

// maxCallSeconds is the longest outside call in TestCallLimitsHoldOnRealCalls.
// It leaves room for the steps that need the first call up, also on a
// busy machine.
const maxCallSeconds = 20

// TestCallLimitsHoldOnRealCalls places outside calls through the real
// Asterisk to the carrier simulator with the server's call guard
// (security.CallLimits, read from the store): a second outside call of an
// extension that may have one at a time is refused before any trunk, an
// emergency call still goes through, the answered call ends by itself at
// its maximum duration, and a number in a country that is not allowed
// never reaches the trunk.
func TestCallLimitsHoldOnRealCalls(t *testing.T) {
	ctx := context.Background()
	db := storetest.Migrated(t)
	l := security.DefaultLimits()
	l.AllowedCountries = []string{"43"}
	l.MaxOutboundCalls, l.MaxCallSeconds = 1, maxCallSeconds
	if err := db.InTx(ctx, func(tx *store.Tx) error { return security.SaveServerLimits(ctx, tx, time.Now(), l) }); err != nil {
		t.Fatal(err)
	}
	guard := security.NewCallLimits(db, nil, nil)
	if err := guard.Refresh(ctx); err != nil {
		t.Fatal(err)
	}

	p := calls.Start(t, calls.Setup{
		Extensions: []calls.Extension{{ID: "alice", Number: "201", Name: "Alice Example", DepartmentID: "d1",
			OutboundCallerID: carriersim.AddressDID(1), Devices: []calls.Device{{ID: "a1"}, {ID: "a2"}}}},
		Carrier:           &carriersim.Options{},
		EmergencyCallerID: carriersim.AddressDID(1),
		Routing: func(p *calls.PBX) *engine.Routing {
			r := calls.SimRouting(p, nil)
			r.Guard = guard
			return r
		},
	})
	pctx := p.Context()
	reached := func(number string) bool {
		recs, err := p.Carrier.Records(pctx)
		if err != nil {
			t.Fatal(err)
		}
		for _, r := range recs {
			if r.Source == "pbx" && r.Number == number {
				return true
			}
		}
		return false
	}

	// The first outside call is answered and carries audio both ways.
	tone := phonefarm.Tones[3]
	first, err := p.Phone("a1").Dial(pctx, carriersim.National(carriersim.ToneNumber(tone)))
	if err != nil {
		t.Fatal(err)
	}
	if err := first.WaitAnswered(pctx); err != nil {
		t.Fatal(err)
	}
	answered := time.Now()
	if err := first.HearsOnly(pctx, tone); err != nil {
		t.Fatal(err)
	}

	// A second one from the other device of the same extension is
	// refused before any trunk.
	second := carriersim.National(carriersim.ToneNumber(phonefarm.Tones[4]))
	out, err := p.Phone("a2").Dial(pctx, second)
	if err != nil {
		t.Fatal(err)
	}
	if _, err := out.WaitFailed(pctx); err != nil {
		t.Fatalf("the second outside call was not refused: %v", err)
	}
	rec, err := p.WaitEnded(pctx, "c2")
	if err != nil {
		t.Fatal(err)
	}
	if rec.Outcome != engine.OutcomeLimited || !rec.AnsweredAt.IsZero() || rec.TrunkID != "" {
		t.Errorf("second call: outcome %q, trunk %q, answered %v; want limited, no trunk", rec.Outcome, rec.TrunkID, rec.AnsweredAt)
	}
	if reached(second) {
		t.Error("the refused call reached the carrier")
	}

	// An emergency call passes every limit.
	em, err := p.Phone("a2").Dial(pctx, "112")
	if err != nil {
		t.Fatal(err)
	}
	if err := em.WaitAnswered(pctx); err != nil {
		t.Fatalf("the emergency call was not answered: %v", err)
	}
	if err := em.HearsOnly(pctx, carriersim.EmergencyTone); err != nil {
		t.Fatal(err)
	}
	if err := em.Hangup(pctx); err != nil {
		t.Fatal(err)
	}
	if rec, err := p.WaitEnded(pctx, "c3"); err != nil || !rec.Emergency || rec.AnsweredAt.IsZero() {
		t.Fatalf("emergency call: %+v, %v", rec, err)
	}

	// The first call ends by itself at its maximum duration. The farm's
	// contexts end after its own timeout, so the wait gets one that holds
	// the whole duration and a minute more.
	wctx, cancel := context.WithTimeout(ctx, maxCallSeconds*time.Second+time.Minute)
	defer cancel()
	if err := first.WaitEnded(wctx); err != nil {
		t.Fatalf("the call outlived its maximum duration: %v", err)
	}
	pctx = p.Context()
	if took := time.Since(answered); took < (maxCallSeconds-1)*time.Second {
		t.Errorf("the call ended after %s, before its maximum duration of %d seconds", took, maxCallSeconds)
	}
	rec, err = p.WaitEnded(pctx, "c1")
	if err != nil {
		t.Fatal(err)
	}
	if rec.Outcome != engine.OutcomeAnswered || rec.EndedBy != engine.EndedBySystem || len(rec.Segments) == 0 ||
		rec.Segments[len(rec.Segments)-1].Result != engine.SegmentMaxDuration {
		t.Errorf("first call: %+v", rec)
	}

	// A number in a country that is not allowed is refused before any
	// trunk. The number is in Ofcom's range for drama (+44 20 7946 0xxx).
	foreign := "00442079460000"
	out, err = p.Phone("a1").Dial(pctx, foreign)
	if err != nil {
		t.Fatal(err)
	}
	if _, err := out.WaitFailed(pctx); err != nil {
		t.Fatalf("the call abroad was not refused: %v", err)
	}
	rec, err = p.WaitEnded(pctx, "c4")
	if err != nil {
		t.Fatal(err)
	}
	if rec.Outcome != engine.OutcomeBlocked || rec.TrunkID != "" {
		t.Errorf("call abroad: outcome %q, trunk %q; want blocked, no trunk", rec.Outcome, rec.TrunkID)
	}
	if reached(foreign) || reached("+442079460000") {
		t.Error("the call abroad reached the carrier")
	}
	p.AssertIdle(pctx)
}
