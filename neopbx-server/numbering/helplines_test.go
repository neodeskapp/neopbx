package numbering

import (
	"fmt"
	"testing"
)

var sprintf = fmt.Sprintf

// Every form of a help line is one, in each country, and look-alikes are
// not (decision P86).
func TestHelpLinesInEveryForm(t *testing.T) {
	for country, cases := range map[string]map[string]string{
		"DE": {
			"116123": "+49116123", "116 123": "+49116123", "+49 116 123": "+49116123", "0049116123": "+49116123",
			"+49 (0) 116 123": "+49116123", "0116123": "+49116123", "00049116123": "+49116123", "#31#116123": "+49116123",
			"116111": "+49116111", "116006": "+49116006", "116016": "+49116016", "116000": "+49116000", "116117": "+49116117",
			"0800 111 0 111": "+498001110111", "+49 800 1110222": "+498001110222", "0049-800-1110550": "+498001110550",
			"+49 (0)800 22 55 530": "+498002255530", "008001110111": "+498001110111",
		},
		"AT": {
			"142": "+43142", "147": "+43147", "0043 142": "+43142", "+43 147": "+43147", "0142": "+43142",
			"116123": "+43116123", "+43116006": "+43116006", "116016": "+43116016",
		},
		"CH": {
			"143": "+41143", "+41 143": "+41143", "0041143": "+41143", "147": "+41147", "142": "+41142", "145": "+41145",
			"116111": "+41116111", "+41 116 123": "+41116123",
		},
	} {
		p := plan(t, country)
		for in, want := range cases {
			if got, ok := p.HelpLine(in); !ok || got != want {
				t.Errorf("%s: HelpLine(%q) = %q, %v; want %s", country, in, got, ok, want)
			}
		}
	}
	for country, not := range map[string][]string{
		// Emergency numbers stay visible; look-alikes and E.164 without
		// its plus are other numbers.
		"DE": {"112", "110", "0112", "+49112", "116116", "1161230", "11612", "49116123", "+4930116123", "08001110112", "0800111011", "+43116123", "143", "147"},
		"AT": {"112", "133", "144", "122", "1420", "43142", "+49116123", "143"},
		"CH": {"112", "117", "118", "144", "1414", "1415", "1430", "41143", "+43143"},
	} {
		p := plan(t, country)
		for _, in := range not {
			if got, ok := p.HelpLine(in); ok {
				t.Errorf("%s: HelpLine(%q) = %q, want no help line", country, in, got)
			}
		}
	}
}

// A help line that is a short code goes out as it is: 116 123 is no local
// number after the area code, and its national form has no national
// prefix. Before, 116 123 dialled in Berlin went to +49 30 116123.
func TestHelpLineShortCodesAreNoLocalNumbers(t *testing.T) {
	de := plan(t, "DE")
	e, err := de.Dialled("116 123", "30")
	if err != nil || e != "+49116123" {
		t.Fatalf("Dialled(116 123) = %q, %v", e, err)
	}
	if got := de.Format(e, FormatNational); got != "116123" {
		t.Errorf("national form %q, want 116123", got)
	}
	if got := de.Format(e, FormatE164); got != "+49116123" {
		t.Errorf("E.164 form %q", got)
	}
	if e, err := de.Dialled("0800 111 0 111", "30"); err != nil || e != "+498001110111" || de.Format(e, FormatNational) != "08001110111" {
		t.Errorf("Dialled(0800 111 0 111) = %q, %v", e, err)
	}
	// Other numbers are read as before.
	if e, err := de.Dialled("23125000", "30"); err != nil || e != "+493023125000" {
		t.Errorf("a local number: %q %v", e, err)
	}
	ch := plan(t, "CH")
	if e, err := ch.Dialled("116111", ""); err != nil || e != "+41116111" || ch.Format(e, FormatNational) != "116111" {
		t.Errorf("CH 116111: %q %v", e, err)
	}
}

// A plan's help lines must be digits, named once, with a note.
func TestHelpLineEntriesAreChecked(t *testing.T) {
	base := `{"format": 1, "country": "DE", "name": "Germany", "country_code": "49", "international_prefix": "00",
		"national_prefix": "0", "national_number_min_digits": 4, "national_number_max_digits": 13,
		"emergency": {"numbers": ["112"]}, "sources": [{"url": "https://example.org/", "read_date": "2026-12-10"}], "help_lines": %s}`
	for _, bad := range []string{`[{"number": "11612a", "note": "x"}]`, `[{"number": "116123", "note": ""}]`,
		`[{"number": "116123", "note": "x"}, {"number": "116123", "note": "y"}]`} {
		if _, err := Parse([]byte(sprintf(base, bad))); err == nil {
			t.Errorf("%s was accepted", bad)
		}
	}
	if _, err := Parse([]byte(sprintf(base, `[{"number": "116123", "note": "x"}]`))); err != nil {
		t.Errorf("a good entry: %v", err)
	}
}
