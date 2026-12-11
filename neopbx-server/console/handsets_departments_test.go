package console

import (
	"strings"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/provisioning"
)

// TestAHandsetThatLeavesItsBaseGetsANewPassword (#1120): the base holds
// the SIP password of every handset until it fetches again, so the device
// that leaves a handset (removed, or replaced by another device) gets a
// new password at the moment of the change, and only the base is told.
func TestAHandsetThatLeavesItsBaseGetsANewPassword(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		n := &notified{}
		s := newServerWith(t, db, nil, func(o *Options) { o.PhoneNotifier = n })
		owner := s.setup()
		head := defaultDepartment(t, owner)
		baseDev, _ := storeDevice(t, owner, head, "201")
		h2, pass2 := storeDevice(t, owner, head, "202")
		h3, pass3 := storeDevice(t, owner, head, "203")
		desk, pass4 := storeDevice(t, owner, head, "204")
		owner.stepUp(ownerPassword)
		base := owner.do("POST", "/api/phones", map[string]any{"mac": "00005e005302", "model": "grandstream-dp752", "device_id": baseDev}).want(t, 201, "base").data()["id"].(string)
		owner.do("POST", "/api/phones", map[string]any{"mac": "00005e005304", "model": "grandstream-grp2602", "device_id": desk}).want(t, 201, "desk phone")
		owner.do("PUT", "/api/phones/"+base+"/handsets/2", map[string]any{"device_id": h2}).want(t, 200, "handset 2")
		owner.do("PUT", "/api/phones/"+base+"/handsets/3", map[string]any{"device_id": h3}).want(t, 200, "handset 3")
		password := func(dev string) string {
			t.Helper()
			return owner.do("POST", "/api/devices/"+dev+"/password/reveal", nil).want(t, 200, "reveal "+dev).data()["sip_password"].(string)
		}
		user := func(dev string) string {
			t.Helper()
			return owner.do("GET", "/api/devices/"+dev+"/sip", nil).want(t, 200, "sip "+dev).data()["sip_username"].(string)
		}
		if password(h2) != pass2 || password(h3) != pass3 {
			t.Fatal("a handset's password changed when it was set")
		}
		n.take()

		owner.do("DELETE", "/api/phones/"+base+"/handsets/2", nil).want(t, 200, "remove handset 2")
		if password(h2) == pass2 {
			t.Error("the removed handset's device keeps the password the base holds")
		}
		if got := n.take(); len(got) != 1 || got[0] != provisioning.NotifyCheckSync+" "+user(baseDev) {
			t.Errorf("NOTIFYs after the removal: %v", got)
		}

		// Another device on handset 3: the old one gets a new password, the
		// new one keeps its own
		h5, pass5 := storeDevice(t, owner, head, "205")
		owner.stepUp(ownerPassword)
		owner.do("PUT", "/api/phones/"+base+"/handsets/3", map[string]any{"device_id": h5}).want(t, 200, "handset 3 replaced")
		if password(h3) == pass3 {
			t.Error("the replaced handset's device keeps the password the base holds")
		}
		if password(h5) != pass5 || password(desk) != pass4 {
			t.Error("a device that stays on a phone got a new password")
		}
		if got := n.take(); len(got) != 1 || got[0] != provisioning.NotifyCheckSync+" "+user(baseDev) {
			t.Errorf("NOTIFYs after the replacement: %v", got)
		}
		var audits int
		if err := db.QueryRow(t.Context(), `SELECT COUNT(*) FROM audit_log WHERE action = 'device.password_regenerated' AND details LIKE '%handset_left%'`).Scan(&audits); err != nil {
			t.Fatal(err)
		}
		if audits != 2 {
			t.Errorf("%d audit lines for the new passwords, want 2", audits)
		}
	})
}

