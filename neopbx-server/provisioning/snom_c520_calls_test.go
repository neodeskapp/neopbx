//go:build calls

package provisioning

import (
	"net"
	"net/http"
	"testing"
)

// TestASnomC520ProvisionsAndRegisters walks a C520 on the MAC path:
// C520-WiMi_<MAC>.cfg names its own file, which holds account 1; the
// account registers through Asterisk and calls.
func TestASnomC520ProvisionsAndRegisters(t *testing.T) {
	t.Parallel()
	e := startE2E(t)
	e.env.phone("000413aabb52", "snom-c520", "a1")
	base, err := e.env.svc.MACURL(e.env.set)
	must(t, err)
	c520 := e.phone("snomC520/1.1.6.10 (MAC=000413AABB52)", nil)
	status, body := c520.fetch(base + "C520-WiMi_000413AABB52.cfg")
	if status != http.StatusOK {
		t.Fatalf("the MAC file: HTTP %d", status)
	}
	status, body = c520.fetch(one(t, vtechValues(t, []byte(body)), "provisioning.server_address"))
	if status != http.StatusOK {
		t.Fatalf("the own file: HTTP %d", status)
	}
	s := vtechValues(t, []byte(body))
	registrar := net.JoinHostPort(one(t, s, "sip_account.1.primary_registration_server_address"), one(t, s, "sip_account.1.primary_registration_server_port"))
	alice := e.register(one(t, s, "sip_account.1.user_id"), one(t, s, "sip_account.1.authentication_access_password"), registrar)
	e.callBob(alice)
	must(t, alice.Unregister(e.pbx.Context()))
}
