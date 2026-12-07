package console

import (
	"context"
	"crypto/ecdsa"
	"crypto/sha256"
	"encoding/base64"
	"encoding/json"
	"fmt"
	"net/http"
	"net/http/httptest"
	"net/url"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/coder/websocket"

	"github.com/neodeskapp/neopbx/neopbx-server/auth"
	"github.com/neodeskapp/neopbx/neopbx-server/console/appsession"
	"github.com/neodeskapp/neopbx/neopbx-server/console/livepush"
	"github.com/neodeskapp/neopbx/neopbx-server/console/passkeys/passkeytest"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/internal/apptest"
)

var appInstall = map[string]string{"name": "NeoPBX on Pixel 9", "kind": "mobile"}

type phoneApp struct {
	*client
	key *ecdsa.PrivateKey
}

func newPhoneApp(s *server) *phoneApp {
	s.t.Helper()
	key, err := apptest.NewKey()
	if err != nil {
		s.t.Fatal(err)
	}
	return &phoneApp{client: secureClient(s, "198.51.100.74"), key: key}
}

// dpop produces the same proof a native install signs with its platform key.
func (a *phoneApp) dpop(method, target, token string) string {
	a.t.Helper()
	proof, err := apptest.Proof(a.key, a.s.clock.Now(), method, target, token)
	if err != nil {
		a.t.Fatal(err)
	}
	return proof
}

func (a *phoneApp) request(method, path, access, refresh string, body any) answer {
	a.t.Helper()
	a.headers["X-NeoPBX-App-Version"] = "1"
	token := access
	if refresh != "" {
		token = refresh
	}
	a.headers["DPoP"] = a.dpop(method, pbxOrigin+path, token)
	delete(a.headers, "Authorization")
	if access != "" {
		a.headers["Authorization"] = "DPoP " + access
	}
	return a.send(method, path, body, "")
}

func (a *phoneApp) password(username, password string) answer {
	return a.request(http.MethodPost, "/api/app/sign-in/password", "", "", map[string]any{
		"username": username, "password": password, "install": appInstall,
	})
}

func (a *phoneApp) refresh(token string) answer {
	return a.request(http.MethodPost, "/api/app/refresh", "", token, map[string]string{"refresh_token": token})
}

func phoneTokens(t *testing.T, data map[string]any) appsession.Pair {
	t.Helper()
	raw, _ := json.Marshal(data)
	var pair appsession.Pair
	if err := json.Unmarshal(raw, &pair); err != nil || pair.AccessToken == "" || pair.RefreshToken == "" || pair.SessionID == "" || pair.TokenType != "DPoP" {
		t.Fatal("expected an app token pair")
	}
	return pair
}

func passwordTokens(t *testing.T, answer answer) appsession.Pair {
	t.Helper()
	answer.want(t, 200, "app password sign-in")
	data, _ := answer.data()["session"].(map[string]any)
	if strings.Contains(answer.header.Get("Set-Cookie"), "neopbx.sid") {
		t.Fatal("app sign-in issued a browser session")
	}
	return phoneTokens(t, data)
}

