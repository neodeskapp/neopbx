package provisioning

import (
	"context"
	"crypto/hmac"
	"crypto/md5"
	"crypto/sha256"
	"encoding/base64"
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"net/http/httptest"
	"net/url"
	"strings"
	"testing"
	"time"
)

// The two examples of chapter 1.3.4 of the API guide for the Yealink
// Management Cloud Service, version 38.10.0.2, written out as the guide
// prints them.
func TestYealinkStringToSignFollowsTheGuide(t *testing.T) {
	body := YealinkStringToSign("POST", "KOK7YpXasjJC+MslP+MGWw==", "2df23f2d9c255e7138dc603b3847b58a",
		"b681e77450a04d22aaffc914a3379561", "1544008291631", "/api/open/v1/manager/device/add", nil)
	want := "POST\nContent-MD5:KOK7YpXasjJC+MslP+MGWw==\nX-Ca-Key:2df23f2d9c255e7138dc603b3847b58a\n" + // gitleaks:allow
		"X-Ca-Nonce:b681e77450a04d22aaffc914a3379561\nX-Ca-Timestamp:1544008291631\napi/open/v1/manager/device/add"
	if body != want {
		t.Errorf("body example:\n%q\nwant\n%q", body, want)
	}
	query := YealinkStringToSign("GET", "", "2df23f2d9c255e7138dc603b3847b58a", "9e730a223b48433785494801fb016d39",
		"1544094691000", "/api/open/v1/manager/device/getDetail", url.Values{"id": {"9ffab325167e479e9fd771746959ea2c"}})
	want = "GET\nX-Ca-Key:2df23f2d9c255e7138dc603b3847b58a\nX-Ca-Nonce:9e730a223b48433785494801fb016d39\n" + // gitleaks:allow
		"X-Ca-Timestamp:1544094691000\napi/open/v1/manager/device/getDetail\nid=9ffab325167e479e9fd771746959ea2c"
	if query != want {
		t.Errorf("query example:\n%q\nwant\n%q", query, want)
	}
	// Keys in order; an empty value leaves the key alone
	got := YealinkStringToSign("GET", "", "k", "n", "1", "/p", url.Values{"mac": {"x"}, "a": {""}})
	if !strings.HasSuffix(got, "\np\na&mac=x") {
		t.Errorf("query order: %q", got)
	}
}

// fakeRPS checks every request's signature as the service would and
// keeps the devices.
type fakeRPS struct {
	t       *testing.T
	secret  string
	devices map[string]string
	refuse  bool
}

func (f *fakeRPS) ServeHTTP(w http.ResponseWriter, r *http.Request) {
	body, _ := io.ReadAll(r.Body)
	md := ""
	if len(body) > 0 {
		sum := md5.Sum(body)
		md = base64.StdEncoding.EncodeToString(sum[:])
		if r.Header.Get("Content-MD5") != md {
			f.t.Errorf("Content-MD5 %q, want %q", r.Header.Get("Content-MD5"), md)
		}
	}
	m := hmac.New(sha256.New, []byte(f.secret))
	m.Write([]byte(YealinkStringToSign(r.Method, md, r.Header.Get("X-Ca-Key"), r.Header.Get("X-Ca-Nonce"),
		r.Header.Get("X-Ca-Timestamp"), r.URL.Path, r.URL.Query())))
	if r.Header.Get("X-Ca-Signature") != base64.StdEncoding.EncodeToString(m.Sum(nil)) {
		w.Write([]byte(`{"ret":-1,"error":{"errorCode":401,"msg":"signature"}}`))
		return
	}
	if f.refuse {
		w.Write([]byte(`{"ret":-1,"error":{"errorCode":400,"msg":"device.mac.added.by.other"}}`))
		return
	}
	var in struct {
		MACs []string `json:"macs"`
		URL  string   `json:"uniqueServerUrl"`
	}
	_ = json.Unmarshal(body, &in)
	switch r.URL.Path {
	case "/api/open/v1/manager/rpsDevice/batchAdd":
		for _, mac := range in.MACs {
			f.devices[mac] = in.URL
		}
	case "/api/open/v1/manager/rpsDevice/batchDelete":
		for _, mac := range in.MACs {
			delete(f.devices, mac)
		}
	case "/api/open/v1/manager/rpsDevice/checkDevice":
		_, known := f.devices[r.URL.Query().Get("mac")]
		json.NewEncoder(w).Encode(map[string]any{"ret": 1, "data": map[string]any{"known": known}})
		return
	default:
		w.WriteHeader(http.StatusNotFound)
		return
	}
	w.Write([]byte(`{"ret":1,"data":[]}`))
}

