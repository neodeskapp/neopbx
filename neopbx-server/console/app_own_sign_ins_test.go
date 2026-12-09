package console

import (
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// The person's own phone app lists and ends their browser sessions and
// signs them out everywhere; it reaches no one else's sessions, and API
// tokens still may not (#763).
func TestThePhoneAppManagesTheOwnBrowserSessions(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		owner.https = true
		dept := defaultDepartment(t, owner)
		s.addUser(owner, "mia", dept, "user")
		second := s.login("olivia", ownerPassword, "192.0.2.21")
		mia := s.login("mia", "mia-password", "192.0.2.22")
		miaApp := newPhoneApp(s)
		miaPair := passwordTokens(t, miaApp.password("mia", "mia-password"))

		app := newPhoneApp(s)
		p := passwordTokens(t, app.password("olivia", ownerPassword))
		other := newPhoneApp(s)
		otherPair := passwordTokens(t, other.password("olivia", ownerPassword))

		list := app.request("GET", "/api/me/sessions", p.AccessToken, "", nil).want(t, 200, "app lists browser sessions").items()
		if len(list) != 2 {
			t.Fatalf("the app sees %d browser sessions, want Olivia's 2: %v", len(list), list)
		}
		var secondID string
		for _, raw := range list {
			v := raw.(map[string]any)
			if v["current"] == true {
				t.Fatalf("a browser session is the app's current one: %v", v)
			}
			if v["ip"] == "192.0.2.21" {
				secondID = v["id"].(string)
			}
		}
		if secondID == "" {
			t.Fatalf("Olivia's second browser missing: %v", list)
		}

		// Mia's browser session is not Olivia's to end, from her app or any other.
		miaSession := mia.do("GET", "/api/me/sessions", nil).want(t, 200, "mia's sessions").items()[0].(map[string]any)["id"].(string)
		if a := app.request("DELETE", "/api/me/sessions/"+miaSession, p.AccessToken, "", nil); a.status != 404 {
			t.Fatalf("Olivia's app ended Mia's browser session: %d %s", a.status, a.raw)
		}
		mia.do("GET", "/api/me", nil).want(t, 200, "mia still signed in")

		app.request("DELETE", "/api/me/sessions/"+secondID, p.AccessToken, "", nil).want(t, 200, "app ends a browser session")
		if a := second.do("GET", "/api/me", nil); a.status != 401 {
			t.Fatalf("the ended browser session still works: %d", a.status)
		}
		owner.do("GET", "/api/me", nil).want(t, 200, "the other browser stays")

		// API tokens stay outside the person's own sign-ins.
		tok := owner.do("POST", "/api/tokens", map[string]any{"name": "script", "full": true}).want(t, 201, "token").data()["token"].(string)
		script := s.client("192.0.2.23")
		script.bearer = tok
		for _, r := range []struct{ method, path string }{
			{"GET", "/api/me/sessions"},
			{"DELETE", "/api/me/sessions/" + secondID},
			{"POST", "/api/auth/logout-everywhere"},
		} {
			if a := script.do(r.method, r.path, nil); a.status != 403 || a.code() != "token_not_allowed" {
				t.Fatalf("%s %s with an API token: %d %s", r.method, r.path, a.status, a.raw)
			}
		}

		// Signing out everywhere from the app ends Olivia's browsers, her
		// other app and the app itself; Mia keeps hers.
		ended := app.request("POST", "/api/auth/logout-everywhere", p.AccessToken, "", nil).want(t, 200, "app signs out everywhere").data()
		if ended["ended"] != float64(1) {
			t.Fatalf("ended %v, want Olivia's one browser left", ended)
		}
		if a := owner.do("GET", "/api/me", nil); a.status != 401 {
			t.Fatalf("Olivia's browser after signing out everywhere: %d", a.status)
		}
		if a := app.request("GET", "/api/me", p.AccessToken, "", nil); a.status != 401 {
			t.Fatalf("the app itself after signing out everywhere: %d", a.status)
		}
		if a := other.request("GET", "/api/me", otherPair.AccessToken, "", nil); a.status != 401 {
			t.Fatalf("Olivia's other app after signing out everywhere: %d", a.status)
		}
		mia.do("GET", "/api/me", nil).want(t, 200, "mia's browser")
		miaApp.request("GET", "/api/me", miaPair.AccessToken, "", nil).want(t, 200, "mia's app")
	})
}

// The own sign-in routes refuse an admin who signs in as the person, and an
// app access token sent without the install key that holds it (#763).
func TestOwnSignInRoutesRefuseSignInAsAndAStolenAppToken(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		owner.https = true
		dept := defaultDepartment(t, owner)
		miaID := s.addUser(owner, "mia", dept, "user")
		mia := s.login("mia", "mia-password", "192.0.2.22")
		app := newPhoneApp(s)
		p := passwordTokens(t, app.password("mia", "mia-password"))
		miaSession := mia.do("GET", "/api/me/sessions", nil).want(t, 200, "mia's sessions").items()[0].(map[string]any)["id"].(string)
		routes := []struct{ method, path string }{
			{"GET", "/api/me/sessions"},
			{"DELETE", "/api/me/sessions/" + miaSession},
			{"POST", "/api/auth/logout-everywhere"},
		}

		owner.stepUp(ownerPassword)
		owner.do("POST", "/api/impersonation/start", map[string]any{"user_id": miaID, "reason": "Ticket 42"}).want(t, 200, "sign in as mia")
		owner.headers["X-NeoPBX-Viewing-As"] = "1"
		for _, r := range routes {
			if a := owner.do(r.method, r.path, nil); a.status != 403 || a.code() != "not_while_impersonating" {
				t.Fatalf("%s %s while signed in as mia: %d %s", r.method, r.path, a.status, a.raw)
			}
		}

		thief := newPhoneApp(s)
		for _, r := range routes {
			if a := thief.request(r.method, r.path, p.AccessToken, "", nil); a.status != 401 || a.code() != "token_invalid" {
				t.Fatalf("%s %s with mia's app token and another key: %d %s", r.method, r.path, a.status, a.raw)
			}
		}
		mia.do("GET", "/api/me", nil).want(t, 200, "mia's browser stays signed in")
		app.request("GET", "/api/me/sessions", p.AccessToken, "", nil).want(t, 200, "mia's own app still lists")
	})
}