func TestAppSessionRotationAndProof(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		a := newPhoneApp(s)
		pair := passwordTokens(t, a.password("olivia", ownerPassword))
		n := newPhoneApp(s)
		n.request("GET", "/api/me", pair.AccessToken, "", nil).want(t, 401, "another install with a copied access token")
		n.refresh(pair.RefreshToken).want(t, 401, "another install with a copied refresh token")
		a.headers = map[string]string{"Authorization": "DPoP " + pair.AccessToken}
		a.send("GET", "/api/me", nil, "").want(t, 401, "without proof")
		a.request("GET", "/api/me", pair.AccessToken, "", nil).want(t, 200, "access")
		a.send("GET", "/api/me", nil, "").want(t, 401, "replay of the signed request")
		a.headers["DPoP"] = a.dpop("POST", pbxOrigin+"/api/me", pair.AccessToken)
		a.send("GET", "/api/me", nil, "").want(t, 401, "proof for another method")
		a.headers["DPoP"] = a.dpop("GET", pbxOrigin+"/api/other", pair.AccessToken)
		a.send("GET", "/api/me", nil, "").want(t, 401, "proof for another address")
		s.clock.Add(2 * time.Minute)
		a.request("GET", "/api/me", pair.AccessToken, "", nil).want(t, 200, "touch")
		list := owner.do("GET", "/api/me/app-sessions?limit=1&offset=0", nil).want(t, 200, "app sessions").items()
		row := list[0].(map[string]any)
		if row["name"] != appInstall["name"] || row["last_used_at"] == row["created_at"] {
			t.Fatalf("incorrect session name or activity: %v", row)
		}

		next := phoneTokens(t, a.refresh(pair.RefreshToken).want(t, 200, "rotation").data())
		if next.AccessToken == pair.AccessToken || next.RefreshToken == pair.RefreshToken || next.SessionID != pair.SessionID {
			t.Fatal("rotation must replace both tokens for the same install")
		}
		a.request("GET", "/api/me", pair.AccessToken, "", nil).want(t, 401, "old access token")
		n.refresh(pair.RefreshToken).want(t, 401, "copied spent refresh token without the key")
		a.request("GET", "/api/me", next.AccessToken, "", nil).want(t, 200, "invalid proof did not revoke the session")
		a.refresh(pair.RefreshToken).want(t, 401, "reuse by the install")
		a.request("GET", "/api/me", next.AccessToken, "", nil).want(t, 401, "reuse ended access")
		a.refresh(next.RefreshToken).want(t, 401, "reuse ended renewal")
		audit := owner.do("GET", "/api/audit-log?action=app_session.refresh_reused", nil).want(t, 200, "audit").items()
		if len(audit) != 1 || audit[0].(map[string]any)["target_id"] != pair.SessionID {
			t.Fatalf("missing reuse audit entry: %v", audit)
		}

		pair = passwordTokens(t, a.password("olivia", ownerPassword))
		s.clock.Add(appsession.AccessLifetime)
		a.request("GET", "/api/me", pair.AccessToken, "", nil).want(t, 401, "access expiry")
		pair = phoneTokens(t, a.refresh(pair.RefreshToken).want(t, 200, "refresh after access expiry").data())
		s.clock.Add(appsession.RefreshLifetime)
		a.refresh(pair.RefreshToken).want(t, 401, "refresh expiry")
	})
}

func TestAppSessionConcurrentRotationAndLimit(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		phone := newPhoneApp(s)
		orig := passwordTokens(t, phone.password("olivia", ownerPassword))
		second := newPhoneApp(s)
		second.key = phone.key
		status := make(chan answer, 2)
		var wg sync.WaitGroup
		for _, app := range []*phoneApp{phone, second} {
			wg.Go(func() { status <- app.refresh(orig.RefreshToken) })
		}
		wg.Wait()
		close(status)
		success, refused := 0, 0
		for res := range status {
			switch res.status {
			case 200:
				p := phoneTokens(t, res.data())
				phone.request("GET", "/api/me", p.AccessToken, "", nil).want(t, 401, "family ended after competing rotation")
				success++
			case 401:
				refused++
			default:
				t.Fatalf("unexpected rotation response: %d %s", res.status, res.raw)
			}
		}
		if success != 1 || refused != 1 {
			t.Fatalf("rotation success=%d refused=%d", success, refused)
		}

		old := passwordTokens(t, phone.password("olivia", ownerPassword))
		s.clock.Add(time.Second)
		for range appsession.MaxSessions {
			passwordTokens(t, newPhoneApp(s).password("olivia", ownerPassword))
		}
		phone.request("GET", "/api/me", old.AccessToken, "", nil).want(t, 401, "evicted oldest install")
		if total := owner.do("GET", "/api/me/app-sessions?limit=2", nil).data()["total"]; total != float64(appsession.MaxSessions) {
			t.Fatalf("wrong session total: %v", total)
		}
	})
}

