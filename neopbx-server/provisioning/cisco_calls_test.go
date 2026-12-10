//go:build calls

package provisioning

import (
	"net/http"
	"strings"
	"testing"
)

// TestACiscoATAProvisionsAndRegisters: an ATA 192 with its own URL typed
// into Profile_Rule fetches its profile, the file named for its MAC
// address; port 1 registers through Asterisk and calls.
func TestACiscoATAProvisionsAndRegisters(t *testing.T) {
	t.Parallel()
	e := startE2E(t)
	mac := macFor("cisco")
	ph := e.env.phone(mac, "cisco-ata192", "a1")
	url, err := e.env.svc.PhoneURL(e.env.set, ph)
	must(t, err)
	ata := e.phone("Cisco/ATA192-MPP-11-1-0MPP-16(FCH2118DGQP)", nil)
	// The adapter expands $MA to its MAC address in lower case
	status, body := ata.fetch(strings.ReplaceAll(url, "$MA", mac))
	if status != http.StatusOK {
		t.Fatalf("the profile: HTTP %d", status)
	}
	s, _ := ciscoParameters(t, []byte(body))
	if one(t, s, "SIP_Transport_1_") != "UDP" {
		t.Fatalf("transport %s", one(t, s, "SIP_Transport_1_"))
	}
	alice := e.register(one(t, s, "User_ID_1_"), one(t, s, "Password_1_"), one(t, s, "Proxy_1_"))
	e.callBob(alice)
	must(t, alice.Unregister(e.pbx.Context()))
}
