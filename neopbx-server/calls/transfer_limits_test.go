//go:build calls

package calls_test

import (
	"context"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calls"
	"github.com/neodeskapp/neopbx/neopbx-server/carriersim"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
)

// limitGuard lets an extension have max outside calls at once, and none
// at all to a number in spent.
type limitGuard struct {
	max   int
	spent map[string]bool
}

func (g *limitGuard) CountryAllowed(engine.Extension, string) bool { return true }

func (g *limitGuard) Admit(_ engine.Extension, e164 string, live int) string {
	if g.max > 0 && live >= g.max {
		return engine.GuardTooManyCalls
	}
	if g.spent[e164] {
		return engine.GuardDailyMinutes
	}
	return ""
}

func (g *limitGuard) MaxDuration(engine.Extension) time.Duration { return 0 }

// Bob talks to alice, holds her and calls an outside number at the
// carrier simulator that rings. His phone then joins the two calls while
// the outside number still rings (REFER with Replaces, the number in
// Refer-To) (#1140).
func TestATransferToARingingOutsideCallFollowsTheCallLimits(t *testing.T) {
	t.Parallel()
	target := carriersim.RingingNumber(7)
	// The trunk dials in the national form, as the simulator records it.
	national := "0" + target[3:]
	for _, tc := range []struct {
		name    string
		guard   *limitGuard
		refused bool
	}{
		// One outside call at a time: the ringing call is that one and
		// ends for the transfer, so alice goes to the number.
		{"one outside call at a time", &limitGuard{max: 1}, false},
		// The minutes to the number are spent: refused, and bob keeps
		// both calls with the outside number still ringing.
		{"minutes spent", &limitGuard{spent: map[string]bool{}}, true},
	} {
		t.Run(tc.name, func(t *testing.T) {
			t.Parallel()
			pbx := calls.Start(t, outsideSetup(func(r *engine.Routing) { r.Guard = tc.guard }))
			ctx := pbx.Context()
			first, in := answered(t, pbx)
			must(t, in.Hold(ctx))
			must(t, first.HearsOtherAudio(ctx))
			consult, err := pbx.Phone("b1").Dial(ctx, national)
			must(t, err)
			must(t, consult.WaitRinging(ctx))
			// The number rings at the simulator, not only in bob's ear.
			_, err = pbx.Carrier.WaitRecord(ctx, func(r carriersim.Record) bool { return r.Number == national })
			must(t, err)
			if tc.refused {
				tc.guard.spent[target] = true
			}

			err = in.AttendedTransferTo(ctx, consult, national)
			if tc.refused {
				if err == nil {
					code, werr := in.WaitTransferResult(ctx)
					if werr != nil || code < 300 {
						t.Fatalf("bob's transfer: %d %v, want it refused", code, werr)
					}
				}
				short, cancel := context.WithTimeout(ctx, 2*time.Second)
				defer cancel()
				if consult.WaitEnded(short) == nil {
					t.Fatal("the ringing consultation call ended")
				}
				recs, err := pbx.Carrier.Records(ctx)
				must(t, err)
				if len(recs) != 1 || recs[0].Number != national || recs[0].Ended() {
					t.Fatalf("the carrier saw %+v, want the one call still ringing", recs)
				}
				must(t, consult.Hangup(ctx))
				must(t, first.Hangup(ctx))
				must(t, in.WaitEnded(ctx))
				pbx.AssertIdle(ctx)
				return
			}
			must(t, err)
			if code, err := in.WaitTransferResult(ctx); err != nil || code != 200 {
				t.Fatalf("bob's transfer: %d %v", code, err)
			}
			must(t, consult.WaitEnded(ctx))
			must(t, in.WaitEnded(ctx))
			// The consultation call ended and alice's call rings the
			// number instead.
			_, err = pbx.Carrier.WaitRecord(ctx, func(r carriersim.Record) bool { return r.Number == national && r.Ended() })
			must(t, err)
			_, err = pbx.Carrier.WaitRecord(ctx, func(r carriersim.Record) bool { return r.Number == national && !r.Ended() })
			must(t, err)
			recs, err := pbx.Carrier.Records(ctx)
			must(t, err)
			if len(recs) != 2 {
				t.Errorf("the carrier saw %d calls, want the ended consultation call and alice's", len(recs))
			}
			must(t, first.HearsOtherAudio(ctx))
			must(t, first.Hangup(ctx))
			pbx.AssertIdle(ctx)
		})
	}
}
