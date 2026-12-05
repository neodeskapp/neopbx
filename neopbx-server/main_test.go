package main

import (
	"bytes"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"net/http/cookiejar"
	"os"
	"path/filepath"
	"strings"
	"syscall"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/config"
	"github.com/neodeskapp/neopbx/neopbx-server/internal/productversion"
	"github.com/neodeskapp/neopbx/neopbx-server/internal/testports"
)

func TestVersionPrintsTheProductVersion(t *testing.T) {
	for _, args := range [][]string{{"version"}, {"--version"}} {
		var out, errOut bytes.Buffer
		if code := run(args, &out, &errOut); code != 0 {
			t.Fatalf("%v: exit code %d, stderr %q", args, code, errOut.String())
		}
		want := "neopbx-server " + productversion.Product() + "\n"
		if out.String() != want {
			t.Errorf("%v printed %q, want %q", args, out.String(), want)
		}
	}
}

func TestVersionNamesCommitAndBuildDate(t *testing.T) {
	Commit, BuildDate = "abc1234", "2026-12-05T10:00:00.000Z"
	t.Cleanup(func() { Commit, BuildDate = "", "" })
	if got := versionLine(); !strings.HasSuffix(got, " (abc1234, 2026-12-05T10:00:00.000Z)") {
		t.Errorf("version line %q does not end in the commit and build date", got)
	}
}

func TestUnknownCommandsAreAUsageError(t *testing.T) {
	var out, errOut bytes.Buffer
	if code := run([]string{"frobnicate"}, &out, &errOut); code != exitUsage {
		t.Errorf("exit code %d, want %d", code, exitUsage)
	}
	if out.Len() != 0 || !strings.Contains(errOut.String(), "usage:") || !strings.Contains(errOut.String(), "neopbx-server migrate") {
		t.Errorf("stdout %q, stderr %q", out.String(), errOut.String())
	}
}

// isolate gives a test its own data folder and no settings from the
// machine it runs on.
func isolate(t *testing.T) string {
	t.Helper()
	for _, s := range config.Settings {
		t.Setenv(s.Env, "")
	}
	dir := t.TempDir()
	t.Setenv("NEOPBX_DATA_DIR", dir)
	// No NTP queries from tests
	t.Setenv("NEOPBX_TIMESYNC", "off")
	// No link to an Asterisk of the machine; withAsterisk turns it on
	// against folders of the test.
	t.Setenv("NEOPBX_ASTERISK", "off")
	return dir
}

func TestMigrateAndItsStatus(t *testing.T) {
	dir := isolate(t)
	var out, errOut bytes.Buffer
	if code := run([]string{"migrate", "--status"}, &out, &errOut); code != 0 || !strings.Contains(out.String(), "0001_start  pending") {
		t.Fatalf("status before: %d %q %q", code, out.String(), errOut.String())
	}
	out.Reset()
	if code := run([]string{"migrate"}, &out, &errOut); code != 0 || !strings.Contains(out.String(), "at migration 0002 (2 applied now, sqlite)") {
		t.Fatalf("migrate: %d %q %q", code, out.String(), errOut.String())
	}
	out.Reset()
	if code := run([]string{"migrate", "--status"}, &out, &errOut); code != 0 || !strings.Contains(out.String(), "0001_start  applied 20") {
		t.Errorf("status after: %d %q", code, out.String())
	}
	if _, err := os.Stat(filepath.Join(dir, "neopbx.db")); err != nil {
		t.Errorf("the database is not in the data folder: %v", err)
	}
}

func TestConfigCheckNamesWrongValuesAndPortClashes(t *testing.T) {
	isolate(t)
	var out, errOut bytes.Buffer
	if code := run([]string{"config", "check"}, &out, &errOut); code != 0 || !strings.Contains(out.String(), "127.0.0.1:3376") {
		t.Errorf("defaults: %d %q %q", code, out.String(), errOut.String())
	}
	t.Setenv("NEOPBX_LOG_LEVEL", "loud")
	errOut.Reset()
	if code := run([]string{"config", "check"}, &out, &errOut); code != exitFailed || !strings.Contains(errOut.String(), "NEOPBX_LOG_LEVEL") {
		t.Errorf("wrong level: %d %q", code, errOut.String())
	}
	t.Setenv("NEOPBX_LOG_LEVEL", "")
	t.Setenv("NEOPBX_ASTERISK", "on")
	t.Setenv("NEOPBX_PORT", "8088")
	errOut.Reset()
	if code := run([]string{"config", "check"}, &out, &errOut); code != exitFailed || !strings.Contains(errOut.String(), "ARI") {
		t.Errorf("port of Asterisk: %d %q", code, errOut.String())
	}
}

