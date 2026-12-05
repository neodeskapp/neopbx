package allowfrom

import "testing"

func TestTheListTakesAddressesAndNetworks(t *testing.T) {
	list, err := Parse("192.0.2.0/24, 2001:db8::1\n198.51.100.7")
	if err != nil || len(list) != 3 {
		t.Fatalf("%v %v", list, err)
	}
	if Format(list) != "192.0.2.0/24,2001:db8::1,198.51.100.7" {
		t.Errorf("format %q", Format(list))
	}
	for ip, want := range map[string]bool{
		"192.0.2.200": true, "::ffff:192.0.2.3": true, "2001:db8::1": true, "2001:db8::2": false,
		"198.51.100.7": true, "198.51.100.8": false, "not an address": false,
	} {
		if Allowed(list, ip) != want {
			t.Errorf("%s: %v", ip, !want)
		}
	}
	if !Allowed(nil, "203.0.113.1") {
		t.Error("an empty list refuses")
	}
	if _, err := Parse("192.0.2.0/33"); err == nil {
		t.Error("a bad network reads")
	}
}
