package astconf

import (
	"strings"
	"testing"
)

// endpointOptions returns the values of one option in every endpoint
// section of a PJSIP file, keyed by section name. An endpoint without the
// option is there with no values.
func endpointOptions(t *testing.T, file []byte, option string) map[string][]string {
	t.Helper()
	out := map[string][]string{}
	section, isEndpoint := "", false
	for _, l := range parseConf(t, file) {
		switch {
		case l.Name == "[]":
			section, isEndpoint = l.Section, false
		case l.Name == "type":
			isEndpoint = l.Value == "endpoint"
			if isEndpoint {
				out[section] = out[section][:0:0]
			}
		case isEndpoint && l.Name == option:
			out[section] = append(out[section], l.Value)
		}
	}
	return out
}

// TestMessagesNeverReachTheCallDialplan checks #57: every endpoint sends
// SIP MESSAGE to a context without extensions, never to its call context.
func TestMessagesNeverReachTheCallDialplan(t *testing.T) {
	files := renderSample(t, nil)
	for _, f := range []string{FilePJSIPDevices, FilePJSIPTrunks} {
		got := endpointOptions(t, files[f], "message_context")
		if len(got) == 0 {
			t.Fatalf("%s: no endpoints", f)
		}
		for ep, v := range got {
			if len(v) != 1 || v[0] != MessageContext {
				t.Errorf("%s: endpoint %s has message_context %v, want %s", f, ep, v, MessageContext)
			}
		}
	}
	ext := string(files[FileExtensions])
	i := strings.Index(ext, "["+MessageContext+"]")
	if i < 0 {
		t.Fatalf("extensions.conf has no [%s]", MessageContext)
	}
	rest := ext[i+len(MessageContext)+2:]
	if j := strings.Index(rest, "\n["); j >= 0 {
		rest = rest[:j]
	}
	for _, l := range parseConf(t, []byte(rest)) {
		if l.Name != "#" {
			t.Errorf("[%s] holds %q; it must stay empty", MessageContext, l.Name+" "+l.Value)
		}
	}
}

// sectionOptions returns the options of the first section with the name,
// as name to values.
func sectionOptions(t *testing.T, file []byte, name string) map[string][]string {
	t.Helper()
	var out map[string][]string
	section := ""
	for _, l := range parseConf(t, file) {
		if l.Name == "[]" {
			if out != nil && section == name {
				break
			}
			section = l.Section
			if section == name {
				out = map[string][]string{}
			}
			continue
		}
		if out != nil && section == name {
			out[l.Name] = append(out[l.Name], l.Value)
		}
	}
	return out
}

// TestTLSTransportSpeaksTLS12AndVerifiesServers checks #58 and #59: the
// TLS transport names TLS 1.2 (pjproject's default is TLS 1.0 only),
// checks the certificate of every server it connects to, and always has a
// list of certificate authorities.
func TestTLSTransportSpeaksTLS12AndVerifiesServers(t *testing.T) {
	for _, tc := range []struct {
		name, caFile, want string
	}{
		{"system list", "", DefaultCAFile},
		{"own list", "/etc/neopbx/tls/ca.pem", "/etc/neopbx/tls/ca.pem"},
	} {
		t.Run(tc.name, func(t *testing.T) {
			files := renderSample(t, func(c *Config) { c.System.TLSCAFile = tc.caFile })
			o := sectionOptions(t, files[FilePJSIPTransport], TransportName(TransportTLS))
			if o == nil {
				t.Fatal("no TLS transport")
			}
			for opt, want := range map[string]string{
				"method":        "tlsv1_2",
				"verify_server": "yes",
				"ca_list_file":  tc.want,
			} {
				if v := o[opt]; len(v) != 1 || v[0] != want {
					t.Errorf("%s = %v, want %s", opt, v, want)
				}
			}
		})
	}
}

// fieldErrors returns the fields Validate complains about.
func fieldErrors(t *testing.T, cfg Config) map[string]string {
	t.Helper()
	out := map[string]string{}
	err := Validate(cfg)
	if err == nil {
		return out
	}
	ve, ok := err.(ValidationError)
	if !ok {
		t.Fatalf("got %v, want a ValidationError", err)
	}
	for _, e := range ve {
		out[e.Field] = e.Problem
	}
	return out
}

