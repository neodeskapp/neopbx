package console

import (
	"context"
	"fmt"
	"io"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/ari"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/fake"
	"github.com/neodeskapp/neopbx/neopbx-server/console/config"
	"github.com/neodeskapp/neopbx/neopbx-server/console/kit"
	intclock "github.com/neodeskapp/neopbx/neopbx-server/internal/clock"
	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
)

// pbxLink is the fake Asterisk as the link: connected from the start.
type pbxLink struct {
	*fake.Fake
	out chan asterisk.Event
}

func (l *pbxLink) Events() <-chan asterisk.Event { return l.out }

func (l *pbxLink) Run(ctx context.Context) error {
	select {
	case l.out <- asterisk.ConnectionRestored{}:
	case <-ctx.Done():
	}
	<-ctx.Done()
	return nil
}

func (l *pbxLink) Info(context.Context) (ari.Info, error) {
	return ari.Info{Version: "24.0.0", StartedAt: time.Now().Add(time.Hour)}, nil
}

// pbxControl is Asterisk's remote console, up or not.
type pbxControl struct {
	mu   sync.Mutex
	down bool
	sent []string
}

func (c *pbxControl) Command(_ context.Context, cmd string) (string, error) {
	c.mu.Lock()
	defer c.mu.Unlock()
	if c.down {
		return "", fmt.Errorf("%w: test", pbx.ErrNotRunning)
	}
	c.sent = append(c.sent, cmd)
	return "", nil
}

func (c *pbxControl) Send(ctx context.Context, command string) error {
	_, err := c.Command(ctx, command)
	return err
}

// pbxSource gives the server's default model, with an external address
// the test can set.
type pbxSource struct {
	mu       sync.Mutex
	dir      string
	external string
}

func (s *pbxSource) Model(context.Context) (pbx.Model, error) {
	cfg, err := config.Load(func(k string) string {
		return map[string]string{"NEOPBX_DATA_DIR": "/srv/neopbx", "NEOPBX_ASTERISK_CONFIG_DIR": s.dir}[k]
	}, nil)
	if err != nil {
		return pbx.Model{}, err
	}
	s.mu.Lock()
	cfg.ExternalAddress = s.external
	s.mu.Unlock()
	return pbx.Model{Asterisk: pbx.SystemConfig(cfg, "test-only-ari-password-0123456789", pbx.Modules())}, nil
}

type pbxHarness struct {
	*harness
	svc     *pbx.Service
	control *pbxControl
	src     *pbxSource
}

func newPBXHarness(t *testing.T, seams Seams) *pbxHarness {
	t.Helper()
	dir := t.TempDir()
	src := &pbxSource{dir: dir}
	control := &pbxControl{}
	svc, err := pbx.New(pbx.Options{
		ConfigDir: dir, Source: src, Control: control,
		Link: &pbxLink{Fake: fake.New(intclock.Real(), fake.Options{}), out: make(chan asterisk.Event, 16)},
	})
	if err != nil {
		t.Fatal(err)
	}
	svc.Start(context.Background())
	t.Cleanup(svc.Stop)
	h := newHarnessWith(t, nil, seams, func(o *Options) { o.PBX = svc })
	return &pbxHarness{harness: h, svc: svc, control: control, src: src}
}

// call sends a request from addr, a write with a bearer header so the
// CSRF gate lets it through.
func (h *pbxHarness) call(method, target, body, addr string, headers map[string]string) (*http.Response, map[string]any) {
	h.t.Helper()
	var rd io.Reader
	if body != "" {
		rd = strings.NewReader(body)
	}
	r := httptest.NewRequest(method, target, rd)
	r.RemoteAddr = addr
	if method != http.MethodGet {
		r.Header.Set("Authorization", "Bearer test")
		r.Header.Set("Content-Type", "application/json")
	}
	for k, v := range headers {
		r.Header.Set(k, v)
	}
	rec := httptest.NewRecorder()
	h.srv.ServeHTTP(rec, r)
	res := rec.Result()
	return res, decode(h.t, res)
}

const local, remote = "127.0.0.1:40000", "192.0.2.10:40000"

