package metrics

import (
	"net/http/httptest"
	"testing"
)

func TestAccessLetsInWhoTheSettingsName(t *testing.T) {
	withToken := httptest.NewRequest("GET", "/metrics", nil)
	withToken.Header.Set("Authorization", "bearer s3cret")
	wrongToken := httptest.NewRequest("GET", "/metrics", nil)
	wrongToken.Header.Set("Authorization", "Bearer other")
	plain := httptest.NewRequest("GET", "/metrics", nil)

	for _, c := range []struct {
		name   string
		access Access
		ip     string
		want   bool
	}{
		{name: "nothing set", access: Access{}, ip: "203.0.113.5", want: false},
		{name: "public", access: Access{Public: true}, ip: "203.0.113.5", want: true},
		{name: "address in a range", access: Access{Allowlist: []string{"203.0.113.0/24"}}, ip: "203.0.113.5", want: true},
		{name: "address listed", access: Access{Allowlist: []string{" 203.0.113.5 "}}, ip: "203.0.113.5", want: true},
		{name: "address not listed", access: Access{Allowlist: []string{"198.51.100.0/24"}}, ip: "203.0.113.5", want: false},
	} {
		if got := c.access.Allows(plain, c.ip); got != c.want {
			t.Errorf("%s: Allows = %v, want %v", c.name, got, c.want)
		}
	}
	tokened := Access{Token: "s3cret"}
	if !tokened.Allows(withToken, "203.0.113.5") {
		t.Error("the right token was refused")
	}
	if tokened.Allows(wrongToken, "203.0.113.5") || tokened.Allows(plain, "203.0.113.5") {
		t.Error("a wrong or missing token was let in")
	}
	if (Access{}).Allows(withToken, "203.0.113.5") {
		t.Error("a token was let in while none is set")
	}
}