func TestTheYealinkRPSClient(t *testing.T) {
	fake := &fakeRPS{t: t, secret: "the-secret", devices: map[string]string{}}
	srv := httptest.NewServer(fake)
	defer srv.Close()
	ctx := context.Background()
	c := &YealinkRPS{BaseURL: srv.URL, KeyID: "the-id", Secret: "the-secret", Now: func() time.Time { return time.Unix(1544008291, 0) }}
	if err := c.Assign(ctx, "001565aabb01", "https://pbx.example.com/provisioning/7/T/"); err != nil {
		t.Fatal(err)
	}
	if fake.devices["001565aabb01"] != "https://pbx.example.com/provisioning/7/T/" {
		t.Errorf("devices: %v", fake.devices)
	}
	data, err := c.Check(ctx, "001565aabb01")
	if err != nil || !strings.Contains(string(data), `"known":true`) {
		t.Errorf("check: %s %v", data, err)
	}
	if err := c.Remove(ctx, "001565aabb01"); err != nil || len(fake.devices) != 0 {
		t.Errorf("remove: %v %v", err, fake.devices)
	}
	wrong := *c
	wrong.Secret = "another"
	var re *RedirectError
	if err := wrong.Assign(ctx, "001565aabb01", "https://x.example/"); !errors.As(err, &re) || re.Code != "401" {
		t.Errorf("a wrong secret: %v", err)
	}
	fake.refuse = true
	if err := c.Assign(ctx, "001565aabb01", "https://x.example/"); !errors.As(err, &re) || re.Message != "device.mac.added.by.other" {
		t.Errorf("a refusal: %v", err)
	}
	if err := (&YealinkRPS{BaseURL: srv.URL}).Assign(ctx, "001565aabb01", "https://x.example/"); !errors.Is(err, ErrRedirectNotSetUp) {
		t.Errorf("without an account: %v", err)
	}
}

func TestRedirectGivesTheServiceThePhonesOwnURL(t *testing.T) {
	e := newTestEnv(t)
	fake := NewFakeRedirector()
	e.svc.Redirector = func(_ context.Context, service string) (Redirector, error) {
		if service != RedirectYealinkRPS {
			return nil, ErrRedirectNotBuilt
		}
		return fake, nil
	}
	ph := e.phone("001565aabb01", "yealink-t54w", "17")
	service, err := e.svc.Redirect(context.Background(), e.set, ph)
	if err != nil || service != RedirectYealinkRPS {
		t.Fatalf("redirect: %s %v", service, err)
	}
	if fake.URL("001565aabb01") != mustURL(t, e, ph) {
		t.Errorf("the service got %q", fake.URL("001565aabb01"))
	}
	ph.Redirect = service
	if err := e.svc.Unredirect(context.Background(), ph); err != nil || fake.URL("001565aabb01") != "" {
		t.Errorf("unredirect: %v, %q", err, fake.URL("001565aabb01"))
	}
	snom := e.phone("000413aabb01", "snom-d385", "18")
	if _, err := e.svc.Redirect(context.Background(), e.set, snom); !errors.Is(err, ErrRedirectNotBuilt) {
		t.Errorf("Snom: %v", err)
	}
}
