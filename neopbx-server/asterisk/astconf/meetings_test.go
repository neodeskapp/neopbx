package astconf

import (
	"strings"
	"testing"
)

func TestTheMeetingsEndpointDialsLiveKitSIPAndTakesNothingIn(t *testing.T) {
	off := string(renderMeetings(Config{}).b.String())
	if strings.Contains(off, "type = endpoint") {
		t.Fatalf("an endpoint without meetings:\n%s", off)
	}
	out := string(renderMeetings(Config{Meetings: &MeetingsSFU{Host: "127.0.0.1", Port: 5070}}).b.String())
	for _, want := range []string{"[" + MeetingsEndpoint + "]", "type = endpoint", "contact = sip:127.0.0.1:5070", "context = " + MeetingsContext} {
		if !strings.Contains(out, want) {
			t.Errorf("missing %q in\n%s", want, out)
		}
	}
	// Without an identify section or credentials nothing LiveKit SIP
	// sends can match the endpoint.
	for _, never := range []string{"type = identify", "auth", "match"} {
		if strings.Contains(out, never) {
			t.Errorf("%q in\n%s", never, out)
		}
	}
	pjsip := string(renderPJSIP(Config{}).b.String())
	if !strings.Contains(pjsip, "#include "+FilePJSIPMeetings) {
		t.Errorf("pjsip.conf does not include the meetings file:\n%s", pjsip)
	}
}