func TestAppSessionRevocationAndStepUp(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		a := newPhoneApp(s)
		p := passwordTokens(t, a.password("olivia", ownerPassword))
		const settings = "/api/settings/apps"
		if res := a.request("PATCH", settings, p.AccessToken, "", map[string]any{}); res.status != 403 || res.code() != "step_up_required" {
			t.Fatalf("app sign-in satisfied step-up: %d %s", res.status, res.raw)
		}
		a.request("POST", "/api/app/step-up", p.AccessToken, "", map[string]string{"password": "wrong"}).
			want(t, 403, "wrong step-up password")
		a.request("POST", "/api/app/step-up", p.AccessToken, "", map[string]string{"password": ownerPassword}).
			want(t, 200, "step-up with password")
		a.request("PATCH", settings, p.AccessToken, "", map[string]any{}).want(t, 200, "settings after step-up")
		s.clock.Add(5*time.Minute + time.Second)
		a.request("PATCH", settings, p.AccessToken, "", map[string]any{}).want(t, 403, "step-up timed out")

		owner.do("PUT", "/api/me/password", map[string]string{"current_password": ownerPassword, "new_password": "updated-password"}).
			want(t, 200, "change password in browser")
		a.refresh(p.RefreshToken).want(t, 401, "password change ended the other session")
		owner.do("GET", "/api/me", nil).want(t, 200, "password change kept this browser session")
		id := s.addUser(owner, "phoneuser", "", "user")
		b := newPhoneApp(s)
		p = passwordTokens(t, b.password("phoneuser", "phoneuser-password"))
		b.request("PATCH", settings, p.AccessToken, "", map[string]any{}).want(t, 403, "ordinary user has no server rights")
		if list := owner.do("GET", "/api/users/"+id+"/app-sessions", nil).want(t, 200, "admin sessions").items(); len(list) != 1 {
			t.Fatalf("admin sessions: %v", list)
		}
		owner.do("DELETE", "/api/users/"+id+"/app-sessions/"+p.SessionID, nil).want(t, 200, "admin removes app session")
		b.refresh(p.RefreshToken).want(t, 401, "removed session")
		p = passwordTokens(t, b.password("phoneuser", "phoneuser-password"))
		owner.do("POST", "/api/users/"+id+"/disable", nil).want(t, 200, "disable")
		b.request("GET", "/api/me", p.AccessToken, "", nil).want(t, 401, "disabled account's access")
		owner.do("POST", "/api/users/"+id+"/enable", nil).want(t, 200, "enable")
		b.refresh(p.RefreshToken).want(t, 401, "enable did not restore old app session")
	})
}

