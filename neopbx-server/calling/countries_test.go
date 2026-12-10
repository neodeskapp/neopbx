package calling

import (
	"context"
	"slices"
	"strings"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/astconf"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store/storetest"
	"github.com/neodeskapp/neopbx/neopbx-server/numbering"
	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
)

// Every country a server can choose has the same emergency numbers in its
// number plan and in Asterisk's configuration, and a tone zone: the plan
// decides what is an emergency call, Asterisk routes it.
func TestEveryCountryHasItsEmergencyNumbersAndTones(t *testing.T) {
	countries := numbering.Countries()
	for _, want := range []string{"AT", "CH", "DE"} {
		if !slices.Contains(countries, want) {
			t.Errorf("no number plan for %s", want)
		}
	}
	for _, c := range countries {
		plan, err := numbering.Get(c)
		if err != nil {
			t.Fatal(err)
		}
		got := astconf.EmergencyNumbersFor(c)
		if !slices.Equal(slices.Sorted(slices.Values(got)), slices.Sorted(slices.Values(plan.EmergencyPlan.Numbers))) {
			t.Errorf("%s: Asterisk knows %v, the number plan %v", c, got, plan.EmergencyPlan.Numbers)
		}
		if astconf.ToneZoneForCountry(c) == "" {
			t.Errorf("%s has no tone zone", c)
		}
	}
	if !slices.Equal(astconf.EmergencyCountries(), countries) {
		t.Errorf("Asterisk knows the emergency numbers of %v, the number plans are %v", astconf.EmergencyCountries(), countries)
	}
}

// A server in Austria or Switzerland routes that country's emergency
// numbers, with the outside-line 0 in front too, and not Germany's 110.
func TestAServerAbroadRoutesItsCountrysEmergencyNumbers(t *testing.T) {
	for _, tc := range []struct {
		country, area, callerID string
		numbers                 []string
	}{
		{"AT", "1", "+4315880000", []string{"112", "122", "128", "133", "140", "141", "142", "144", "147"}},
		{"CH", "", "+41446681800", []string{"112", "117", "118", "142", "143", "144", "145", "147", "1414", "1415"}},
	} {
		t.Run(tc.country, func(t *testing.T) {
			storetest.Each(t, func(t *testing.T, db *store.DB) {
				f := newFixture(t, db)
				_, _, trunk := seedCalling(f)
				f.tx(func(tx *store.Tx) error {
					return f.s.SetServerEmergency(f.ctx, tx, tc.country, tc.area, idText(trunk), tc.callerID)
				})
				e, err := GetEmergency(f.ctx, db)
				if err != nil || e.Country != tc.country || !slices.Equal(e.Numbers, tc.numbers) {
					t.Fatalf("emergency %+v %v", e, err)
				}
				cfg := astconf.Defaults()
				cfg.System.ARIPassword = "test-only-ari-password"
				cfg.Modules = pbx.Modules()
				m := pbx.Model{Asterisk: cfg}
				if err := f.s.Part().Fill(context.Background(), &m); err != nil {
					t.Fatal(err)
				}
				files, err := astconf.Render(m.Asterisk)
				if err != nil {
					t.Fatal(err)
				}
				ext := string(files[astconf.FileExtensions])
				for _, n := range tc.numbers {
					for _, dialled := range []string{n, "0" + n} {
						if !strings.Contains(ext, "exten => "+dialled+",1,Goto("+astconf.FailsafeEmergencyContext+",") {
							t.Errorf("%s does not reach the emergency context", dialled)
						}
					}
				}
				if strings.Contains(ext, "exten => 110,1,Goto("+astconf.FailsafeEmergencyContext) {
					t.Error("Germany's 110 is an emergency number here")
				}
			})
		})
	}
}

// A server whose internal numbers include an emergency number of another
// country keeps its country: the engine would send a call for that
// colleague to the emergency services.
func TestACountryWhoseEmergencyNumbersAreTakenIsRefused(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		f := newFixture(t, db)
		f.extension("145", f.sales)
		wantProblem(t, f.try(func(tx *store.Tx) error {
			return f.s.SetServerEmergency(f.ctx, tx, "CH", "", "", "")
		}), ErrCountryNumbersTaken)
		// Austria has no 145, and saving Austria again changes nothing.
		for range 2 {
			f.tx(func(tx *store.Tx) error { return f.s.SetServerEmergency(f.ctx, tx, "AT", "1", "", "") })
		}
		f.extension("146", f.sales)
		f.tx(func(tx *store.Tx) error { return f.s.SetServerEmergency(f.ctx, tx, "DE", "30", "", "") })
		f.extension("144", f.sales)
		for _, c := range []string{"AT", "CH"} {
			wantProblem(t, f.try(func(tx *store.Tx) error {
				return f.s.SetServerEmergency(f.ctx, tx, c, "", "", "")
			}), ErrCountryNumbersTaken)
		}
		if e, err := GetEmergency(f.ctx, db); err != nil || e.Country != "DE" {
			t.Fatalf("emergency %+v %v", e, err)
		}
	})
}
