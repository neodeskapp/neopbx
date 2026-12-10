//go:build calls

package provisioning

import (
	"context"
	"encoding/xml"
	"net/http"
	"testing"
)

// TestASnomDECTBaseGivesEachHandsetItsOwnLogin walks a Snom M900 with
// handset 7 on Carol's device: snomM900-<MAC>.htm on the MAC path sends it
// to its own file, which binds account 1 to handset 1 and account 7 to
// handset 7; each login registers through Asterisk and handset 7 calls.
func TestASnomDECTBaseGivesEachHandsetItsOwnLogin(t *testing.T) {
	t.Parallel()
	e := startE2E(t)
	ph := e.env.phone("000413aabb07", "snom-m900", "a1")
	ph.Handsets = []Handset{{Slot: 7, DeviceID: "c1"}}
	must(t, e.env.store.UpdatePhone(context.Background(), ph))
	base := e.phone("Mozilla/69.0 (compatible; Snom M900 4.50.0005 000413AABB07)", nil)
	macURL, err := e.env.svc.MACURL(e.env.set)
	must(t, err)
	status, body := base.fetch(macURL + "snomM900-000413AABB07.htm")
	if status != http.StatusOK {
		t.Fatalf("the bootstrap: HTTP %d", status)
	}
	var files struct {
		Files []struct {
			URL string `xml:"url,attr"`
		} `xml:"file"`
	}
	if err := xml.Unmarshal([]byte(body), &files); err != nil || len(files.Files) != 1 {
		t.Fatalf("the bootstrap lists no file: %v\n%s", err, body)
	}
	status, body = base.fetch(files.Files[0].URL)
	if status != http.StatusOK {
		t.Fatalf("the base's own file: HTTP %d", status)
	}
	s := snomDECTValues(t, []byte(body))
	if one(t, s, "subscr_sip_hs_idx/7") != "7" || one(t, s, "user_active/2") != "off" {
		t.Fatalf("handset accounts: %v", s)
	}
	if one(t, s, "user_name/7") != "dev-c1" {
		t.Fatalf("handset 7's login is %s", one(t, s, "user_name/7"))
	}
	registrar := one(t, s, "user_outbound/1")
	alice := e.register(one(t, s, "user_name/1"), one(t, s, "user_pass/1"), registrar)
	carol := e.register(one(t, s, "user_name/7"), one(t, s, "user_pass/7"), registrar)
	e.callBob(carol)
	must(t, carol.Unregister(e.pbx.Context()))
	must(t, alice.Unregister(e.pbx.Context()))
}