func TestEnvFileIsReadFirstAndGetsNewSettings(t *testing.T) {
	isolate(t)
	path := filepath.Join(t.TempDir(), "neopbx.env")
	if err := os.WriteFile(path, []byte("NEOPBX_PORT=4455\n"), 0o600); err != nil {
		t.Fatal(err)
	}
	t.Setenv("NEOPBX_ENV_FILE", path)
	t.Setenv("NEOPBX_PORT", "")
	var out, errOut bytes.Buffer
	if code := run([]string{"config", "check"}, &out, &errOut); code != 0 || !strings.Contains(out.String(), ":4455") {
		t.Errorf("the env file was not read: %d %q %q", code, out.String(), errOut.String())
	}
	out.Reset()
	if code := run([]string{"env", "add-missing", path}, &out, &errOut); code != 0 {
		t.Fatalf("add-missing: %d %q", code, errOut.String())
	}
	text, _ := os.ReadFile(path)
	if !strings.HasPrefix(string(text), "NEOPBX_PORT=4455\n") || !strings.Contains(string(text), "# NEOPBX_LOG_LEVEL=info") {
		t.Errorf("file %q", text)
	}
	out.Reset()
	if code := run([]string{"env", "template"}, &out, &errOut); code != 0 || !strings.Contains(out.String(), "# NEOPBX_PORT=3376") {
		t.Errorf("template: %d %q", code, out.String())
	}
}

func TestPortsClash(t *testing.T) {
	err := checkPorts([]listener{{3376, "A"}, {0, "off"}, {0, "off too"}, {3376, "B"}})
	if err == nil || !strings.Contains(err.Error(), "A and B") {
		t.Errorf("error %v", err)
	}
	if err := checkPorts([]listener{{1, "A"}, {2, "B"}}); err != nil {
		t.Error(err)
	}
}

// startServer runs serve in the background on a free port and returns its
// address, its restart function, a stop channel and its exit code.
func startServer(t *testing.T, args ...string) (addr string, restart func(), stop chan struct{}, exit chan int) {
	t.Helper()
	port := testports.Block(t, []int{0}, nil)
	args = append([]string{"-port", fmt.Sprint(port), "-host", "127.0.0.1"}, args...)
	ready := make(chan struct{})
	stop = make(chan struct{})
	exit = make(chan int, 1)
	var errOut bytes.Buffer
	go func() {
		exit <- serve(args, io.Discard, &errOut, serveHooks{
			ready: func(a string, r func()) { addr, restart = a, r; close(ready) },
			stop:  stop,
		})
	}()
	select {
	case <-ready:
	case code := <-exit:
		t.Fatalf("the server ended at its start with %d: %s", code, errOut.String())
	case <-time.After(30 * time.Second):
		t.Fatal("the server did not start")
	}
	return addr, restart, stop, exit
}

func waitExit(t *testing.T, exit chan int) int {
	t.Helper()
	select {
	case code := <-exit:
		return code
	case <-time.After(30 * time.Second):
		t.Fatal("the server did not stop")
		return -1
	}
}

func TestServeAnswersAndStops(t *testing.T) {
	dir := isolate(t)
	addr, _, stop, exit := startServer(t, "-metrics=off")
	res, err := http.Get("http://" + addr + "/api/health")
	if err != nil {
		t.Fatal(err)
	}
	var body struct {
		Success bool `json:"success"`
		Data    struct {
			Version string `json:"version"`
		} `json:"data"`
	}
	_ = json.NewDecoder(res.Body).Decode(&body)
	res.Body.Close()
	if res.StatusCode != 200 || !body.Success || body.Data.Version != productversion.Product() {
		t.Errorf("health %d %+v", res.StatusCode, body)
	}
	// -metrics=off wins over the variable's default
	if res, err := http.Get("http://" + addr + "/metrics"); err != nil || res.StatusCode != 404 {
		t.Errorf("metrics with -metrics=off: %v %v", res, err)
	}
	page, err := http.Get("http://" + addr + "/")
	if err == nil {
		b, _ := io.ReadAll(page.Body)
		page.Body.Close()
		if page.StatusCode != 200 || !strings.Contains(string(b), "NeoPBX") {
			t.Errorf("/: %d %q", page.StatusCode, b)
		}
	}
	close(stop)
	if code := waitExit(t, exit); code != exitOK {
		t.Errorf("exit %d after a stop, want 0", code)
	}
	if _, err := os.Stat(filepath.Join(dir, config.SecretFile)); err != nil {
		t.Errorf("no secret file: %v", err)
	}
}

func TestARestartEndsWithStatusThree(t *testing.T) {
	isolate(t)
	_, restart, _, exit := startServer(t)
	restart()
	if code := waitExit(t, exit); code != exitRestart {
		t.Errorf("exit %d after a restart, want %d", code, exitRestart)
	}
}