func TestAppPasswordLockoutAndCodes(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, map[string]string{"NEOPBX_LOGIN_MAX_FAILURES": "2"})
		owner := s.setup()
		owner.https = true
		s.addUser(owner, "blocked", "", "user")
		a := newPhoneApp(s)
		for range 2 {
			wrong := a.password("blocked", "wrong").want(t, 401, "bad password")
			missing := a.password("does-not-exist", "wrong").want(t, 401, "unknown account")
			if string(wrong.raw) != string(missing.raw) {
				t.Fatal("password response discloses account existence")
			}
		}
		a.password("blocked", "blocked-password").want(t, 429, "existing account lockout")
		a.password("does-not-exist", "wrong").want(t, 429, "unknown account lockout uses the same limit")
		totp := owner.do("POST", "/api/me/second-factor/totp", nil).want(t, 200, "TOTP setup").data()["secret"].(string)
		code, _ := auth.TOTPCode(totp, s.clock.Now())
		confirm := owner.do("POST", "/api/me/second-factor/totp/confirm", map[string]string{"code": code}).want(t, 200, "confirm TOTP")
		recovery := confirm.data()["recovery_codes"].([]any)[0].(string)
		s.clock.Add(30 * time.Second)
		code, _ = auth.TOTPCode(totp, s.clock.Now())
		challenge := a.password("olivia", ownerPassword).want(t, 200, "password before TOTP").data()["challenge"]
		finish := func(app *phoneApp, challenge any, code string) answer {
			return app.request("POST", "/api/app/sign-in/second-factor", "", "",
				map[string]any{"challenge": challenge, "code": code, "install": appInstall})
		}
		newPhoneApp(s).request("POST", "/api/app/sign-in/second-factor", "", "",
			map[string]any{"challenge": challenge, "code": code, "install": appInstall}).want(t, 401, "another install")
		phoneTokens(t, finish(a, challenge, code).want(t, 200, "TOTP").data())
		finish(a, challenge, code).want(t, 401, "challenge only works once")
		challenge = a.password("olivia", ownerPassword).data()["challenge"]
		finish(a, challenge, code).want(t, 401, "TOTP already spent")
		phoneTokens(t, finish(a, challenge, recovery).want(t, 200, "recovery code").data())
		challenge = a.password("olivia", ownerPassword).data()["challenge"]
		finish(a, challenge, recovery).want(t, 401, "recovery code already spent")
	})
}

func TestAppPasskeyAndAssociations(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		owner.https = true
		owner.stepUp(ownerPassword)
		passkey := passkeytest.New(pbxOrigin)
		addPasskey(t, owner, passkey, "Laptop").want(t, 201, "register a passkey")
		cert := sha256.Sum256([]byte("test Android certificate"))
		fingerprint := fmt.Sprintf("%X", cert)
		owner.do("PATCH", "/api/settings/apps", map[string]any{"android_sha256_fingerprints": []string{fingerprint},
			"return_urls": []string{pbxOrigin + "/app/return"}}).want(t, 200, "configure association")
		links := owner.do("GET", "/.well-known/assetlinks.json", nil).want(t, 200, "Android association")
		if !strings.Contains(string(links.raw), "get_login_creds") || !strings.Contains(string(links.raw), "org.neopbx.app") {
			t.Fatalf("wrong Android association: %s", links.raw)
		}
		apple := owner.do("GET", "/.well-known/apple-app-site-association", nil).want(t, 200, "Apple association")
		if !strings.Contains(string(apple.raw), `"apps":[]`) {
			t.Fatalf("Apple association must be empty without a team ID: %s", apple.raw)
		}
		a := newPhoneApp(s)
		data := map[string]any{"install": appInstall}
		token, opts := ceremonyOf(t, a.request("POST", "/api/app/sign-in/passkey/options", "", "", data).want(t, 200, "native options"))
		origin := "android:apk-key-hash:" + base64.RawURLEncoding.EncodeToString(cert[:])
		credential, err := passkey.Sign(optsChallenge(t, opts), "pbx.example", origin)
		if err != nil {
			t.Fatal(err)
		}
		data["ceremony"], data["credential"] = token, json.RawMessage(credential)
		newPhoneApp(s).request("POST", "/api/app/sign-in/passkey", "", "", data).want(t, 401, "assertion from a different install")
		p := phoneTokens(t, a.request("POST", "/api/app/sign-in/passkey", "", "", data).want(t, 200, "Android native passkey").data())
		a.request("POST", "/api/app/sign-in/passkey", "", "", data).want(t, 401, "spent ceremony")
		token, opts = ceremonyOf(t, a.request("POST", "/api/app/step-up/passkey/options", p.AccessToken, "", nil).want(t, 200, "step-up options"))
		credential, err = passkey.Sign(optsChallenge(t, opts), "pbx.example", origin)
		if err != nil {
			t.Fatal(err)
		}
		a.request("POST", "/api/app/step-up", p.AccessToken, "", map[string]any{
			"passkey": map[string]any{"ceremony": token, "credential": json.RawMessage(credential)},
		}).want(t, 200, "app passkey step-up")
	})
}

