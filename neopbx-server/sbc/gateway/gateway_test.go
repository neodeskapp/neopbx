package gateway

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/sbc"
)

func TestTheStateFileIsPrivate(t *testing.T) {
	dir := filepath.Join(t.TempDir(), "sbc")
	if _, err := LoadState(dir); !errors.Is(err, ErrNotPaired) {
		t.Fatalf("an empty folder: %v", err)
	}
	if err := SaveState(dir, State{Server: "https://pbx.example.com", Secret: "s", SiteID: "1"}); err != nil {
		t.Fatal(err)
	}
	if _, err := LoadState(dir); err != nil {
		t.Fatal(err)
	}
	os.Chmod(filepath.Join(dir, StateFile), 0o644)
	if _, err := LoadState(dir); err == nil || !strings.Contains(err.Error(), "chmod 600") {
		t.Fatalf("a state file others may read: %v", err)
	}
}

func TestPairingNeedsHTTPSAndSaysWhatTheServerRefused(t *testing.T) {
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	code := sbc.NewCode()
	if _, err := Pair(ctx, PairOptions{Server: "http://pbx.example.com", Code: code}); err == nil || !strings.Contains(err.Error(), "https") {
		t.Fatalf("plain http: %v", err)
	}
	if _, err := Pair(ctx, PairOptions{Server: "https://pbx.example.com", Code: "short"}); err == nil {
		t.Fatal("a short code was sent")
	}
	srv := httptest.NewTLSServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		// The console's CSRF rule: a write needs the token of the state
		if r.Method == http.MethodGet && r.URL.Path == statePath {
			json.NewEncoder(w).Encode(map[string]any{"success": true, "data": map[string]any{"csrf_token": "t0k"}})
			return
		}
		if r.Header.Get(csrfHeader) != "t0k" {
			w.WriteHeader(http.StatusForbidden)
			json.NewEncoder(w).Encode(map[string]any{"success": false, "error": "no token", "code": "csrf_invalid"})
			return
		}
		var req sbc.PairRequest
		json.NewDecoder(r.Body).Decode(&req)
		w.WriteHeader(http.StatusBadRequest)
		json.NewEncoder(w).Encode(map[string]any{"success": false, "error": "This code does not work.", "code": "site_code_invalid"})
	}))
	defer srv.Close()
	pin := sbc.PinOf(srv.Certificate())
	_, err := Pair(ctx, PairOptions{Server: srv.URL, Code: code, Pin: pin})
	var se *ServerError
	if !errors.As(err, &se) || se.Code != "site_code_invalid" || se.Status != 400 {
		t.Fatalf("a refused code: %v", err)
	}
}

func TestBackoffGrowsWithAShareOfChance(t *testing.T) {
	for range 100 {
		d := jitter(time.Second)
		if d < time.Second || d > 1200*time.Millisecond {
			t.Fatalf("jitter %s", d)
		}
	}
}
