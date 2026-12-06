package astconf

import (
	"strings"
	"testing"
)

// guestValues collects the values of an option in a section.
func guestValues(lines []confLine, section, name string) []string {
	var out []string
	for _, l := range lines {
		if l.Section == section && l.Name == name {
			out = append(out, l.Value)
		}
	}
	return out
}

// A guest slot is an endpoint that only the server's loopback address
// reaches, with no password, no aor, audio only and its own context, whose
// dialplan has the guest target and nothing else.
func TestGuestEndpointsReachOnlyTheGuestTargetFromLoopback(t *testing.T) {
	files := renderSample(t, func(c *Config) {
		c.Guests = []Guest{{Name: "gst-w3-1", CallerName: "Website"}}
	})
	lines := parseConf(t, files[FilePJSIPDevices])
	sec := "gst-w3-1"
	want := map[string]string{"type": "endpoint", "context": GuestContext, "identify_by": "username", "allow": "opus,alaw,ulaw",
		"allow_subscribe": "no", "webrtc": "yes", "direct_media": "no"}
	for name, v := range want {
		if got := guestValues(lines, sec, name); len(got) != 1 || got[0] != v {
			t.Errorf("%s = %v, want %s", name, got, v)
		}
	}
	if got := guestValues(lines, sec, "deny"); len(got) != 2 || got[0] != "0.0.0.0/0.0.0.0" || got[1] != "::/0" {
		t.Errorf("deny %v", got)
	}
	if got := guestValues(lines, sec, "permit"); len(got) != 2 || got[0] != "127.0.0.1/255.255.255.255" || got[1] != "::1/128" {
		t.Errorf("permit %v", got)
	}
	for _, name := range []string{"auth", "aors", "outbound_auth", "transport"} {
		if got := guestValues(lines, sec, name); len(got) != 0 {
			t.Errorf("a guest endpoint has %s %v", name, got)
		}
	}
	for _, l := range lines {
		if l.Section == sec && l.Name == "type" && l.Value != "endpoint" {
			t.Errorf("a guest slot has a %s section", l.Value)
		}
	}
	ext := parseConf(t, files[FileExtensions])
	got := guestValues(ext, GuestContext, "exten")
	if len(got) != 1 || !strings.HasPrefix(got[0], GuestTarget+",1,Stasis("+ARIApplication+",guest)") {
		t.Errorf("the guests' dialplan: %v", got)
	}
	// Without guests neither the endpoints nor the context exist.
	none := renderSample(t, nil)
	if strings.Contains(string(none[FilePJSIPDevices]), GuestPrefix) || strings.Contains(string(none[FileExtensions]), GuestContext) {
		t.Error("guest parts without guests")
	}
}

func TestGuestNamesAreChecked(t *testing.T) {
	for _, name := range []string{"dev-1", "gst-", "gst-W1", "gst-w1;x", "gst-" + strings.Repeat("a", 41)} {
		cfg := sampleConfig()
		cfg.Guests = []Guest{{Name: name}}
		if err := Validate(cfg); err == nil {
			t.Errorf("guest %q passed", name)
		}
	}
	cfg := sampleConfig()
	cfg.Guests = []Guest{{Name: "gst-w1-1"}, {Name: "gst-w1-1"}}
	if err := Validate(cfg); err == nil {
		t.Error("a guest twice passed")
	}
	cfg.Guests = []Guest{{Name: "gst-w1-1", CallerName: `Evil" <sip:x>`}}
	if err := Validate(cfg); err == nil {
		t.Error("a caller name with quotes passed")
	}
}
