package fakeoidc

import (
	"encoding/json"
	"net/http"
	"testing"
	"time"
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

// LikeAuthentik follows authentik's authorize view: prompt=login (and
// max_age=0) makes a person sign in again once per session, max_age above
// 0 whenever the session's sign-in is older. NeverAgain never asks again,
// AlwaysAgain always does.
func TestBehavioursAnswerAFreshSignInLikeTheirProvider(t *testing.T) {
	mira := Person{Subject: "sub-mira", Username: "mira.novak"}
	now := time.Date(2026, 12, 10, 22, 0, 0, 0, time.UTC)
	// authorize asks with the query and answers whether mira had to sign
	// in again
	authorize := func(p *Provider, query string) bool {
		t.Helper()
		before := p.SignIns()
		p.Next(mira)
		c := &http.Client{CheckRedirect: func(*http.Request, []*http.Request) error { return http.ErrUseLastResponse }}
		res, err := c.Get(p.URL + "/authorize?client_id=client&response_type=code&redirect_uri=http://pbx.example/cb&" + query)
		if err != nil {
			t.Fatal(err)
		}
		_ = res.Body.Close()
		if res.StatusCode != http.StatusFound {
			t.Fatalf("authorize: %d", res.StatusCode)
		}
		return p.SignIns() > before
	}
	type step struct {
		after time.Duration
		query string
		again bool
	}
	for _, tc := range []struct {
		b     Behaviour
		steps []step
	}{
		{LikeAuthentik, []step{
			{0, "", true}, // the first sign-in
			{time.Minute, "prompt=login&max_age=0", true},
			{10 * time.Minute, "prompt=login&max_age=0", false}, // the session remembered the sign-in before
			{0, "max_age=0", false},
			{0, "prompt=login&max_age=300", true}, // older than max_age
			{time.Minute, "prompt=login&max_age=300", false},
			{5 * time.Minute, "prompt=login&max_age=300", true},
			{0, "", false},
		}},
		{LikeAuthentik, []step{{0, "", true}, {0, "max_age=0", true}, {0, "max_age=0", false}}},
		{NeverAgain, []step{{0, "", true}, {10 * time.Minute, "prompt=login&max_age=300", false}}},
		{AlwaysAgain, []step{{0, "", true}, {0, "", true}, {0, "prompt=login&max_age=0", true}}},
	} {
		p := Start("client", "")
		p.SetBehaviour(tc.b)
		at := now
		p.SetClock(func() time.Time { return at })
		for i, s := range tc.steps {
			at = at.Add(s.after)
			if got := authorize(p, s.query); got != s.again {
				t.Errorf("%q step %d (%q): signed in again %v, want %v", tc.b, i, s.query, got, s.again)
			}
		}
		p.Close()
	}
}
