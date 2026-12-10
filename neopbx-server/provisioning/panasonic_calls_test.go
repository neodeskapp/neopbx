//go:build calls

package provisioning

import (
	"net"
	"net/http"
	"strings"
	"testing"
)

// TestAPanasonicPhoneProvisionsAndRegisters walks a KX-HDV230 on the MAC
// path (DHCP options 66 and 67 {MODEL}.cfg): the pre-provisioning file
// with its Standard File URL, then its own file, registration and a call
// with what line 1 holds.
func TestAPanasonicPhoneProvisionsAndRegisters(t *testing.T) {
	t.Parallel()
	e := startE2E(t)
	mac := macFor("panasonic")
	e.env.phone(mac, "panasonic-hdv230", "a1")
	base, err := e.env.svc.MACURL(e.env.set)
	must(t, err)
	hdv := e.phone(strings.Replace(panasonicTestAgent, "00005e0053e5", mac, 1), nil)
	code, body := hdv.fetch(base + "KX-HDV230.cfg")
	if code != http.StatusOK {
		t.Fatalf("the pre-provisioning file: %d", code)
	}
	pre, _ := panasonicParameters(t, []byte(body))
	own := strings.ReplaceAll(one(t, pre, "CFG_STANDARD_FILE_PATH"), "{mac}", mac)
	code, body = hdv.fetch(own)
	if code != http.StatusOK {
		t.Fatalf("the phone's own file: %d", code)
	}
	p, _ := panasonicParameters(t, []byte(body))
	if got := one(t, p, "SIP_TRANSPORT_1"); got != "0" {
		t.Fatalf("transport %s", got)
	}
	alice := e.register(one(t, p, "SIP_AUTHID_1"), one(t, p, "SIP_PASS_1"), net.JoinHostPort(one(t, p, "SIP_RGSTR_ADDR_1"), one(t, p, "SIP_RGSTR_PORT_1")))
	e.callBob(alice)
	must(t, alice.Unregister(e.pbx.Context()))
}