// TestAHandsetsExtensionMovesToAnotherDepartment (#1118, #1121): two
// departments, and the same as two companies. The extension of handset 2
// moves from Sales to Support: the base's manager no longer sees it or
// its login, the other side never sees the base, and its device is free
// for a Support phone at once.
func TestAHandsetsExtensionMovesToAnotherDepartment(t *testing.T) {
	for _, companies := range []bool{false, true} {
		name := "departments"
		if companies {
			name = "companies"
		}
		t.Run(name, func(t *testing.T) {
			eachDB(t, func(t *testing.T, db *store.DB) {
				s := newServerWith(t, db, nil, nil)
				owner := s.setup()
				sales := s.department(owner, "Sales")
				support := s.department(owner, "Support")
				if companies {
					owner.do("PATCH", "/api/departments/"+sales, map[string]any{"number_range_start": "200", "number_range_end": "299"}).want(t, 200, "sales range")
					owner.do("PATCH", "/api/departments/"+support, map[string]any{"number_range_start": "300", "number_range_end": "399"}).want(t, 200, "support range")
					owner.stepUp(ownerPassword)
					owner.do("PATCH", "/api/settings/accounts", map[string]any{"multi_company": true}).want(t, 200, "multi-company on")
				}
				s.addUser(owner, "mia", sales, "manager")
				s.addUser(owner, "sam", support, "manager")
				baseDev, _ := storeDevice(t, owner, sales, "201")
				h2, pass2 := storeDevice(t, owner, sales, "202")
				h3, pass3 := storeDevice(t, owner, sales, "203")
				owner.stepUp(ownerPassword)
				owner.do("PATCH", "/api/provisioning/settings", map[string]any{"base_url": "https://pbx.example"}).want(t, 200, "settings")
				mia := s.login("mia", "mia-password", "192.0.2.61")
				mia.stepUp("mia-password")
				base := mia.do("POST", "/api/phones", map[string]any{"mac": "00005e005302", "model": "grandstream-dp752", "device_id": baseDev}).want(t, 201, "base").data()["id"].(string)
				mia.do("PUT", "/api/phones/"+base+"/handsets/2", map[string]any{"device_id": h2}).want(t, 200, "handset 2")
				mia.do("PUT", "/api/phones/"+base+"/handsets/3", map[string]any{"device_id": h3}).want(t, 200, "handset 3")
				// The by-hand logins name the handsets' devices, without a
				// password (decision P91)
				has := func(raw []byte, dev string) bool { return strings.Contains(string(raw), `"device_id":"`+dev+`"`) }
				if a := mia.do("GET", "/api/phones/"+base+"/provisioning", nil).want(t, 200, "logins"); !has(a.raw, h2) || !has(a.raw, h3) ||
					strings.Contains(string(a.raw), pass2) || strings.Contains(string(a.raw), pass3) {
					t.Fatalf("the by-hand logins: %s", a.raw)
				}

				ext := owner.do("GET", "/api/devices/"+h2, nil).want(t, 200, "device 2").data()["extension_id"].(string)
				owner.do("PATCH", "/api/extensions/"+ext, map[string]any{"department_id": support, "number": "302"}).want(t, 200, "move 202 to Support")

				got := mia.do("GET", "/api/phones/"+base, nil).want(t, 200, "the base after the move")
				hs := got.data()["handsets"].([]any)
				if len(hs) != 1 || hs[0].(map[string]any)["slot"] != float64(3) {
					t.Errorf("handsets after the move: %s", got.raw)
				}
				mia.stepUp("mia-password")
				prov := mia.do("GET", "/api/phones/"+base+"/provisioning", nil).want(t, 200, "logins after the move")
				if has(prov.raw, h2) || strings.Contains(string(prov.raw), `"302"`) || !has(prov.raw, h3) {
					t.Errorf("the by-hand logins after the move: %s", prov.raw)
				}
				if a := mia.do("GET", "/api/devices/"+h2, nil); a.status != 404 {
					t.Errorf("Sales sees the moved device: %d", a.status)
				}

				sam := s.login("sam", "sam-password", "192.0.2.62")
				sam.stepUp("sam-password")
				for _, path := range []string{"/api/phones/" + base, "/api/phones/" + base + "/provisioning", "/api/phones/" + base + "/config"} {
					if a := sam.do("GET", path, nil); a.status != 404 || strings.Contains(string(a.raw), pass3) {
						t.Errorf("Support reads %s: %d %s", path, a.status, a.raw)
					}
				}
				if a := sam.do("DELETE", "/api/phones/"+base+"/handsets/3", nil); a.status != 404 {
					t.Errorf("Support removes a Sales handset: %d %s", a.status, a.raw)
				}
				if items := sam.do("GET", "/api/phones", nil).want(t, 200, "Support's phones").items(); len(items) != 0 {
					t.Errorf("Support lists phones: %v", items)
				}
				sam.do("POST", "/api/phones", map[string]any{"mac": "00005e005306", "model": "grandstream-grp2602", "device_id": h2}).want(t, 201, "the moved device on a Support phone")
			})
		})
	}
}
