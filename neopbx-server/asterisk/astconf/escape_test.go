package astconf

import (
	"errors"
	"fmt"
	"strings"
	"testing"
)

// injections are values that try to break out of a value: a new line, a
// new section, a comment that cuts the rest off, a directive, white space
// the parser would strip, and characters with a meaning in the dialplan.
var injections = []string{
	"a\nb",
	"x\r\n[evil]\r\ntype = endpoint",
	"x\n#include /etc/passwd",
	"x\n#exec /bin/sh",
	"cut;rest",
	"cut ;--rest",
	"cut\\;rest",
	"end\\",
	"--;",
	" lead",
	"trail ",
	"tab\tin",
	"nul\x00in",
	"line\u2028sep",
	"bom\ufeff",
	"bad\xffutf8",
	"[evil]",
	"]",
	"=> x",
	"a=b",
	`"quoted"`,
	"<100>",
	"back\\slash",
	"${SHELL(id)}",
	"$[1+1]",
	"a,b",
	"a&b",
	"a|b",
	"a(b)",
	"#hash",
	"ünïcödé",
}

// structure returns the sections and option names of every rendered file,
// without the values.
func structure(t *testing.T, files Files) []string {
	t.Helper()
	var out []string
	for _, name := range files.Names() {
		for _, l := range parseConf(t, files[name]) {
			if l.Name == "#" {
				out = append(out, name+" ["+l.Section+"] "+l.Value)
				continue
			}
			out = append(out, name+" ["+l.Section+"] "+l.Name)
		}
	}
	return out
}

func values(t *testing.T, files Files) []string {
	t.Helper()
	var out []string
	for _, name := range files.Names() {
		for _, l := range parseConf(t, files[name]) {
			out = append(out, l.Value)
		}
	}
	return out
}

// field is one field of the sample config that can hold text.
type field struct {
	name string // as Validate names it
	set  func(*Config, string)
}

var textFields = []field{
	{"devices[1].display_name", func(c *Config, v string) { c.Devices[1].DisplayName = v }},
	{"devices[1].password", func(c *Config, v string) { c.Devices[1].Password = "long-enough-" + v }},
	{"devices[1].id", func(c *Config, v string) { c.Devices[1].ID = v }},
	{"devices[1].extension", func(c *Config, v string) { c.Devices[1].Extension = v }},
	{"devices[1].emergency_route[0].caller_id", func(c *Config, v string) { c.Devices[1].EmergencyRoute[0].CallerID = v }},
	{"devices[1].emergency_route[0].trunk_id", func(c *Config, v string) { c.Devices[1].EmergencyRoute[0].TrunkID = v }},
	{"devices[1].mailbox", func(c *Config, v string) { c.Devices[1].Mailbox = v }},
	{"devices[1].music_on_hold", func(c *Config, v string) { c.Devices[1].MusicOnHold = v }},
	{"devices[1].codecs[0]", func(c *Config, v string) { c.Devices[1].Codecs[0] = v }},
	{"devices[1].transport", func(c *Config, v string) { c.Devices[1].Transport = Transport(v) }},
	{"trunks[1].id", func(c *Config, v string) { c.Trunks[1].ID = v }},
	{"trunks[1].host", func(c *Config, v string) { c.Trunks[1].Host = v }},
	{"trunks[1].username", func(c *Config, v string) { c.Trunks[1].Username = v }},
	{"trunks[1].password", func(c *Config, v string) { c.Trunks[1].Password = v }},
	{"trunks[1].auth_username", func(c *Config, v string) { c.Trunks[1].AuthUsername = v }},
	{"trunks[1].from_user", func(c *Config, v string) { c.Trunks[1].FromUser = v }},
	{"trunks[1].from_domain", func(c *Config, v string) { c.Trunks[1].FromDomain = v }},
	{"trunks[1].contact_user", func(c *Config, v string) { c.Trunks[1].ContactUser = v }},
	{"trunks[1].match[0]", func(c *Config, v string) { c.Trunks[1].Match = []string{v} }},
	{"trunks[1].dids[0]", func(c *Config, v string) { c.Trunks[1].DIDs[0] = v }},
	{"trunks[1].mode", func(c *Config, v string) { c.Trunks[1].Mode = TrunkMode(v) }},
	{"emergency.route[0].caller_id", func(c *Config, v string) { c.Emergency.Route[0].CallerID = v }},
	{"emergency.route[0].trunk_id", func(c *Config, v string) { c.Emergency.Route[0].TrunkID = v }},
	{"emergency.numbers[0]", func(c *Config, v string) { c.Emergency.Numbers = []string{v} }},
	{"emergency.countries[0]", func(c *Config, v string) { c.Emergency.Countries = []string{v} }},
	{"inbound_fallback.number", func(c *Config, v string) { c.InboundFallback.Number = v }},
	{"inbound_fallback.device_ids[0]", func(c *Config, v string) { c.InboundFallback.DeviceIDs[0] = v }},
	{"hints[1].extension", func(c *Config, v string) { c.Hints[1].Extension = v }},
	{"music_on_hold[1].name", func(c *Config, v string) { c.MusicOnHold[1].Name = v }},
	{"music_on_hold[1].directory", func(c *Config, v string) { c.MusicOnHold[1].Directory = v }},
	{"music_on_hold[1].sort", func(c *Config, v string) { c.MusicOnHold[1].Sort = v }},
	{"modules[0]", func(c *Config, v string) { c.Modules = append([]string{v}, c.Modules...) }},
	{"system.ari_password", func(c *Config, v string) { c.System.ARIPassword = "long-enough-for-ari-" + v }},
	{"system.run_user", func(c *Config, v string) { c.System.RunUser = v }},
	{"system.run_group", func(c *Config, v string) { c.System.RunGroup = v }},
	{"system.directories.config", func(c *Config, v string) { c.System.Directories.Config = "/etc/" + v }},
	{"system.tls_cert_file", func(c *Config, v string) { c.System.TLSCertFile = "/etc/" + v }},
	{"system.tls_key_file", func(c *Config, v string) { c.System.TLSKeyFile = "/etc/" + v }},
	{"system.tls_ca_file", func(c *Config, v string) { c.System.TLSCAFile = "/etc/" + v }},
	{"system.external_address", func(c *Config, v string) { c.System.ExternalAddress = v }},
	{"system.local_networks[0]", func(c *Config, v string) { c.System.LocalNetworks[0] = v }},
	{"system.stun_server", func(c *Config, v string) { c.System.STUNServer = v }},
	{"system.user_agent", func(c *Config, v string) { c.System.UserAgent = v }},
	{"system.realm", func(c *Config, v string) { c.System.Realm = v }},
	{"system.udp.address", func(c *Config, v string) { c.System.UDP.Address = v }},
	{"system.http.address", func(c *Config, v string) { c.System.HTTP.Address = v }},
}

