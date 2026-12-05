package envfile

import (
	"os"
	"path/filepath"
	"reflect"
	"strings"
	"testing"
)

func TestParseReadsValuesTheDotenvWay(t *testing.T) {
	text := "\ufeff# a comment\n" +
		"PLAIN=value\n" +
		"SPACED =  some value  \n" +
		"COMMENTED=value # not part of it\n" +
		"HASH=a#b\n" +
		"SINGLE='keep \\n # as is'\n" +
		`DOUBLE="line\nnext \"quoted\" \\ end" # after` + "\n" +
		"export EXPORTED=yes\n" +
		"EMPTY=\n" +
		"not a pair\n" +
		"1BAD=x\n" +
		"WINDOWS=crlf\r\n"
	got := map[string]string{}
	pairs := 0
	for _, l := range Parse(text) {
		if l.Kind == Pair {
			got[l.Key] = l.Value
			pairs++
		}
	}
	want := map[string]string{
		"PLAIN":     "value",
		"SPACED":    "some value",
		"COMMENTED": "value",
		"HASH":      "a#b",
		"SINGLE":    `keep \n # as is`,
		"DOUBLE":    "line\nnext \"quoted\" \\ end",
		"EXPORTED":  "yes",
		"EMPTY":     "",
		"WINDOWS":   "crlf",
	}
	if !reflect.DeepEqual(got, want) || pairs != len(want) {
		t.Errorf("got %q", got)
	}
}

func TestLoadKeepsWhatIsSet(t *testing.T) {
	path := filepath.Join(t.TempDir(), "neopbx.env")
	if err := os.WriteFile(path, []byte("NEOPBX_PORT=4000\nNEOPBX_HOST=0.0.0.0\nNEOPBX_HOST=10.0.0.1\nNEOPBX_LOG_LEVEL=debug\n"), 0o600); err != nil {
		t.Fatal(err)
	}
	env := map[string]string{"NEOPBX_PORT": "5000"}
	set, err := Load(path, func(k string) string { return env[k] }, func(k, v string) error { env[k] = v; return nil })
	if err != nil {
		t.Fatal(err)
	}
	if env["NEOPBX_PORT"] != "5000" || env["NEOPBX_HOST"] != "0.0.0.0" || env["NEOPBX_LOG_LEVEL"] != "debug" {
		t.Errorf("environment %v", env)
	}
	if !reflect.DeepEqual(set, []string{"NEOPBX_HOST", "NEOPBX_LOG_LEVEL"}) {
		t.Errorf("set %v", set)
	}
	if _, err := Load(filepath.Join(t.TempDir(), "missing.env"), os.Getenv, os.Setenv); err == nil {
		t.Error("a missing file loaded")
	}
}

func TestAddMissingAppendsOnlyUnmentionedKeysAsComments(t *testing.T) {
	template := []Entry{
		{Key: "NEOPBX_PORT", Default: "3376", About: []string{"Port of the console."}},
		{Key: "NEOPBX_HOST", Default: "127.0.0.1"},
		{Key: "NEOPBX_NEW", Default: "on", About: []string{"Something new."}},
	}
	text := "NEOPBX_PORT=4000\n#NEOPBX_HOST=0.0.0.0"
	out, added := AddMissing(text, template)
	if !reflect.DeepEqual(added, []string{"NEOPBX_NEW"}) {
		t.Fatalf("added %v", added)
	}
	if !strings.HasPrefix(out, text+"\n") || !strings.HasSuffix(out, "# Something new.\n# NEOPBX_NEW=on\n") {
		t.Errorf("file became %q", out)
	}
	for _, l := range Parse(out) {
		if l.Kind == Pair && l.Key == "NEOPBX_NEW" {
			t.Error("the new key was added as a setting, not as a comment")
		}
	}
	if again, more := AddMissing(out, template); len(more) != 0 || again != out {
		t.Errorf("a second run added %v", more)
	}
}

func TestAddMissingToFileKeepsTheMode(t *testing.T) {
	path := filepath.Join(t.TempDir(), "neopbx.env")
	if err := os.WriteFile(path, []byte("A=1\n"), 0o640); err != nil {
		t.Fatal(err)
	}
	added, err := AddMissingToFile(path, []Entry{{Key: "B", Default: "2"}})
	if err != nil || len(added) != 1 {
		t.Fatalf("added %v, %v", added, err)
	}
	info, _ := os.Stat(path)
	if info.Mode().Perm() != 0o640 {
		t.Errorf("mode %v", info.Mode().Perm())
	}
	text, _ := os.ReadFile(path)
	if !strings.Contains(string(text), "# B=2") {
		t.Errorf("file %q", text)
	}
}
