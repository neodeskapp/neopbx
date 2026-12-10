package numbering

import (
	"maps"
	"slices"
	"testing"
)

func plan(t *testing.T, country string) *Plan {
	t.Helper()
	p, err := Get(country)
	if err != nil {
		t.Fatalf("Get(%s): %v", country, err)
	}
	return p
}

// Austria's plan follows the KEM-V 2009: 0 and 00 as prefixes, mobile
// numbers in 650 to 699 without 654, 656, 658 and 662 (Salzburg), and the
// nine emergency numbers of § 18.
func TestAustrianNumbers(t *testing.T) {
	p := plan(t, "AT")
	for _, tc := range []struct{ in, area, want string }{
		{"01 5880000", "", "+4315880000"},
		{"0662 8042", "", "+436628042"},
		{"0664 1234567", "", "+436641234567"},
		{"+43 1 5880000", "", "+4315880000"},
		{"0049 30 23125000", "", "+493023125000"},
		{"5880000", "1", "+4315880000"},
	} {
		if got, err := p.Dialled(tc.in, tc.area); err != nil || got != tc.want {
			t.Errorf("Dialled(%q, %q) = %q, %v; want %q", tc.in, tc.area, got, err, tc.want)
		}
	}
	for number, mobile := range map[string]bool{"+436641234567": true, "+436501234567": true, "+436991234567": true,
		"+436628042": false, "+4365412345": false, "+4315880000": false, "+491713920042": false} {
		if p.Mobile(number) != mobile {
			t.Errorf("Mobile(%s) = %v", number, !mobile)
		}
	}
	if got := p.Format("+4315880000", FormatNational); got != "015880000" {
		t.Errorf("national form %q", got)
	}
	want := []string{"112", "122", "128", "133", "140", "141", "142", "144", "147"}
	for _, n := range want {
		if got, ok := p.Emergency(n); !ok || got != n {
			t.Errorf("Emergency(%s) = %q, %v", n, got, ok)
		}
		if got, ok := p.Emergency("0" + n); !ok || got != n {
			t.Errorf("Emergency(0%s) = %q, %v", n, got, ok)
		}
	}
	for _, n := range []string{"110", "118", "143", "1330", "1331"} {
		if got, ok := p.Emergency(n); ok {
			t.Errorf("Emergency(%s) = %q, want none", n, got)
		}
	}
	if !slices.Equal(slices.Compact(slices.Sorted(maps.Values(p.EmergencyAliases()))), want) {
		t.Errorf("aliases %v", p.EmergencyAliases())
	}
	if p.Class("+43800123456") != ClassFreephone || p.Class("+43820123456") != ClassSharedCost || p.Class("+43720123456") != ClassNational {
		t.Error("service ranges are not classed")
	}
	for _, r := range []string{"+43900", "+43901", "+43930", "+43931", "+43939"} {
		if !slices.ContainsFunc(p.RefusedByDefault, func(x Range) bool { return x.Prefix == r }) {
			t.Errorf("%s is not refused by default", r)
		}
	}
}

// Switzerland's plan follows BAKOM's numbering plan (edition 8): national
// numbers of 9 digits, mobile ranges 068 to 079 without 070 and 071, and
// the numbers every line must reach directly: the emergency services and
// the help lines of AEFV Art. 28 and 28a (112, 117, 118, 144; 142, 143,
// 145, 147) and the air rescue of Art. 29 (1414, 1415).
func TestSwissNumbers(t *testing.T) {
	p := plan(t, "CH")
	for _, tc := range []struct{ in, area, want string }{
		{"044 668 18 00", "", "+41446681800"},
		{"079 123 45 67", "", "+41791234567"},
		{"+41 58 123 45 67", "", "+41581234567"},
		{"0043 1 5880000", "", "+4315880000"},
	} {
		if got, err := p.Dialled(tc.in, tc.area); err != nil || got != tc.want {
			t.Errorf("Dialled(%q, %q) = %q, %v; want %q", tc.in, tc.area, got, err, tc.want)
		}
	}
	for _, in := range []string{"044 668", "0446681800123456"} {
		if got, err := p.Dialled(in, ""); err == nil {
			t.Errorf("Dialled(%q) = %q, want an error", in, got)
		}
	}
	for number, mobile := range map[string]bool{"+41791234567": true, "+41751234567": true, "+41681234567": true,
		"+41446681800": false, "+41711234567": false, "+41581234567": false} {
		if p.Mobile(number) != mobile {
			t.Errorf("Mobile(%s) = %v", number, !mobile)
		}
	}
	want := []string{"112", "117", "118", "142", "143", "144", "145", "147", "1414", "1415"}
	for _, n := range want {
		if got, ok := p.Emergency(n); !ok || got != n {
			t.Errorf("Emergency(%s) = %q, %v", n, got, ok)
		}
		if got, ok := p.Emergency("0" + n); !ok || got != n {
			t.Errorf("Emergency(0%s) = %q, %v", n, got, ok)
		}
	}
	for _, n := range []string{"110", "133", "140", "1410", "14140", "1441"} {
		if got, ok := p.Emergency(n); ok {
			t.Errorf("Emergency(%s) = %q, want none", n, got)
		}
	}
	if p.Class("+41800123456") != ClassFreephone || p.Class("+41848123456") != ClassSharedCost {
		t.Error("service ranges are not classed")
	}
	for _, r := range []string{"+41900", "+41901", "+41906"} {
		if !slices.ContainsFunc(p.RefusedByDefault, func(x Range) bool { return x.Prefix == r }) {
			t.Errorf("%s is not refused by default", r)
		}
	}
}