// TestHTTPServerStaysOnLoopback checks #62: ARI's HTTP server binds to a
// loopback address, or to a private one only when that is asked for.
func TestHTTPServerStaysOnLoopback(t *testing.T) {
	for _, tc := range []struct {
		addr    string
		private bool
		ok      bool
	}{
		{"127.0.0.1", false, true},
		{"127.0.0.2", false, true},
		{"::1", false, true},
		{"0.0.0.0", false, false},
		{"::", false, false},
		{"203.0.113.10", false, false},
		{"192.168.1.10", false, false},
		{"::ffff:127.0.0.1", false, true},
		{"192.168.1.10", true, true},
		{"10.0.0.5", true, true},
		{"fd00::5", true, true},
		{"0.0.0.0", true, false},
		{"::", true, false},
		{"203.0.113.10", true, false},
		{"169.254.1.1", true, false},
	} {
		cfg := sampleConfig()
		cfg.System.HTTP.Address = tc.addr
		cfg.System.HTTP.AllowPrivateAddress = tc.private
		_, refused := fieldErrors(t, cfg)["system.http.address"]
		if refused == tc.ok {
			t.Errorf("address %s, private allowed %v: refused %v", tc.addr, tc.private, refused)
		}
	}
}

// TestTrunkSourcesNameOneProvider checks #63: a trunk's host and match
// entries cannot cover the loopback address the web callers come from,
// catch-all or very wide networks, or addresses no provider sends from.
func TestTrunkSourcesNameOneProvider(t *testing.T) {
	refused := []string{
		"127.0.0.1", "127.0.0.0/8", "127.1.2.3", "::1", "0.0.0.0", "::", "0.0.0.0/0", "::/0",
		"10.0.0.0/8", "198.51.0.0/15", "2001:db8::/31", "169.254.10.1", "fe80::1", "224.0.0.1",
		"ff02::1", "255.255.255.255", "::ffff:198.51.100.7", "localhost", "pbx.localhost",
		"LOCALHOST.",
	}
	accepted := []string{
		"198.51.100.7", "198.51.0.0/16", "2001:db8::/32", "2001:db8::7", "sip.example.com",
		"10.1.2.3", "192.168.1.0/24",
	}
	for _, v := range refused {
		for _, where := range []string{"host", "match"} {
			cfg := sampleConfig()
			field := "trunks[0].host"
			if where == "host" {
				if strings.Contains(v, "/") {
					continue // a host is never a network
				}
				cfg.Trunks[0].Host = v
			} else {
				cfg.Trunks[0].Match = []string{v}
				field = "trunks[0].match[0]"
			}
			if _, ok := fieldErrors(t, cfg)[field]; !ok {
				t.Errorf("%s %q was accepted", where, v)
			}
		}
	}
	for _, v := range accepted {
		cfg := sampleConfig()
		cfg.Trunks[0].Match = []string{v}
		if errs := fieldErrors(t, cfg); len(errs) > 0 {
			t.Errorf("match %q was refused: %v", v, errs)
		}
	}
	// A private HTTP address must not be inside a trunk's networks.
	cfg := sampleConfig()
	cfg.System.HTTP.Address, cfg.System.HTTP.AllowPrivateAddress = "192.168.1.10", true
	cfg.Trunks[0].Match = []string{"192.168.0.0/16"}
	if _, ok := fieldErrors(t, cfg)["trunks[0].match[0]"]; !ok {
		t.Error("a trunk network that holds the HTTP server's address was accepted")
	}
}

// TestDevicesAreFoundBeforeTrunks checks the second half of #63: the From
// user is looked at before the address, so a request that names a device is
// challenged even when it comes from a trunk's address.
func TestDevicesAreFoundBeforeTrunks(t *testing.T) {
	o := sectionOptions(t, renderSample(t, nil)[FilePJSIP], "global")
	if v := o["endpoint_identifier_order"]; len(v) != 1 || v[0] != "username,ip" {
		t.Errorf("endpoint_identifier_order = %v", v)
	}
}