// Without an account system the routes answer the server's own machine
// and nobody else; with one, only the permission guard lets anyone in.
func TestPBXRoutesWithoutAnAccountSystemAnswerOnlyThisMachine(t *testing.T) {
	h := newPBXHarness(t, Seams{})
	for _, c := range []struct {
		method, path, body string
	}{
		{"GET", "/api/pbx/status", ""},
		{"POST", "/api/pbx/apply", ""},
		{"POST", "/api/pbx/restart", `{"when":"idle"}`},
	} {
		if res, got := h.call(c.method, c.path, c.body, local, nil); res.StatusCode >= 300 {
			t.Errorf("%s %s from this machine: %d %v", c.method, c.path, res.StatusCode, got)
		}
		if res, got := h.call(c.method, c.path, c.body, remote, nil); res.StatusCode != 401 || got["code"] != "session_required" {
			t.Errorf("%s %s from elsewhere: %d %v", c.method, c.path, res.StatusCode, got)
		}
		for _, hdr := range []string{"X-Forwarded-For", "Forwarded", "X-Real-IP"} {
			if res, _ := h.call(c.method, c.path, c.body, local, map[string]string{hdr: "192.0.2.20"}); res.StatusCode != 401 {
				t.Errorf("%s %s through a proxy (%s): %d", c.method, c.path, hdr, res.StatusCode)
			}
		}
	}
	if res, _ := h.call("GET", "/api/pbx/status", "", "[::1]:40000", nil); res.StatusCode != 200 {
		t.Errorf("from ::1: %d", res.StatusCode)
	}
}

func TestPBXRoutesWithAnAccountSystemNeedThePermission(t *testing.T) {
	var asked []string
	seams := Seams{
		Identify: func(next http.Handler) http.Handler {
			return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
				if r.Header.Get("X-Test-User") != "" {
					kit.SetIdentity(r, &kit.Identity{UserID: 1, Username: r.Header.Get("X-Test-User")})
				}
				next.ServeHTTP(w, r)
			})
		},
		Permitted: func(r *http.Request, p string) (bool, error) {
			asked = append(asked, p)
			return kit.Who(r).Username == "admin", nil
		},
	}
	h := newPBXHarness(t, seams)
	if res, _ := h.call("GET", "/api/pbx/status", "", local, nil); res.StatusCode != 401 {
		t.Errorf("this machine without a sign-in, accounts present: %d", res.StatusCode)
	}
	if res, got := h.call("GET", "/api/pbx/status", "", remote, map[string]string{"X-Test-User": "bob"}); res.StatusCode != 403 || got["code"] != "permission_denied" {
		t.Errorf("without the permission: %d %v", res.StatusCode, got)
	}
	if res, _ := h.call("GET", "/api/pbx/status", "", remote, map[string]string{"X-Test-User": "admin"}); res.StatusCode != 200 {
		t.Errorf("with the permission: %d", res.StatusCode)
	}
	if len(asked) == 0 || asked[0] != "server.config" {
		t.Errorf("asked for %v", asked)
	}
}

