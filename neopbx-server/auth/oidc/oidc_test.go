package oidc

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"net/http/httptest"
	"net/url"
	"strconv"
	"testing"
	"time"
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

// max_age goes out in whole seconds, rounded up: no wish for a fresh
// sign-in ever reaches the provider as max_age=0, which authentik reads as
// "no limit".
func TestAuthURLSendsMaxAgeInWholeSecondsRoundedUp(t *testing.T) {
	c, err := New(context.Background(), Config{Issuer: "https://idp.example", ClientID: "neopbx",
		AuthorizationURL: "https://idp.example/authorize", TokenURL: "https://idp.example/token", JWKSURL: "https://idp.example/jwks"}, nil, nil)
	if err != nil {
		t.Fatal(err)
	}
	for _, tc := range []struct {
		age  time.Duration
		want string
	}{{0, ""}, {time.Nanosecond, "1"}, {1500 * time.Millisecond, "2"}, {5 * time.Minute, "300"}} {
		u, _ := url.Parse(c.AuthURL(AuthRequest{RedirectURL: "https://pbx.example/cb", State: "s", Nonce: "n", MaxAge: tc.age, Prompt: "login"}))
		got, set := u.Query()["max_age"]
		if (tc.want == "") == set || (set && got[0] != tc.want) {
			t.Errorf("MaxAge %v: max_age %v", tc.age, got)
		}
	}
}

// With a MaxAge the token must name an auth_time inside it (and the
// leeway); without one, or with an older one, the check fails with
// ErrNotSignedInAgain, which is an ErrToken.
func TestAStepUpTokenNeedsAFreshAuthTime(t *testing.T) {
	now := time.Date(2026, 12, 10, 22, 0, 0, 0, time.UTC)
	c := &Client{cfg: Config{ClientID: "neopbx"}, meta: Metadata{Issuer: "https://idp.example"}, now: func() time.Time { return now }}
	num := func(t time.Time) json.Number { return json.Number(strconv.FormatInt(t.Unix(), 10)) }
	claims := func(authTime any) map[string]any {
		m := map[string]any{"iss": "https://idp.example", "aud": "neopbx", "sub": "p1", "nonce": "n",
			"iat": num(now), "exp": num(now.Add(time.Minute))}
		if authTime != nil {
			m["auth_time"] = authTime
		}
		return m
	}
	maxAge := 5 * time.Minute
	if err := c.checkClaims(claims(num(now.Add(-4*time.Minute))), "n", maxAge); err != nil {
		t.Errorf("four minutes old: %v", err)
	}
	for name, at := range map[string]any{"none": nil, "ten minutes old": num(now.Add(-10 * time.Minute)), "a text": "recent"} {
		err := c.checkClaims(claims(at), "n", maxAge)
		if !errors.Is(err, ErrNotSignedInAgain) || !errors.Is(err, ErrToken) {
			t.Errorf("%s: %v", name, err)
		}
	}
	if err := c.checkClaims(claims(nil), "n", 0); err != nil {
		t.Errorf("a sign-in without MaxAge needs no auth_time: %v", err)
	}
}