func TestServeRefusesWrongSettingsAndFlags(t *testing.T) {
	isolate(t)
	var errOut bytes.Buffer
	if code := serve([]string{"-metrics=maybe"}, io.Discard, &errOut, serveHooks{}); code != exitUsage {
		t.Errorf("a wrong flag: %d", code)
	}
	t.Setenv("NEOPBX_TIMEZONE", "Nowhere/Town")
	if code := serve(nil, io.Discard, &errOut, serveHooks{}); code != exitFailed {
		t.Errorf("a wrong time zone: %d", code)
	}
}

// SIGHUP reads the language files again: a language added while the
// server runs is listed after it.
func TestSIGHUPReloadsTheLanguages(t *testing.T) {
	isolate(t)
	files := t.TempDir()
	lang := filepath.Join(files, "lang")
	if err := os.MkdirAll(lang, 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(lang, "en.json"), []byte(`{"a":"A"}`), 0o644); err != nil {
		t.Fatal(err)
	}
	t.Setenv("NEOPBX_STATIC_DIR", files)
	addr, _, stop, exit := startServer(t)
	defer func() {
		close(stop)
		waitExit(t, exit)
	}()
	count := func() int {
		res, err := http.Get("http://" + addr + "/api/i18n/languages")
		if err != nil {
			t.Fatal(err)
		}
		defer res.Body.Close()
		var body struct {
			Data struct {
				Languages []any `json:"languages"`
			} `json:"data"`
		}
		_ = json.NewDecoder(res.Body).Decode(&body)
		return len(body.Data.Languages)
	}
	if n := count(); n != 1 {
		t.Fatalf("%d languages at the start", n)
	}
	if err := os.WriteFile(filepath.Join(lang, "de.json"), []byte(`{"a":"B"}`), 0o644); err != nil {
		t.Fatal(err)
	}
	if err := syscall.Kill(os.Getpid(), syscall.SIGHUP); err != nil {
		t.Fatal(err)
	}
	deadline := time.Now().Add(5 * time.Second)
	for count() != 2 {
		if time.Now().After(deadline) {
			t.Fatal("the new language is not listed after SIGHUP")
		}
		time.Sleep(20 * time.Millisecond)
	}
}

// withAsterisk turns the link to Asterisk on, against folders of the test
// and an ARI port where nothing listens. It returns the configuration
// folder.
func withAsterisk(t *testing.T) string {
	t.Helper()
	etc := t.TempDir()
	ari := testports.Block(t, []int{0}, nil)
	t.Setenv("NEOPBX_ASTERISK", "on")
	t.Setenv("NEOPBX_ASTERISK_CONFIG_DIR", etc)
	t.Setenv("NEOPBX_ASTERISK_CONTROL", filepath.Join(t.TempDir(), "asterisk.ctl"))
	t.Setenv("NEOPBX_ASTERISK_ARI_URL", fmt.Sprintf("http://127.0.0.1:%d", ari))
	return etc
}

// ownerGet runs the first-run setup on the server at addr and returns a
// GET that sends the owner's session.
func ownerGet(t *testing.T, addr string) func(path string, v any) int {
	t.Helper()
	jar, err := cookiejar.New(nil)
	if err != nil {
		t.Fatal(err)
	}
	c := &http.Client{Jar: jar}
	base := "http://" + addr
	res, err := c.Get(base + "/api/auth/state")
	if err != nil {
		t.Fatal(err)
	}
	var state struct {
		Data struct {
			CSRFToken string `json:"csrf_token"`
		} `json:"data"`
	}
	_ = json.NewDecoder(res.Body).Decode(&state)
	res.Body.Close()
	req, _ := http.NewRequest("POST", base+"/api/setup", strings.NewReader(`{"username":"olivia","password":"owner-password-1"}`))
	req.Header.Set("Content-Type", "application/json")
	req.Header.Set("X-CSRF-Token", state.Data.CSRFToken)
	if res, err = c.Do(req); err != nil {
		t.Fatal(err)
	}
	res.Body.Close()
	if res.StatusCode != 201 {
		t.Fatalf("setup: %d", res.StatusCode)
	}
	return func(path string, v any) int {
		t.Helper()
		res, err := c.Get(base + path)
		if err != nil {
			t.Fatal(err)
		}
		defer res.Body.Close()
		_ = json.NewDecoder(res.Body).Decode(v)
		return res.StatusCode
	}
}

