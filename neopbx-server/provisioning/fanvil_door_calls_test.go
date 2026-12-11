//go:build calls

package provisioning

import (
	"net"
	"net/http"
	"testing"
)

// TestAFanvilDoorStationProvisionsAndRegisters walks an i64 door station:
// its own file holds account 1, which registers through Asterisk and
// calls, as its call button would.
func TestAFanvilDoorStationProvisionsAndRegisters(t *testing.T) {
	t.Parallel()
	e := startE2E(t)
	ph := e.env.phone(macFor("fanvil"), "fanvil-i64", "a1")
	folder, err := e.env.svc.PhoneURL(e.env.set, ph)
	must(t, err)
	door := e.phone("Fanvil i64 2.12.56 00:00:5E:00:53:01", nil)
	status, body := door.fetch(folder + ph.MAC + ".cfg")
	if status != http.StatusOK {
		t.Fatalf("the own file: HTTP %d", status)
	}
	p := fanvilParameters(t, []byte(body))
	alice := e.register(one(t, p, "SIP1 Register User"), one(t, p, "SIP1 Register Pswd"),
		net.JoinHostPort(one(t, p, "SIP1 Register Addr"), one(t, p, "SIP1 Register Port")))
	e.callBob(alice)
	must(t, alice.Unregister(e.pbx.Context()))
}
