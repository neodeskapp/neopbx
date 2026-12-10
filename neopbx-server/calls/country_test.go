//go:build calls

package calls_test

import (
	"fmt"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/calls"
	"github.com/neodeskapp/neopbx/neopbx-server/carriersim"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/numbering"
)

// A server in Austria or Switzerland sends its country's emergency
// numbers, in the forms its number plan gives, to the emergency trunk, with
// the engine running and through the failsafe with the engine stopped, and
// the carrier's emergency sink hears the bare number. Numbers that only
// look like one (a digit more, another country's code, Germany's 110) are
// not taken for one. The simulator stands in for the carrier; no call
// leaves the sandbox. Every form of every number is checked against the
// plan without Asterisk in engine.TestEveryFormOfAnAustrianOrSwissEmergencyNumberIsAnEmergencyCall
// and astconf.TestFailsafeTakesExactlyTheEnginesEmergencyNumbers.
func TestAustrianAndSwissEmergencyNumbersReachTheEmergencySink(t *testing.T) {
	t.Parallel()
	for _, tc := range []struct {
		country    string
		forms      map[string]string
		lookalikes []string
	}{
		{"AT", map[string]string{
			"133":         "133",
			"0144":        "144",
			"+43122":      "122",
			"0043-128":    "128",
			"+43(0)140":   "140",
			"#31#141":     "141",
			"*31#0043147": "147",
		}, []string{"1330", "1450", "110", "+41144", "+431420"}},
		{"CH", map[string]string{
			"144":        "144",
			"1414":       "1414",
			"01415":      "1415",
			"+41117":     "117",
			"0041%20118": "118",
			"+41(0)145":  "145",
			"#31#+41143": "143",
		}, []string{"14140", "1416", "110", "+43133", "+411440"}},
	} {
		for _, mode := range []string{"engine", "failsafe"} {
			t.Run(tc.country+"/"+mode, func(t *testing.T) {
				t.Parallel()
				setup := emergencyFormsSetup(mode == "failsafe")
				setup.Country = tc.country
				pbx := calls.Start(t, setup)
				ctx := pbx.Context()
				a1 := pbx.Phone("a1")
				seen, placed := 0, 0
				for dialled, want := range tc.forms {
					placed++
					out, err := a1.Dial(ctx, dialled)
					must(t, err)
					if err := out.WaitAnswered(ctx); err != nil {
						t.Errorf("%s: %v", dialled, err)
						continue
					}
					must(t, out.HearsOnly(ctx, carriersim.EmergencyTone))
					must(t, out.Hangup(ctx))
					seen++
					recs, err := pbx.Carrier.Records(ctx)
					must(t, err)
					if len(recs) != seen {
						t.Fatalf("%s: the carrier saw %d calls, want %d", dialled, len(recs), seen)
					}
					if r := recs[len(recs)-1]; !r.Emergency() || r.Number != want || r.Trunk != carriersim.Address {
						t.Errorf("%s reached the carrier as %q through %q (emergency %v), want %s", dialled, r.Number, r.Trunk, r.Emergency(), want)
					}
					if mode == "engine" {
						rec, err := pbx.WaitEnded(ctx, fmt.Sprintf("c%d", placed))
						must(t, err)
						// A help line of the plan (Austria's 147, the Swiss 143
						// and 145) keeps the emergency route but no number
						// (decision P86); the other emergency numbers show.
						plan, err := numbering.Get(tc.country)
						must(t, err)
						_, help := plan.HelpLine(want)
						wantTo := want
						if help {
							wantTo = ""
						}
						if !rec.Emergency || rec.Direction != engine.DirectionEmergency || rec.To.Number != wantTo || rec.HelpLine != help {
							t.Errorf("%s: record emergency %v, direction %s, to %q, help line %v", dialled, rec.Emergency, rec.Direction, rec.To.Number, rec.HelpLine)
						}
					}
				}
				for _, dialled := range tc.lookalikes {
					placed++
					out, err := a1.Dial(ctx, dialled)
					must(t, err)
					if _, err := out.WaitFailed(ctx); err != nil {
						t.Errorf("%s: %v", dialled, err)
					}
					if mode == "engine" {
						rec, err := pbx.WaitEnded(ctx, fmt.Sprintf("c%d", placed))
						must(t, err)
						if rec.Emergency || rec.Direction == engine.DirectionEmergency {
							t.Errorf("%s was taken for an emergency call: %+v", dialled, rec)
						}
					}
				}
				recs, err := pbx.Carrier.Records(ctx)
				must(t, err)
				if len(recs) != seen {
					t.Errorf("the carrier saw %d calls, want %d: %+v", len(recs), seen, recs)
				}
				pbx.AssertIdle(ctx)
			})
		}
	}
}
