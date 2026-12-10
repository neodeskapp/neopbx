package engine

import (
	"context"
	"slices"
	"strings"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/numbering"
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
		"+49112": "112", "0049112": "112", "+490112": "112", "+49 (0) 110": "110", "+112": "112",
		"#31#+49112": "112", "*31#112": "112", "#31# 0049 110": "110",
	} {
		d, err := h.eng.Route(ctx, "alice", "a1", in, false)
		if err != nil || d.Kind != DecideEmergency || d.Number != want || len(d.Trunks) == 0 || d.Anonymous {
			t.Errorf("Route(%q) = %s %q anonymous %v %v, want the emergency path to %s", in, d.Kind, d.Number, d.Anonymous, err, want)
		}
	}
	for _, in := range []string{"+491120", "1120", "+43112", "49112", "11x2", "112,1", "#31#*31#112"} {
		if d, _ := h.eng.Route(ctx, "alice", "a1", in, false); d.Kind == DecideEmergency {
			t.Errorf("Route(%q) took the emergency path", in)
		}
	}
	h.assertClean()
}

// With an area code, 49112 is a local number, not 112 in E.164 without
// its plus: it goes out as the local number it is.
func TestALocalNumberLikeTheCountryCodeAndAnEmergencyNumberIsLocal(t *testing.T) {
	h := newRoutingHarness(t, func(r *Routing) { r.AreaCode = "30" })
	ctx := context.Background()
	for in, want := range map[string]string{"49112": "+493049112", "490110": "+4930490110"} {
		d, err := h.eng.Route(ctx, "bob", "b1", in, false)
		if err != nil || d.Kind != DecideOutbound || d.Number != want {
			t.Errorf("Route(%q) = %s %q %v, want the local number %s", in, d.Kind, d.Number, err, want)
		}
	}
	h.assertClean()
}

// A server in Austria or Switzerland takes every form of its country's
// emergency numbers for an emergency call and sends the bare number, and
// only those: a form with one more digit, the other country's numbers and
// another country's code before one of its numbers are ordinary calls.
// Austria and Switzerland have more emergency numbers than Germany, some of
// four digits (Switzerland's 1414 and 1415) and many that start alike
// (14x), so no form of one may stand for another or for a longer number.
func TestEveryFormOfAnAustrianOrSwissEmergencyNumberIsAnEmergencyCall(t *testing.T) {
	ctx := context.Background()
	for _, tc := range []struct {
		country string
		numbers []string
		others  []string
	}{
		{"AT", []string{"112", "122", "128", "133", "140", "141", "142", "144", "147"},
			[]string{"110", "117", "118", "143", "145", "1414", "1415", "+41144", "0041144", "+49112", "1450", "1330", "+431330"}},
		{"CH", []string{"112", "117", "118", "142", "143", "144", "145", "147", "1414", "1415"},
			[]string{"110", "122", "128", "133", "140", "141", "1410", "1416", "14140", "+43133", "0043144", "+49110", "1170", "+411180"}},
	} {
		t.Run(tc.country, func(t *testing.T) {
			plan, err := numbering.Get(tc.country)
			if err != nil {
				t.Fatal(err)
			}
			if got := slices.Sorted(slices.Values(plan.EmergencyPlan.Numbers)); !slices.Equal(got, slices.Sorted(slices.Values(tc.numbers))) {
				t.Fatalf("the plan's emergency numbers are %v, want %v", got, tc.numbers)
			}
			h := newRoutingHarness(t, func(r *Routing) {
				r.Plan = plan
				r.Blocked = []Block{{Pattern: "*", Direction: "outbound"}}
			})
			alice := h.alice
			alice.OutboundCalls = OutboundInternal
			h.dir.AddExtension(alice)
			forms := plan.EmergencyForms()
			cc := plan.CountryCode
			for _, n := range tc.numbers {
				for _, f := range []string{n, "0" + n, "+" + cc + n, "+" + cc + "0" + n, "00" + cc + n, "+" + n, "00" + n, "#31#" + n, "*31#+" + cc + n} {
					if forms[f] != n {
						t.Errorf("EmergencyForms()[%q] = %q, want %s", f, forms[f], n)
					}
				}
			}
			for f, n := range forms {
				if !slices.Contains(tc.numbers, n) {
					t.Errorf("%q stands for %q, which is no emergency number of %s", f, n, tc.country)
				}
				if m, ok := forms[n]; !ok || m != n {
					t.Errorf("%s is %q in the forms, want itself", n, m)
				}
				d, err := h.eng.Route(ctx, "alice", "a1", f, false)
				if err != nil || d.Kind != DecideEmergency || d.Number != n || len(d.Trunks) == 0 {
					t.Errorf("Route(%q) = %s %q %v, want the emergency path to %s", f, d.Kind, d.Number, err, n)
				}
				// One more digit is another number, unless it is a form of
				// a longer emergency number (Switzerland's 1414 after 141
				// would be one, but 141 is none there).
				for _, digit := range "0123456789" {
					longer := f + string(digit)
					if m, ok := forms[longer]; ok {
						if len(m) <= len(n) || !strings.HasPrefix(m, n) {
							t.Errorf("%q is a form of %s, %q of %s", f, n, longer, m)
						}
						continue
					}
					if _, ok := plan.Emergency(longer); ok {
						t.Errorf("Emergency(%q) is true: %s swallows a longer number", longer, n)
					}
				}
			}
			for _, in := range tc.others {
				if d, _ := h.eng.Route(ctx, "alice", "a1", in, false); d.Kind == DecideEmergency {
					t.Errorf("Route(%q) took the emergency path to %q", in, d.Number)
				}
			}
			h.assertClean()
		})
	}
}
