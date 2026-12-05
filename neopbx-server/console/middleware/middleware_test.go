package middleware

import (
	"crypto/tls"
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

var ok = http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) { w.WriteHeader(http.StatusOK) })

func run(h http.Handler, r *http.Request) *httptest.ResponseRecorder {
	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, r)
	return rec
}

func TestSecurityHeadersAndHSTSOnlyOverHTTPS(t *testing.T) {
	h := SecurityHeaders(SecurityOptions{HSTS: true})(ok)
	plain := run(h, httptest.NewRequest("GET", "/api/health", nil))
	if plain.Header().Get("X-Frame-Options") != "DENY" || plain.Header().Get("X-Content-Type-Options") != "nosniff" ||
		!strings.Contains(plain.Header().Get("Content-Security-Policy"), "frame-ancestors 'none'") {
		t.Errorf("headers %v", plain.Header())
	}
	if plain.Header().Get("Strict-Transport-Security") != "" {
		t.Error("HSTS over plain HTTP")
	}
	r := httptest.NewRequest("GET", "/", nil)
	r.TLS = &tls.ConnectionState{}
	if run(h, r).Header().Get("Strict-Transport-Security") == "" {
		t.Error("no HSTS over HTTPS")
	}
	off := SecurityHeaders(SecurityOptions{})(ok)
	if run(off, r).Header().Get("Strict-Transport-Security") != "" {
		t.Error("HSTS while it is off")
	}
}

func TestCORSAllowsListedOriginsWithoutCredentials(t *testing.T) {
	h := CORS([]string{"https://crm.example.com/"})(ok)
	r := httptest.NewRequest("GET", "/api/health", nil)
	r.Header.Set("Origin", "https://crm.example.com")
	res := run(h, r)
	if res.Header().Get("Access-Control-Allow-Origin") != "https://crm.example.com" || res.Header().Get("Access-Control-Allow-Credentials") != "" {
		t.Errorf("listed origin: %v", res.Header())
	}
	r.Header.Set("Origin", "https://evil.example.com")
	if run(h, r).Header().Get("Access-Control-Allow-Origin") != "" {
		t.Error("an unlisted origin got CORS")
	}
	pre := run(h, httptest.NewRequest("OPTIONS", "/api/x", nil))
	if pre.Code != http.StatusNoContent {
		t.Errorf("OPTIONS /api: %d", pre.Code)
	}
	if run(h, httptest.NewRequest("OPTIONS", "/page", nil)).Code != http.StatusOK {
		t.Error("OPTIONS outside /api was answered by CORS")
	}
}

func TestBodiesReadJSONOnceAndBindChecksFields(t *testing.T) {
	var got struct {
		Name string `json:"name"`
	}
	var bindErr error
	h := Bodies(64)(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		bindErr = Bind(r, &got)
		again, _ := io.ReadAll(r.Body)
		if string(again) != string(Body(r)) {
			t.Errorf("the body is not readable again: %q", again)
		}
		w.WriteHeader(http.StatusOK)
	}))
	post := func(body string) *httptest.ResponseRecorder {
		r := httptest.NewRequest("POST", "/api/x", strings.NewReader(body))
		r.Header.Set("Content-Type", "application/json; charset=utf-8")
		return run(h, r)
	}
	if res := post(`{"name":"Ada"}`); res.Code != 200 || bindErr != nil || got.Name != "Ada" {
		t.Errorf("good body: %d, %v, %+v", res.Code, bindErr, got)
	}
	if post(`{"nmae":"Ada"}`); bindErr == nil {
		t.Error("an unknown field was taken")
	}
	if res := post(`{"name":`); res.Code != http.StatusBadRequest || !strings.Contains(res.Body.String(), `"code":"invalid_json"`) {
		t.Errorf("broken JSON: %d %s", res.Code, res.Body)
	}
	if res := post(`{"name":"` + strings.Repeat("a", 100) + `"}`); res.Code != http.StatusRequestEntityTooLarge {
		t.Errorf("large body: %d", res.Code)
	}
}

func TestRequireJSONRefusesOtherBodies(t *testing.T) {
	h := RequireJSON(func(r *http.Request) bool { return r.URL.Path == "/api/upload" })(ok)
	form := func(path string) *http.Request {
		r := httptest.NewRequest("POST", path, strings.NewReader("a=b"))
		r.Header.Set("Content-Type", "application/x-www-form-urlencoded")
		return r
	}
	if res := run(h, form("/api/x")); res.Code != http.StatusUnsupportedMediaType || !strings.Contains(res.Body.String(), "json_required") {
		t.Errorf("form to /api: %d %s", res.Code, res.Body)
	}
	if run(h, form("/api/upload")).Code != 200 {
		t.Error("the allowed route was refused")
	}
	if run(h, httptest.NewRequest("POST", "/api/x", nil)).Code != 200 {
		t.Error("a write without a body was refused")
	}
}

func TestNoStoreLetsARouteSetItsOwn(t *testing.T) {
	cached := NoStore(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Cache-Control", "public, max-age=60")
	}))
	if got := run(cached, httptest.NewRequest("GET", "/api/x", nil)).Header().Get("Cache-Control"); got != "public, max-age=60" {
		t.Errorf("route's own rule: %q", got)
	}
	if got := run(NoStore(ok), httptest.NewRequest("GET", "/api/x", nil)).Header().Get("Cache-Control"); got != "no-store" {
		t.Errorf("default: %q", got)
	}
	if got := run(NoStore(ok), httptest.NewRequest("GET", "/x.js", nil)).Header().Get("Cache-Control"); got != "" {
		t.Errorf("outside /api: %q", got)
	}
}

func TestUploadLimit(t *testing.T) {
	h := UploadLimit(10)(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if _, err := io.ReadAll(r.Body); err != nil {
			w.WriteHeader(http.StatusRequestEntityTooLarge)
			return
		}
		w.WriteHeader(http.StatusOK)
	}))
	if run(h, httptest.NewRequest("POST", "/api/u", strings.NewReader("12345"))).Code != 200 {
		t.Error("a small upload was refused")
	}
	if run(h, httptest.NewRequest("POST", "/api/u", strings.NewReader(strings.Repeat("x", 50)))).Code != http.StatusRequestEntityTooLarge {
		t.Error("a large upload passed")
	}
}