// TestNoFieldCanInject sets every text field to every injection attempt.
// Each attempt must be refused by Validate with an error on that field, or
// come out of the files with the same sections and options as before and
// with the value intact.
func TestNoFieldCanInject(t *testing.T) {
	base, err := Render(sampleConfig())
	if err != nil {
		t.Fatal(err)
	}
	baseStructure := strings.Join(structure(t, base), "\n")
	for _, f := range textFields {
		for _, inj := range injections {
			t.Run(fmt.Sprintf("%s/%q", f.name, inj), func(t *testing.T) {
				cfg := sampleConfig()
				f.set(&cfg, inj)
				files, err := Render(cfg)
				if err != nil {
					var ve ValidationError
					if !errors.As(err, &ve) {
						t.Fatalf("refused without a ValidationError: %v", err)
					}
					return
				}
				if got := strings.Join(structure(t, files), "\n"); got != baseStructure {
					t.Fatalf("the value changed the structure of the files:\n%s", got)
				}
				found := false
				for _, v := range values(t, files) {
					if strings.Contains(v, inj) {
						found = true
						break
					}
				}
				if !found {
					t.Fatalf("value %q was accepted but does not come back intact", inj)
				}
			})
		}
	}
}

// TestFreeTextIsAcceptedAndKept checks that the free-text fields do take
// ordinary unusual text, so the injection test above is not passing only
// because everything is refused.
func TestFreeTextIsAcceptedAndKept(t *testing.T) {
	for _, tc := range []struct {
		field string
		value string
	}{
		{"devices[1].password", "cut;rest"},
		{"devices[1].password", "cut\\;rest"},
		{"devices[1].password", "a=b#c[d]$e{f}"},
		{"trunks[1].password", "--;"},
		{"system.ari_password", "x;--y"},
		{"devices[1].display_name", "Jürgen O'Neill; Sales & Co."},
	} {
		cfg := sampleConfig()
		for _, f := range textFields {
			if f.name == tc.field {
				f.set(&cfg, tc.value)
			}
		}
		files, err := Render(cfg)
		if err != nil {
			t.Errorf("%s = %q refused: %v", tc.field, tc.value, err)
			continue
		}
		found := false
		for _, v := range values(t, files) {
			if strings.Contains(v, tc.value) {
				found = true
			}
		}
		if !found {
			t.Errorf("%s = %q does not come back intact", tc.field, tc.value)
		}
	}
}

func TestRenderValue(t *testing.T) {
	for _, tc := range []struct {
		in, want string
		ok       bool
	}{
		{"plain", "plain", true},
		{"a;b", `a\;b`, true},
		{`a\;b`, `a\\;b`, true},
		{";;", `\;\;`, true},
		{"", "", false},
		{"a\nb", "", false},
		{"a\rb", "", false},
		{" a", "", false},
		{"a ", "", false},
		{"a\x7fb", "", false},
	} {
		got, err := renderValue(tc.in)
		if (err == nil) != tc.ok || got != tc.want {
			t.Errorf("renderValue(%q) = %q, %v; want %q, ok %v", tc.in, got, err, tc.want, tc.ok)
		}
	}
}

// TestWriterRefusesBadNames covers the second guard: even a value that
// slipped past Validate cannot reach a file through the writer.
func TestWriterRefusesBadNames(t *testing.T) {
	for name, write := range map[string]func(w *confWriter){
		"section":     func(w *confWriter) { w.section("a]\n[b") },
		"option":      func(w *confWriter) { w.set("a\nb", "c") },
		"value":       func(w *confWriter) { w.set("a", "b\n[c]") },
		"comment":     func(w *confWriter) { w.comment("a\n[b]") },
		"directive":   func(w *confWriter) { w.directive("exec", "x") },
		"include":     func(w *confWriter) { w.directive("include", "a b") },
		"dialplan":    func(w *confWriter) { w.dialplan("exten => 1,1,NoOp() ; x") },
		"dialplan nl": func(w *confWriter) { w.dialplan("exten => 1,1,NoOp()\n[x]") },
	} {
		w := newConfWriter("test.conf")
		write(w)
		if _, err := w.bytes(); err == nil {
			t.Errorf("%s: the writer took it", name)
		}
	}
}
