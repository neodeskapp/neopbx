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
