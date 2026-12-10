package main

import (
	"encoding/json"
	"fmt"
	"net/http"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"strings"
)

// The desktop app's steps (apps/mobile/tool/ci_desktop_calling.sh): the app
// runs on this machine's X display, so the harness takes its pictures.

var shotName = regexp.MustCompile(`^[a-z0-9-]{1,64}$`)

func (c *controlServer) addDesktopSteps(mux *http.ServeMux) {
	mux.HandleFunc("POST /step/desktop-shot", c.desktopShot)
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
