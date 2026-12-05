package realnet

import (
	"errors"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/numbering"
)

func germany(t *testing.T) *numbering.Plan {
	t.Helper()
	plan, err := numbering.Get("DE")
	if err != nil {
		t.Fatal(err)
	}
	return plan
}

// The guard lets through exactly the listed numbers as listed, and
// nothing else: not another way of writing them, not with something before
// or after them, and never an emergency or a feature code.
func TestTheGuardRefusesEverythingThatIsNotExactlyListed(t *testing.T) {
	g, err := NewGuard(germany(t), []string{"+493023125010", "+493023125011"}, []string{"+4917123125099"})
	if err != nil {
		t.Fatal(err)
	}
	for _, ok := range []string{"+493023125010", "+493023125011", "+4917123125099"} {
		if err := g.Check(ok); err != nil {
			t.Errorf("%s: %v", ok, err)
		}
	}
	for _, hostile := range []string{
		"", "+", "+49",
		// The same number written another way
		"03023125010", "003023125010", "00493023125010", "493023125010", "+49 30 23125010", "+49-30-23125010",
		"+49(30)23125010", " +493023125010", "+493023125010 ", "+493023125010\n", "\t+493023125010",
		// Prefixes and longer or shorter numbers
		"0+493023125010", "9+493023125010", "+4930231250100", "+49302312501", "+4930231250", "++493023125010",
		"+0493023125010", "1+493023125010",
		// URIs, parameters and dial strings
		"sip:+493023125010@carrier.example", "tel:+493023125010", "+493023125010;user=phone", "+493023125010@carrier.example",
		"+493023125010&+491", "+493023125010,112", "+493023125010#",
		// Look-alike digits
		"+49302312501０", "+4930231250​10", "＋493023125010",
		// Emergency and service numbers in every form
		"110", "112", "0110", "0112", "+49110", "+49112", "0049112", "+4930112", "115", "116116",
		// Extensions and feature codes
		"201", "1001", "*21*+493023125010#", "#31#+493023125010", "*31#+493023125010", "*97", "**201", "#21#",
		// Premium, mass traffic, directory, foreign
		"+4990012345678", "+491371234567", "+4911833", "+4412345678901", "+12025550123",
	} {
		if err := g.Check(hostile); !errors.Is(err, ErrNotListed) {
			t.Errorf("%q passed the guard: %v", hostile, err)
		}
	}
	if !g.Own("+493023125010") || g.Own("+4917123125099") {
		t.Error("Own mixes up own and allowed numbers")
	}
	var none *Guard
	if err := none.Check("+493023125010"); err == nil {
		t.Error("a missing guard lets numbers through")
	}
}

// A list cannot hold what may never be dialled.
func TestTheListRefusesNumbersThatMayNeverBeDialled(t *testing.T) {
	plan := germany(t)
	for _, bad := range []string{
		"110", "112", "+49110", "+49112", "+490112",
		"03023125010", "0049 30 23125010", "493023125010",
		"+4990012345678", "+491371234567", "+4911833", "+491201234567",
		"+4412345678901", "+12025550123",
		"+49301", "+4930231250101234567",
	} {
		if _, err := NewGuard(plan, []string{bad}, nil); err == nil {
			t.Errorf("own number %q was taken", bad)
		}
		if _, err := NewGuard(plan, []string{"+493023125010"}, []string{bad}); err == nil {
			t.Errorf("allowed number %q was taken", bad)
		}
	}
}