// With Asterisk unreachable the server writes Asterisk's configuration,
// serves the console and says the link is down; the ARI password is made
// with mode 0600 and appears only in ari.conf.
func TestServeWithoutAsteriskReachable(t *testing.T) {
	dir := isolate(t)
	etc := withAsterisk(t)
	addr, _, stop, exit := startServer(t, "-metrics=off")
	defer func() {
		close(stop)
		if code := waitExit(t, exit); code != exitOK {
			t.Errorf("exit %d", code)
		}
	}()
	get := ownerGet(t, addr)
	var health struct {
		Data struct {
			Asterisk string `json:"asterisk"`
		} `json:"data"`
	}
	if code := get("/api/health", &health); code != 200 || health.Data.Asterisk != "disconnected" {
		t.Errorf("health %d %+v", code, health)
	}
	var status struct {
		Data struct {
			Enabled bool `json:"enabled"`
			Link    struct {
				Connected bool    `json:"connected"`
				Error     *string `json:"error"`
			} `json:"link"`
			Config struct {
				Revision    *string `json:"revision"`
				MatchesDisk *bool   `json:"matches_disk"`
			} `json:"config"`
		} `json:"data"`
	}
	deadline := time.Now().Add(10 * time.Second)
	for {
		code := get("/api/pbx/status", &status)
		if code == 200 && status.Data.Config.Revision != nil && status.Data.Link.Error != nil {
			break
		}
		if time.Now().After(deadline) {
			t.Fatalf("status %d %+v", code, status)
		}
		time.Sleep(50 * time.Millisecond)
	}
	if !status.Data.Enabled || status.Data.Link.Connected || status.Data.Config.MatchesDisk == nil || !*status.Data.Config.MatchesDisk {
		t.Errorf("status %+v", status.Data)
	}
	fi, err := os.Stat(filepath.Join(dir, "ari-password"))
	if err != nil || fi.Mode().Perm() != 0o600 {
		t.Fatalf("password file: %v %v", fi, err)
	}
	password, _ := os.ReadFile(filepath.Join(dir, "ari-password"))
	ariConf, err := os.ReadFile(filepath.Join(etc, "ari.conf"))
	if err != nil || !strings.Contains(string(ariConf), strings.TrimSpace(string(password))) {
		t.Errorf("ari.conf does not carry the password: %v", err)
	}
	var raw map[string]any
	get("/api/pbx/status", &raw)
	if b, _ := json.Marshal(raw); strings.Contains(string(b), strings.TrimSpace(string(password))) {
		t.Error("the status shows the ARI password")
	}
}

// With NEOPBX_ASTERISK off nothing is written and the status says so.
func TestServeWithAsteriskOff(t *testing.T) {
	isolate(t)
	etc := t.TempDir()
	t.Setenv("NEOPBX_ASTERISK_CONFIG_DIR", etc)
	addr, _, stop, exit := startServer(t, "-metrics=off")
	defer func() {
		close(stop)
		waitExit(t, exit)
	}()
	var body struct {
		Data map[string]any `json:"data"`
	}
	if code := ownerGet(t, addr)("/api/pbx/status", &body); code != 200 || body.Data["enabled"] != false || body.Data["link"] != nil {
		t.Errorf("status %d %v", code, body.Data)
	}
	if entries, _ := os.ReadDir(etc); len(entries) != 0 {
		t.Errorf("wrote %d files with Asterisk off", len(entries))
	}
}

// The port check takes Asterisk's ports from the settings, and none with
// Asterisk off.
func TestThePortCheckFollowsTheSettings(t *testing.T) {
	load := func(env map[string]string) *config.Config {
		cfg, err := config.Load(func(k string) string { return env[k] }, nil)
		if err != nil {
			t.Fatal(err)
		}
		return cfg
	}
	cfg := load(map[string]string{"NEOPBX_PORT": "5070", "NEOPBX_SIP_PORT": "5070"})
	if err := checkPorts(startListeners(cfg)); err == nil || !strings.Contains(err.Error(), "NEOPBX_SIP_PORT") {
		t.Errorf("SIP port: %v", err)
	}
	cfg = load(map[string]string{"NEOPBX_PORT": "5060", "NEOPBX_SIP_PORT": "5070"})
	if err := checkPorts(startListeners(cfg)); err != nil {
		t.Errorf("5060 is free when SIP moved: %v", err)
	}
	cfg = load(map[string]string{"NEOPBX_PORT": "9000", "NEOPBX_ASTERISK_ARI_URL": "http://127.0.0.1:9000"})
	if err := checkPorts(startListeners(cfg)); err == nil || !strings.Contains(err.Error(), "NEOPBX_ASTERISK_ARI_URL") {
		t.Errorf("ARI port: %v", err)
	}
	cfg = load(map[string]string{"NEOPBX_PORT": "5061", "NEOPBX_ASTERISK": "off"})
	if err := checkPorts(startListeners(cfg)); err != nil {
		t.Errorf("Asterisk off: %v", err)
	}
}
