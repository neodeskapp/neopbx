package oidc

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"net/http/httptest"
	"testing"
)

// A discovery document whose endpoints are not web addresses is refused:
// the console sends the browser to the sign-out endpoint, and a
// javascript: address there would run in the console's page.
func TestDiscoveryRefusesEndpointsThatAreNoWebAddresses(t *testing.T) {
	var doc map[string]string
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		_ = json.NewEncoder(w).Encode(doc)
	}))
	defer srv.Close()
	good := func() map[string]string {
		return map[string]string{
			"issuer": srv.URL, "authorization_endpoint": srv.URL + "/authorize", "token_endpoint": srv.URL + "/token",
			"jwks_uri": srv.URL + "/jwks", "userinfo_endpoint": srv.URL + "/userinfo", "end_session_endpoint": srv.URL + "/logout",
		}
	}
	doc = good()
	if _, err := Discover(context.Background(), srv.Client(), srv.URL); err != nil {
		t.Fatalf("a good document: %v", err)
	}
	for _, field := range []string{"end_session_endpoint", "authorization_endpoint", "userinfo_endpoint"} {
		for _, bad := range []string{"javascript:alert(document.domain)//", "data:text/html,x", "/relative/logout"} {
			doc = good()
			doc[field] = bad
			if _, err := Discover(context.Background(), srv.Client(), srv.URL); !errors.Is(err, ErrProvider) {
				t.Errorf("%s = %q: %v", field, bad, err)
			}
		}
	}
}
