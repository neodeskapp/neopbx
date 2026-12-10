package main

import (
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"strings"
	"sync"

	"github.com/neodeskapp/neopbx/neopbx-server/phonefarm"
)

// The desktop app's steps (apps/mobile/tool/ci_desktop_calling.sh): the app
// runs on this machine's X display, so the harness takes its pictures.

var shotName = regexp.MustCompile(`^[a-z0-9-]{1,64}$`)

func (c *controlServer) addDesktopSteps(mux *http.ServeMux) {
	mux.HandleFunc("POST /step/desktop-shot", c.desktopShot)
	mux.HandleFunc("POST /step/call-from-c", c.callFromC)
	mux.HandleFunc("POST /step/hangup-c", c.hangupC)
}

// Phone C's call to the app: a second call while one runs (a call that
// waits, two calls).
var (
	callCMu sync.Mutex
	callC   *phonefarm.Call
)

// callFromC makes phone C call the target (200 by default) and answers at
// once; the call goes on in the background until hangup-c.
func (c *controlServer) callFromC(w http.ResponseWriter, r *http.Request) {
	var in struct {
		Target string `json:"target"`
	}
	_ = json.NewDecoder(r.Body).Decode(&in)
	if in.Target == "" {
		in.Target = "200"
	}
	go func() {
		ctx, cancel := context.WithTimeout(c.runCtx, stepTimeout)
		defer cancel()
		call, err := c.phoneC.Dial(ctx, in.Target)
		if err != nil {
			fmt.Printf("asterisk_test: phone C dial: %v\n", err)
			return
		}
		callCMu.Lock()
		callC = call
		callCMu.Unlock()
	}()
	writeJSON(w, http.StatusOK, map[string]bool{"ok": true})
}

// hangupC ends phone C's call, if it has one.
func (c *controlServer) hangupC(w http.ResponseWriter, r *http.Request) {
	callCMu.Lock()
	call := callC
	callC = nil
	callCMu.Unlock()
	if call != nil {
		ctx, cancel := context.WithTimeout(r.Context(), stepTimeout)
		defer cancel()
		_ = call.Hangup(ctx)
	}
	writeJSON(w, http.StatusOK, map[string]bool{"ok": true})
}

// desktopShot saves the app's window as CALL_ENGINE_SHOT_DIR/<name>.png. It
// does nothing without that folder or a display: pictures are for people,
// the test does not hang on them.
func (c *controlServer) desktopShot(w http.ResponseWriter, r *http.Request) {
	var in struct {
		Name string `json:"name"`
	}
	_ = json.NewDecoder(r.Body).Decode(&in)
	if !shotName.MatchString(in.Name) {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "name"})
		return
	}
	dir := os.Getenv("CALL_ENGINE_SHOT_DIR")
	if dir == "" || os.Getenv("DISPLAY") == "" {
		writeJSON(w, http.StatusOK, map[string]bool{"ok": true})
		return
	}
	if err := os.MkdirAll(dir, 0o755); err != nil {
		writeJSON(w, http.StatusOK, map[string]string{"skipped": err.Error()})
		return
	}
	window := "root"
	if out, err := exec.CommandContext(r.Context(), "xdotool", "search", "--onlyvisible", "--name", "^NeoPBX$").Output(); err == nil {
		if ids := strings.Fields(string(out)); len(ids) > 0 {
			window = ids[0]
		}
	}
	file := filepath.Join(dir, in.Name+".png")
	if out, err := exec.CommandContext(r.Context(), "import", "-window", window, file).CombinedOutput(); err != nil {
		fmt.Printf("asterisk_test: desktop-shot %s: %v %s\n", in.Name, err, out)
		writeJSON(w, http.StatusOK, map[string]string{"skipped": err.Error()})
		return
	}
	writeJSON(w, http.StatusOK, map[string]bool{"ok": true})
}
