package people

import (
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/routeutil"
)

func TestSearchMatchesDirectNumbersOnlyWhenWrittenAsANumber(t *testing.T) {
	p := Person{User: routeutil.User{Username: "anna", FirstName: "Anna", LastName: "Berg"}, DirectNumbers: []string{"+493023125812"}}
	for _, c := range []struct {
		text string
		want bool
	}{
		{"812", true},
		{"+49 30 23125812", true},
		{"(030) 23125-812", false},
		{"030/23125 812", false},
		{"23125.812", true},
		{"hannah_mixzq8ab12", false},
		{"a812", false},
		{"8-1-2", true},
		{"anna", true},
		{"+", false},
	} {
		if got := matches(p, c.text); got != c.want {
			t.Errorf("matches(%q) = %v, want %v", c.text, got, c.want)
		}
	}
}
