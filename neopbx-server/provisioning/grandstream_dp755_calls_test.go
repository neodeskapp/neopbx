//go:build calls

package provisioning

import (
	"context"
	"net/http"
	"testing"
)

// TestADP755GivesEachHandsetItsOwnLogin walks a Grandstream DP755 with
// handset 4 on Carol's device: the base's file binds account 1 to handset
// 1 and account 2 to handset 4, and each login registers through Asterisk
// and calls.
func TestADP755GivesEachHandsetItsOwnLogin(t *testing.T) {
	t.Parallel()
	e := startE2E(t)
	ph := e.env.phone("00005e005355", "grandstream-dp755", "a1")
	ph.Handsets = []Handset{{Slot: 4, DeviceID: "c1"}}
	must(t, e.env.store.UpdatePhone(context.Background(), ph))
	folder, err := e.env.svc.PhoneURL(e.env.set, ph)
	must(t, err)
	base := e.phone("Grandstream DP755 1.0.3.27 00:00:5E:00:53:55", nil)
	status, body := base.fetch(folder + "cfg00005e005355.xml")
	if status != http.StatusOK {
		t.Fatalf("the base's file: HTTP %d", status)
	}
	_, p := grandstreamParameters(t, []byte(body))
	if one(t, p, "P27080") != "1" || one(t, p, "P27081") != "4" || one(t, p, "P31721") != "0" || one(t, p, "P31761") != "1" {
		t.Fatalf("account assignment: %s %s %s %s", one(t, p, "P27080"), one(t, p, "P27081"), one(t, p, "P31721"), one(t, p, "P31761"))
	}
	if one(t, p, "P404") != "dev-c1" {
		t.Fatalf("handset 4's login is %s", one(t, p, "P404"))
	}
	alice := e.register(one(t, p, "P35"), one(t, p, "P34"), one(t, p, "P47"))
	carol := e.register(one(t, p, "P404"), one(t, p, "P406"), one(t, p, "P402"))
	e.callBob(carol)
	must(t, carol.Unregister(e.pbx.Context()))
	must(t, alice.Unregister(e.pbx.Context()))
}
