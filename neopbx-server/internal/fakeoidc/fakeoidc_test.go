package fakeoidc

import (
	"encoding/json"
	"net/http"
	"testing"
)

// Behind a proxy browsers reach the provider at another address: the
// discovery sends them there, and the server's own requests stay on URL.
func TestDiscoveryNamesTheBrowserAddressForTheBrowsersSteps(t *testing.T) {
	p := Start("client", "secret")
	defer p.Close()
	read := func() map[string]string {
		res, err := http.Get(p.URL + "/.well-known/openid-configuration")
		if err != nil {
			t.Fatal(err)
		}
		defer res.Body.Close()
		var d map[string]any
		if err := json.NewDecoder(res.Body).Decode(&d); err != nil {
			t.Fatal(err)
		}
		out := map[string]string{}
		for k, v := range d {
			if s, ok := v.(string); ok {
				out[k] = s
			}
		}
		return out
	}
	if d := read(); d["authorization_endpoint"] != p.URL+"/authorize" {
		t.Errorf("without a browser address: %v", d)
	}
	p.SetBrowserURL("https://idp.example.test:8446/")
	d := read()
	if d["authorization_endpoint"] != "https://idp.example.test:8446/authorize" || d["end_session_endpoint"] != "https://idp.example.test:8446/logout" {
		t.Errorf("the browser's steps: %v", d)
	}
	if d["issuer"] != p.URL || d["token_endpoint"] != p.URL+"/token" || d["jwks_uri"] != p.URL+"/jwks" {
		t.Errorf("the server's steps: %v", d)
	}
}