func TestAppProviderSignInWithPKCE(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		owner.https = true
		owner.stepUp(ownerPassword)
		provider := idp(t, s)
		id := addProvider(t, owner, provider, nil)
		a := newPhoneApp(s)
		verifier := strings.Repeat("x", 43)
		digest := sha256.Sum256([]byte(verifier))
		const scheme = "org.neopbx.app:/oauth/callback"
		const state = "test-state-for-provider-sign-in"
		body := map[string]any{"provider_id": id, "return_url": "https://outside.example/app/return",
			"state": state, "code_challenge": base64.RawURLEncoding.EncodeToString(digest[:]), "install": appInstall}
		a.request("POST", "/api/app/sign-in/provider/start", "", "", body).want(t, 400, "return to unregistered URL")
		body["return_url"] = scheme
		start := a.request("POST", "/api/app/sign-in/provider/start", "", "", body).want(t, 200, "provider app start")
		u, err := url.Parse(start.data()["browser_url"].(string))
		if err != nil {
			t.Fatal(err)
		}
		browser := secureClient(s, "192.0.2.132")
		next := browser.do("GET", u.RequestURI(), nil).want(t, 302, "browser goes to provider")
		provider.Next(mira)
		callback := browse(t, next.header.Get("Location"))
		res := browser.do("GET", callback.RequestURI(), nil).want(t, 302, "browser returns to phone")
		raw := res.header.Get("Location")
		if !strings.HasPrefix(raw, scheme+"#") || strings.Contains(res.header.Get("Set-Cookie"), "neopbx.sid") {
			t.Fatal("provider failed to hand back to app without a browser session")
		}
		params, err := url.ParseQuery(strings.TrimPrefix(raw, scheme+"#"))
		if err != nil || params.Get("state") != state || params.Get("code") == "" {
			t.Fatal("return link does not carry the one-time exchange code and state")
		}
		body = map[string]any{"return_url": scheme, "state": state, "code": params.Get("code"), "code_verifier": strings.Repeat("y", 43)}
		exchange := func(app *phoneApp) answer {
			return app.request("POST", "/api/app/sign-in/provider/exchange", "", "", body)
		}
		exchange(a).want(t, 401, "wrong PKCE verifier")
		body["code_verifier"] = verifier
		exchange(newPhoneApp(s)).want(t, 401, "wrong installation key")
		body["state"] = "test-state-for-another-sign-in"
		exchange(a).want(t, 401, "wrong state")
		body["state"] = state
		p := phoneTokens(t, exchange(a).want(t, 200, "provider code exchange").data())
		me := a.request("GET", "/api/me", p.AccessToken, "", nil).want(t, 200, "provider identity").data()
		if me["username"] != mira.Username {
			t.Fatalf("provider identity %v", me["username"])
		}
		exchange(a).want(t, 401, "used provider code")
	})
}

