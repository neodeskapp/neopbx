//go:build calls

package provisioning

import (
	"net"
	"net/http"
	"testing"
)

// TestASnomC620ProvisionsAndRegisters walks a C620 on the MAC path:
// C620_<MAC>.cfg names its own file, which holds account 1; the account
// registers through Asterisk and calls.
func TestASnomC620ProvisionsAndRegisters(t *testing.T) {
	t.Parallel()
	e := startE2E(t)
	e.env.phone("000413aabb20", "snom-c620", "a1")
	base, err := e.env.svc.MACURL(e.env.set)
	must(t, err)
	c620 := e.phone("snomC620/1.0.5.17 (MAC=000413AABB20)", nil)
	status, body := c620.fetch(base + "C620_000413AABB20.cfg")
	if status != http.StatusOK {
		t.Fatalf("the MAC file: HTTP %d", status)
	}
	status, body = c620.fetch(one(t, vtechValues(t, []byte(body)), "provisioning.server_address"))
	if status != http.StatusOK {
		t.Fatalf("the own file: HTTP %d", status)
	}
	s := vtechValues(t, []byte(body))
	if one(t, s, "sip_account.1.transport_mode") != "udp" {
		t.Fatalf("transport %s", one(t, s, "sip_account.1.transport_mode"))
	}
	registrar := net.JoinHostPort(one(t, s, "sip_account.1.primary_registration_server_address"), one(t, s, "sip_account.1.primary_registration_server_port"))
	alice := e.register(one(t, s, "sip_account.1.user_id"), one(t, s, "sip_account.1.authentication_access_password"), registrar)
	e.callBob(alice)
	must(t, alice.Unregister(e.pbx.Context()))
}
