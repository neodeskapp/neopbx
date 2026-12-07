package phonefarm

import (
	"strings"
	"testing"
)

// A local port that served one phone's outgoing connection and comes back
// for another phone's traces the new phone's messages to the new phone
// (#784).
func TestTheTraceFollowsAReusedLocalPort(t *testing.T) {
	carol, dave := &Phone{network: "wss"}, &Phone{network: "wss"}
	// Addresses of the documentation range: no socket of a parallel test
	// has them, so the process-wide table cannot mix them up
	registerTrace("192.0.2.1:5061", carol)
	registerTrace("192.0.2.2:5061", dave)
	t.Cleanup(func() { unregisterTrace(carol); unregisterTrace(dave) })
	invite := func(from string) []byte {
		return []byte("INVITE sip:x@192.0.2.9 SIP/2.0\r\nVia: SIP/2.0/WSS " + from + ";branch=z9hG4bK.1\r\n\r\n")
	}
	farmTracer{}.SIPTraceWrite("wss", "192.0.2.7:40000", "192.0.2.9:5061", invite("192.0.2.1:5061"))
	farmTracer{}.SIPTraceRead("wss", "192.0.2.7:40000", "192.0.2.9:5061", []byte("SIP/2.0 100 Trying\r\n\r\n"))
	// carol's connection closed; the port comes back for dave's
	farmTracer{}.SIPTraceWrite("wss", "192.0.2.7:40000", "192.0.2.9:5061", invite("192.0.2.2:5061"))
	farmTracer{}.SIPTraceRead("wss", "192.0.2.7:40000", "192.0.2.9:5061", []byte("SIP/2.0 180 Ringing\r\n\r\n"))
	if got := dave.Log(); !strings.Contains(got, "Via: SIP/2.0/WSS 192.0.2.2:5061") || !strings.Contains(got, "180 Ringing") {
		t.Errorf("dave's log misses his messages:\n%s", got)
	}
	if got := carol.Log(); strings.Contains(got, "192.0.2.2:5061") || strings.Contains(got, "180 Ringing") {
		t.Errorf("carol's log has dave's messages:\n%s", got)
	}
}
