package console

import (
	"net/url"
	"strings"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/console/appsession"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// The app asks whose account an enrolment code signs in before it uses
// the code: the answer names the account that made it, uses nothing, and
// any code that would not sign in gets the same refusal (#764).
func TestTheAppSeesWhoseAccountAnEnrolmentCodeIsBeforeUsingIt(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		owner.https = true
		dept := defaultDepartment(t, owner)
		miaID := s.addUser(owner, "mia", dept, "user")
		owner.do("PATCH", "/api/users/"+miaID, map[string]any{"first_name": "Mia", "last_name": "Hoffmann"}).want(t, 200, "mia's name")
		s.addUser(owner, "noah", dept, "user")
		mia := secureClient(s, "192.0.2.31")
		mia.do("POST", "/api/auth/login", map[string]string{"username": "mia", "password": "mia-password"}).want(t, 200, "mia signs in")
		noah := secureClient(s, "192.0.2.32")
		noah.do("POST", "/api/auth/login", map[string]string{"username": "noah", "password": "noah-password"}).want(t, 200, "noah signs in")
		issue := func(c *client, name string) string {
			t.Helper()
			link := c.do("POST", "/api/me/app-enrolments", map[string]string{"name": name}).want(t, 201, "issue a code").data()["link"].(string)
			u, err := url.Parse(link)
			if err != nil {
				t.Fatal(err)
			}
			params, err := url.ParseQuery(u.Fragment)
			if err != nil {
				t.Fatal(err)
			}
			return params.Get("secret")
		}
		app := newPhoneApp(s)
		peek := func(secret string) answer {
			return app.request("POST", "/api/app/enrolment", "", "", map[string]any{"secret": secret})
		}
		refused := func(secret, what string) {
			t.Helper()
			if a := peek(secret); a.status != 404 || a.code() != "enrolment_invalid" {
				t.Fatalf("%s: %d %s", what, a.status, a.raw)
			}
		}

		secret := issue(mia, "Mia's Pixel")
		noahSecret := issue(noah, "")
		info := peek(secret).want(t, 200, "peek mia's code").data()
		if info["username"] != "mia" || info["display_name"] != "Mia Hoffmann" || info["install_name"] != "Mia's Pixel" || info["expires_at"] == nil {
			t.Fatalf("mia's code names %v", info)
		}
		if info := peek(noahSecret).want(t, 200, "peek noah's code").data(); info["username"] != "noah" || info["install_name"] != "" {
			t.Fatalf("noah's code names %v", info)
		}
		// Peeking used nothing: the code still signs Mia's app in, once.
		peek(secret).want(t, 200, "peek again")
		p := phoneTokens(t, app.request("POST", "/api/app/sign-in/enrolment", "", "", map[string]any{"secret": secret, "install": appInstall}).
			want(t, 200, "use the code").data())
		if got := app.request("GET", "/api/me", p.AccessToken, "", nil).want(t, 200, "me").data()["id"]; got != miaID {
			t.Fatalf("the code signed in %v, want mia %s", got, miaID)
		}
		refused(secret, "a used code")
		refused("", "no code")
		refused("0000000000000000000000000000000000000000000000000000000000000000", "an unknown code")

		// Replaced, withdrawn and expired codes.
		first := issue(mia, "")
		second := issue(mia, "")
		refused(first, "a replaced code")
		mia.do("DELETE", "/api/me/app-enrolments", nil).want(t, 200, "withdraw")
		refused(second, "a withdrawn code")
		late := issue(mia, "")
		s.clock.Add(appsession.EnrolLifetime)
		refused(late, "an expired code")

		// When the server comes to require a second factor, a code of an
		// account without one would not sign in.
		pending := issue(mia, "")
		owner.stepUp(ownerPassword)
		owner.do("PATCH", "/api/settings/accounts", map[string]any{"require_second_factor": true}).want(t, 200, "require a second factor")
		refused(pending, "a code of an account without the required second factor")
		owner.do("PATCH", "/api/settings/accounts", map[string]any{"require_second_factor": false}).want(t, 200, "no longer require it")
		peek(pending).want(t, 200, "the same code once the rule is off")

		// A code whose account changed its password since, or was disabled,
		// names nobody: it would not sign in.
		changed := issue(mia, "")
		mia.do("PUT", "/api/me/password", map[string]string{"current_password": "mia-password", "new_password": "a-new-password-for-mia"}).
			want(t, 200, "mia changes her password")
		refused(changed, "a code from before a password change")
		disabled := issue(noah, "")
		owner.stepUp(ownerPassword)
		peek(disabled).want(t, 200, "noah's code before the disable")
		noahID := noah.do("GET", "/api/me", nil).want(t, 200, "noah").data()["id"].(string)
		owner.do("POST", "/api/users/"+noahID+"/disable", nil).want(t, 200, "disable noah")
		refused(disabled, "a disabled account's code")
	})
}

// Asking whose account a code is counts against the same sign-in limit of
// the address as using a code, so guessing through the question is no
// cheaper than guessing through the sign-in (#764).
func TestEnrolmentPeekSharesTheSignInLimit(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, map[string]string{"NEOPBX_RATE_LIMIT_LOGIN": "3"})
		app := newPhoneApp(s)
		wrong := strings.Repeat("c", 64)
		app.request("POST", "/api/app/sign-in/enrolment", "", "", map[string]any{"secret": wrong, "install": appInstall}).want(t, 401, "use a wrong code")
		for range 2 {
			app.request("POST", "/api/app/enrolment", "", "", map[string]any{"secret": wrong}).want(t, 404, "ask about a wrong code")
		}
		for path, body := range map[string]map[string]any{
			"/api/app/enrolment":         {"secret": wrong},
			"/api/app/sign-in/enrolment": {"secret": wrong, "install": appInstall},
		} {
			if a := app.request("POST", path, "", "", body); a.status != 429 {
				t.Fatalf("POST %s after three tries from one address: %d %s", path, a.status, a.raw)
			}
		}
	})
}
