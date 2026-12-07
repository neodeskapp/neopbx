package widget

import (
	"testing"
)

func TestBlockAddress(t *testing.T) {
	cases := []struct {
		in   string
		want string
		ok   bool
	}{
		{"198.51.100.80", "198.51.100.80", true},
		{"198.51.100.80:40000", "198.51.100.80", true},
		{"::ffff:198.51.100.80", "198.51.100.80", true},
		{"2001:db8:1:2::5", "2001:db8:1:2::/64", true},
		{"[2001:db8:1:2::99]:54321", "2001:db8:1:2::/64", true},
		{"2001:db8:1:2::/64", "2001:db8:1:2::/64", true},
		{"2001:db8:1:2::/48", "", false},
		{"", "", false},
		{"not-an-ip", "", false},
	}
	for _, tc := range cases {
		got, ok := BlockAddress(tc.in)
		if ok != tc.ok || got != tc.want {
			t.Errorf("BlockAddress(%q) = (%q, %v), want (%q, %v)", tc.in, got, ok, tc.want, tc.ok)
		}
	}
}
