//go:build calls

package provisioning

import (
	"net/http"
	"testing"
)

// TestAGDS3710ProvisionsAndRegisters walks a GDS3710 door station on its
// own URL: its file holds account 1, and the account registers through
// Asterisk and calls, as the bell would.
func TestAGDS3710ProvisionsAndRegisters(t *testing.T) {
	t.Parallel()
	e := startE2E(t)
	ph := e.env.phone("000b82aa3710", "grandstream-gds3710", "a1")
	folder, err := e.env.svc.PhoneURL(e.env.set, ph)
	must(t, err)
	door := e.phone("Grandstream GDS3710 1.0.13.15 00:0B:82:AA:37:10", nil)
	status, body := door.fetch(folder + "cfg000b82aa3710.xml")
	if status != http.StatusOK {
		t.Fatalf("the own file: HTTP %d", status)
	}
	_, p := grandstreamParameters(t, []byte(body))
	if got := one(t, p, "P130"); got != "0" {
		t.Fatalf("transport %s", got)
	}
	alice := e.register(one(t, p, "P35"), one(t, p, "P34"), one(t, p, "P47"))
	e.callBob(alice)
	must(t, alice.Unregister(e.pbx.Context()))
}