func TestPBXStatusApplyAndRestart(t *testing.T) {
	h := newPBXHarness(t, Seams{})
	var data map[string]any
	deadline := time.Now().Add(5 * time.Second)
	for {
		_, got := h.call("GET", "/api/pbx/status", "", local, nil)
		data, _ = got["data"].(map[string]any)
		link, _ := data["link"].(map[string]any)
		cfg, _ := data["config"].(map[string]any)
		if link != nil && link["connected"] == true && cfg != nil && cfg["revision"] != nil && data["asterisk"] != nil {
			break
		}
		if time.Now().After(deadline) {
			t.Fatalf("status %v", got)
		}
		time.Sleep(5 * time.Millisecond)
	}
	cfg := data["config"].(map[string]any)
	if data["enabled"] != true || cfg["matches_disk"] != true || cfg["last_error"] != nil || data["asterisk"].(map[string]any)["version"] != "24.0.0" {
		t.Errorf("status %v", data)
	}
	if res, _ := h.call("GET", "/api/health", "", remote, nil); res.StatusCode != 200 {
		t.Errorf("health %d", res.StatusCode)
	}
	_, got := h.call("GET", "/api/health", "", remote, nil)
	if got["data"].(map[string]any)["asterisk"] != "connected" {
		t.Errorf("health %v", got)
	}

	// A removed file is drift, and the apply writes it again.
	if err := os.Remove(filepath.Join(h.src.dir, "rtp.conf")); err != nil {
		t.Fatal(err)
	}
	_, got = h.call("GET", "/api/pbx/status", "", local, nil)
	drift := got["data"].(map[string]any)["config"].(map[string]any)
	if drift["matches_disk"] != false || fmt.Sprint(drift["drift"]) != "[map[file:rtp.conf kind:missing]]" {
		t.Errorf("drift %v", drift)
	}
	if res, got := h.call("POST", "/api/pbx/apply", "", local, nil); res.StatusCode != 200 || len(got["data"].(map[string]any)["changes"].([]any)) != 1 {
		t.Errorf("apply after a removal: %d %v", res.StatusCode, got)
	}

	// An apply without a change changes nothing; a refused model answers
	// 422 and the status names the field.
	res, got := h.call("POST", "/api/pbx/apply", "", local, nil)
	if d, _ := got["data"].(map[string]any); res.StatusCode != 200 || len(d["changes"].([]any)) != 0 || d["revision"] != cfg["revision"] {
		t.Errorf("apply %d %v", res.StatusCode, got)
	}
	h.src.mu.Lock()
	h.src.external = "not a host"
	h.src.mu.Unlock()
	res, got = h.call("POST", "/api/pbx/apply", "", local, map[string]string{"Accept-Language": "de"})
	if res.StatusCode != 422 || got["code"] != "config_invalid" || !strings.Contains(got["error"].(string), "gültige") {
		t.Errorf("a refused model: %d %v", res.StatusCode, got)
	}
	_, got = h.call("GET", "/api/pbx/status", "", local, nil)
	last, _ := got["data"].(map[string]any)["config"].(map[string]any)["last_error"].(map[string]any)
	if last == nil || last["code"] != "config_invalid" || !strings.Contains(last["detail"].(string), "system.external_address") || last["message"] == "" {
		t.Errorf("last error %v", last)
	}

	// Restart: the mode is checked, the command goes to the control
	// socket, a missing Asterisk answers 503.
	if res, got := h.call("POST", "/api/pbx/restart", `{"when":"later"}`, local, nil); res.StatusCode != 400 || got["code"] != "invalid_when" {
		t.Errorf("a wrong mode: %d %v", res.StatusCode, got)
	}
	res, got = h.call("POST", "/api/pbx/restart", `{"when":"now"}`, local, nil)
	if d, _ := got["data"].(map[string]any); res.StatusCode != 202 || d["when"] != "now" || d["requested_at"] == nil {
		t.Errorf("restart %d %v", res.StatusCode, got)
	}
	h.control.mu.Lock()
	sent := append([]string(nil), h.control.sent...)
	h.control.down = true
	h.control.mu.Unlock()
	if len(sent) == 0 || sent[len(sent)-1] != "core restart now" {
		t.Errorf("sent %v", sent)
	}
	if res, got := h.call("POST", "/api/pbx/restart", `{"when":"idle"}`, local, nil); res.StatusCode != 503 || got["code"] != "asterisk_not_running" {
		t.Errorf("without Asterisk: %d %v", res.StatusCode, got)
	}
	_, got = h.call("GET", "/api/pbx/status", "", local, nil)
	if r := got["data"].(map[string]any)["restart"].(map[string]any); r["scheduled"] != "now" {
		t.Errorf("restart status %v", r)
	}
}

// With NEOPBX_ASTERISK off the status says so and the writes refuse.
func TestPBXRoutesWithAsteriskOff(t *testing.T) {
	h := &pbxHarness{harness: newHarness(t, nil, Seams{})}
	res, got := h.call("GET", "/api/pbx/status", "", local, nil)
	d, _ := got["data"].(map[string]any)
	if res.StatusCode != 200 || d["enabled"] != false || d["link"] != nil || d["config"] != nil {
		t.Errorf("status %d %v", res.StatusCode, got)
	}
	for _, c := range [][2]string{{"/api/pbx/apply", ""}, {"/api/pbx/restart", `{"when":"idle"}`}} {
		if res, got := h.call("POST", c[0], c[1], local, nil); res.StatusCode != 409 || got["code"] != "asterisk_off" || got["error"] != "This server runs without Asterisk." {
			t.Errorf("%s: %d %v", c[0], res.StatusCode, got)
		}
	}
}
