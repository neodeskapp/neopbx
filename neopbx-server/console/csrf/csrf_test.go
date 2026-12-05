package csrf

import (
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

const secret = "a-secret-of-enough-length"

func protector(t *testing.T, cookieAuth func(*http.Request) bool) *Protector {
	t.Helper()
	p, err := New(Options{Secret: secret, CookieAuth: cookieAuth})
	if err != nil {
		t.Fatal(err)
	}
	return p
}

// fetchToken does a GET through Provider and returns the cookie and token.
func fetchToken(t *testing.T, p *Protector) (*http.Cookie, string) {
	t.Helper()
	var token string
	h := p.Provider(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) { token = Token(r) }))
	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, httptest.NewRequest("GET", "/api/x", nil))
	cookies := rec.Result().Cookies()
	if len(cookies) != 1 || cookies[0].Name != CookieName || !cookies[0].HttpOnly || cookies[0].SameSite != http.SameSiteLaxMode {
		t.Fatalf("cookies %+v", cookies)
	}
	if len(token) != 64 || !strings.HasPrefix(cookies[0].Value, token+".") {
		t.Fatalf("token %q, cookie %q", token, cookies[0].Value)
	}
	return cookies[0], token
}

func gateStatus(p *Protector, r *http.Request) int {
	rec := httptest.NewRecorder()
	p.Gate(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) { w.WriteHeader(204) })).ServeHTTP(rec, r)
	return rec.Code
}

func TestAWriteNeedsTheCookiesToken(t *testing.T) {
	p := protector(t, nil)
	cookie, token := fetchToken(t, p)
	write := func(c *http.Cookie, header string) *http.Request {
		r := httptest.NewRequest("POST", "/api/x", nil)
		if c != nil {
			r.AddCookie(c)
		}
		if header != "" {
			r.Header.Set(HeaderName, header)
		}
		return r
	}
	if got := gateStatus(p, write(cookie, token)); got != 204 {
		t.Errorf("good token: %d", got)
	}
	if got := gateStatus(p, write(cookie, "")); got != 403 {
		t.Errorf("no header: %d", got)
	}
	if got := gateStatus(p, write(nil, token)); got != 403 {
		t.Errorf("no cookie: %d", got)
	}
	forged := &http.Cookie{Name: CookieName, Value: strings.Repeat("a", 64) + "." + strings.Repeat("b", 64)}
	if got := gateStatus(p, write(forged, strings.Repeat("a", 64))); got != 403 {
		t.Errorf("a cookie with a made-up MAC: %d", got)
	}
	other, _ := New(Options{Secret: "another-secret-of-length"})
	if got := gateStatus(other, write(cookie, token)); got != 403 {
		t.Errorf("a cookie of another server: %d", got)
	}
	if got := gateStatus(p, httptest.NewRequest("GET", "/api/x", nil)); got != 204 {
		t.Errorf("GET: %d", got)
	}
}

func TestProviderKeepsAGoodCookie(t *testing.T) {
	p := protector(t, nil)
	cookie, token := fetchToken(t, p)
	var again string
	rec := httptest.NewRecorder()
	r := httptest.NewRequest("GET", "/", nil)
	r.AddCookie(cookie)
	p.Provider(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) { again = Token(r) })).ServeHTTP(rec, r)
	if again != token || len(rec.Result().Cookies()) != 0 {
		t.Errorf("token %q (want %q), cookies set %v", again, token, rec.Result().Cookies())
	}
}

func TestBearerPassesOnlyWithoutACookieSession(t *testing.T) {
	withBearer := httptest.NewRequest("DELETE", "/api/x", nil)
	withBearer.Header.Set("Authorization", "Bearer npt_1_secret")
	if got := gateStatus(protector(t, nil), withBearer); got != 204 {
		t.Errorf("bearer without a session: %d", got)
	}
	signedIn := protector(t, func(*http.Request) bool { return true })
	if got := gateStatus(signedIn, withBearer); got != 403 {
		t.Errorf("bearer next to a session cookie: %d", got)
	}
	empty := httptest.NewRequest("POST", "/api/x", nil)
	empty.Header.Set("Authorization", "Bearer ")
	if got := gateStatus(protector(t, nil), empty); got != 403 {
		t.Errorf("an empty bearer: %d", got)
	}
}

func TestShortSecretIsRefused(t *testing.T) {
	if _, err := New(Options{Secret: "short"}); err == nil {
		t.Error("a short secret was taken")
	}
}

// A token is bound to the session it was made for (issue #22): the pair
// of one session fails for another, and a GET after the change of session
// gets a new token.
func TestATokenIsBoundToItsSession(t *testing.T) {
	p, err := New(Options{Secret: secret, Binding: func(r *http.Request) string { return r.Header.Get("X-Session") }})
	if err != nil {
		t.Fatal(err)
	}
	get := func(session string, c *http.Cookie) (*http.Cookie, string) {
		var token string
		h := p.Provider(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) { token = Token(r) }))
		r := httptest.NewRequest("GET", "/api/x", nil)
		r.Header.Set("X-Session", session)
		if c != nil {
			r.AddCookie(c)
		}
		rec := httptest.NewRecorder()
		h.ServeHTTP(rec, r)
		if cs := rec.Result().Cookies(); len(cs) == 1 {
			return cs[0], token
		}
		return c, token
	}
	write := func(session string, c *http.Cookie, token string) int {
		r := httptest.NewRequest("POST", "/api/x", nil)
		r.Header.Set("X-Session", session)
		r.AddCookie(c)
		r.Header.Set(HeaderName, token)
		return gateStatus(p, r)
	}
	cookieA, tokenA := get("session-a", nil)
	if got := write("session-a", cookieA, tokenA); got != 204 {
		t.Fatalf("own session: %d", got)
	}
	if got := write("session-b", cookieA, tokenA); got != 403 {
		t.Errorf("session a's pair in session b: %d", got)
	}
	if got := write("", cookieA, tokenA); got != 403 {
		t.Errorf("session a's pair signed out: %d", got)
	}
	cookieB, tokenB := get("session-b", cookieA)
	if tokenB == tokenA || cookieB.Value == cookieA.Value {
		t.Error("the GET in another session kept the old token")
	}
	if got := write("session-b", cookieB, tokenB); got != 204 {
		t.Errorf("the new token: %d", got)
	}
}