func TestAppEnrolmentAndSIPDevice(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		owner.https = true
		id := s.addUser(owner, "qrperson", "", "user")
		browser := secureClient(s, "192.0.2.122")
		browser.do("POST", "/api/auth/login", map[string]string{"username": "qrperson", "password": "qrperson-password"}).want(t, 200, "browser login")
		owner.do("POST", "/api/extensions", map[string]any{
			"number": "207", "name": "QR person", "department_id": defaultDepartment(t, owner), "account_id": id,
		}).want(t, 201, "extension for app")
		issue := func() string {
			res := browser.do("POST", "/api/me/app-enrolments", map[string]string{"name": "NeoPBX on phone"}).
				want(t, 201, "issue QR").data()
			u, err := url.Parse(res["link"].(string))
			if err != nil {
				t.Fatal(err)
			}
			params, err := url.ParseQuery(u.Fragment)
			if err != nil || len(params) != 3 || params.Get("v") != "1" || params.Get("server") != pbxOrigin {
				t.Fatalf("invalid QR format: %v", err)
			}
			return params.Get("secret")
		}
		a := newPhoneApp(s)
		redeem := func(secret string) answer {
			return a.request("POST", "/api/app/sign-in/enrolment", "", "", map[string]any{"secret": secret, "install": appInstall})
		}
		old := issue()
		s.clock.Add(appsession.EnrolLifetime)
		redeem(old).want(t, 401, "five-minute expiry")
		old = issue()
		secret := issue()
		redeem(old).want(t, 401, "another link replaced the first")
		p := phoneTokens(t, redeem(secret).want(t, 200, "QR sign-in").data())
		redeem(secret).want(t, 401, "enrolment is spent")
		if got := a.request("GET", "/api/me", p.AccessToken, "", nil).data()["id"]; got != id {
			t.Fatalf("QR sign-in selected account %v, want %s", got, id)
		}
		credential := a.request("POST", "/api/app/sip-credentials", p.AccessToken, "", nil).
			want(t, 200, "SIP credentials for install").data()
		row := browser.do("GET", "/api/me/app-sessions", nil).items()[0].(map[string]any)
		if row["name"] != "NeoPBX on phone" || row["device_id"] != credential["device_id"] {
			t.Fatalf("session and calling device did not join: %v", row)
		}
		b := newPhoneApp(s)
		another := passwordTokens(t, b.password("qrperson", "qrperson-password"))
		c2 := b.request("POST", "/api/app/sip-credentials", another.AccessToken, "", nil).want(t, 200, "second install").data()
		if credential["device_id"] == c2["device_id"] || credential["password"] == c2["password"] {
			t.Fatal("installs shared SIP credentials")
		}
		a.request("DELETE", "/api/me/app-sessions/"+p.SessionID, p.AccessToken, "", nil).want(t, 200, "remove own app session")
		var n int
		if err := db.QueryRow(context.Background(), `SELECT COUNT(*) FROM devices WHERE id = ?`, credential["device_id"]).Scan(&n); err != nil || n != 0 {
			t.Fatalf("SIP device survived session removal: %d, %v", n, err)
		}
		a.request("POST", "/api/app/sip-credentials", p.AccessToken, "", nil).want(t, 401, "revoked credentials")
	})
}

func TestAppLiveEventsRequiresInstallProof(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		app := newPhoneApp(s)
		p := passwordTokens(t, app.password("olivia", ownerPassword))
		web := httptest.NewServer(s.srv)
		defer web.Close()
		h := http.Header{"Authorization": {"DPoP " + p.AccessToken}}
		upgrade := "ws" + strings.TrimPrefix(web.URL, "http") + livepush.Path
		ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer cancel()
		_, res, err := websocket.Dial(ctx, upgrade, &websocket.DialOptions{HTTPHeader: h})
		if err == nil || res == nil || res.StatusCode != 401 {
			t.Fatalf("live socket accepted a copied access token: %v", err)
		}
		h.Set("DPoP", app.dpop("GET", web.URL+livepush.Path, p.AccessToken))
		conn, _, err := websocket.Dial(ctx, upgrade, &websocket.DialOptions{HTTPHeader: h})
		if err != nil {
			t.Fatal(err)
		}
		defer conn.CloseNow()
		owner.do("DELETE", "/api/me/app-sessions/"+p.SessionID, nil).want(t, 200, "remove app with socket")
		h.Set("DPoP", app.dpop("GET", web.URL+livepush.Path, p.AccessToken))
		_, res, err = websocket.Dial(ctx, upgrade, &websocket.DialOptions{HTTPHeader: h})
		if err == nil || res == nil || res.StatusCode != 401 {
			t.Fatal("removed app could still open a live socket")
		}
	})
}
