package console

import (
	"encoding/json"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/bridges"
	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/mediaconf"
	"github.com/neodeskapp/neopbx/neopbx-server/music"
)

// Every refusal, warning and reason of bridges, the media settings and
// music on hold has a text in every language file, and the German ones say
// du.
func TestEveryBridgeAndMediaTextIsInEveryLanguage(t *testing.T) {
	var keys []string
	for _, list := range [][]error{bridges.Refusals, mediaconf.Refusals, music.Refusals} {
		for _, err := range list {
			p, ok := calling.AsProblem(err)
			if !ok {
				t.Fatalf("%v is no problem", err)
			}
			keys = append(keys, "api_errors."+p.Code)
		}
	}
	for _, code := range mediaconf.WarningCodes {
		keys = append(keys, "server.media.warning."+code)
	}
	for _, r := range mediaconf.Reasons {
		keys = append(keys, "server.media.held."+r)
	}
	files, err := filepath.Glob(filepath.Join("static", "files", "lang", "*.json"))
	if err != nil || len(files) != 26 {
		t.Fatalf("language files %v %v", files, err)
	}
	for _, f := range files {
		raw, err := os.ReadFile(f)
		if err != nil {
			t.Fatal(err)
		}
		var tree map[string]any
		if err := json.Unmarshal(raw, &tree); err != nil {
			t.Fatal(err)
		}
		for _, key := range keys {
			var node any = tree
			for _, part := range strings.Split(key, ".") {
				m, _ := node.(map[string]any)
				node = m[part]
			}
			text, _ := node.(string)
			if text == "" {
				t.Errorf("%s has no %s", filepath.Base(f), key)
			}
			if strings.HasSuffix(f, "de.json") && (strings.Contains(text, " Sie ") || strings.HasPrefix(text, "Sie ")) {
				t.Errorf("de.json %s says Sie: %s", key, text)
			}
		}
	}
	if len(keys) < 50 {
		t.Fatalf("only %d keys", len(keys))
	}
}
