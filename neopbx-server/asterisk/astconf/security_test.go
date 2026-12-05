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
