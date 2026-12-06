package astconf

import (
	"strings"
	"testing"
)

// logChannels returns the channels of logger.conf's [logfiles] section.
func logChannels(t *testing.T, cfg Config) map[string]string {
	t.Helper()
	files, err := Render(cfg)
	if err != nil {
		t.Fatal(err)
	}
	out := map[string]string{}
	in := false
	for _, l := range strings.Split(string(files[FileLogger]), "\n") {
		switch {
		case strings.HasPrefix(l, "["):
			in = l == "[logfiles]"
		case in && strings.Contains(l, "=>"):
			name, levels, _ := strings.Cut(l, "=>")
			out[strings.TrimSpace(name)] = strings.TrimSpace(levels)
		}
	}
	return out
}

// A SIP flood writes a line or two per packet (#576). By default Asterisk
// logs to its output only, which the journal or Docker's log driver caps;
// the files come only when the settings ask for them.
func TestLogFilesOnlyWhenAsked(t *testing.T) {
	cfg := sampleConfig()
	cfg.System.LogFiles = false
	got := logChannels(t, cfg)
	if len(got) != 1 || got["console"] != "notice,warning,error" {
		t.Errorf("default log channels: %v, want only the console with notice,warning,error", got)
	}
	if Defaults().System.LogFiles {
		t.Error("Defaults turns the log files on")
	}

	cfg.System.LogFiles = true
	got = logChannels(t, cfg)
	want := map[string]string{"console": "notice,warning,error", "messages.log": "notice,warning,error", "security.log": "security"}
	if len(got) != len(want) {
		t.Errorf("log channels with the files on: %v, want %v", got, want)
	}
	for k, v := range want {
		if got[k] != v {
			t.Errorf("log channel %s: %q, want %q", k, got[k], v)
		}
	}
}
