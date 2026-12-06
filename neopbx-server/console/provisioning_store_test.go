package console

import (
	"context"
	"errors"
	"strings"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/provisioning"
)

// storeDevice makes an extension with a desk phone device through the API
// and returns the device's id and SIP password.
func storeDevice(t *testing.T, owner *client, dept, number string) (string, string) {
	t.Helper()
	owner.stepUp(ownerPassword) // adding a device hands out a SIP login (#372)
	ext := owner.do("POST", "/api/extensions", map[string]any{"number": number, "name": "Lena Hartmann", "department_id": dept}).want(t, 201, "extension").data()
	dev := owner.do("POST", "/api/devices", map[string]any{"extension_id": ext["id"], "name": "Desk phone", "kind": "desk_phone"}).want(t, 201, "device").data()
	return dev["id"].(string), dev["sip_password"].(string)
}

func TestAPhoneInTheDatabaseGetsItsDevicesPasswordAndSurvivesARestart(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServerWith(t, db, nil, nil)
		owner := s.setup()
		head := defaultDepartment(t, owner)
		devID, password := storeDevice(t, owner, head, "201")
		owner.stepUp(ownerPassword)
		owner.do("PATCH", "/api/provisioning/settings", map[string]any{"base_url": "https://pbx.example"}).want(t, 200, "settings")
		id := owner.do("POST", "/api/phones", map[string]any{"mac": "00:15:65:AA:BB:01", "model": "yealink-t54w", "device_id": devID}).
			want(t, 201, "create").data()["id"].(string)
		url := owner.do("GET", "/api/phones/"+id+"/provisioning", nil).want(t, 200, "provisioning").data()["url"].(string)

		// A second server on the same database knows the phone
		again := newServerWith(t, db, nil, nil)
		phone := again.client("198.51.100.20")
		phone.https = true
		phone.headers["User-Agent"] = "Yealink SIP-T54W 96.86.0.100 00:15:65:aa:bb:01"
		file := phone.send("GET", strings.TrimPrefix(url, "https://pbx.example")+"001565aabb01.cfg", nil, "")
		if file.status != 200 || !strings.Contains(string(file.raw), "account.1.password = "+password) ||
			!strings.Contains(string(file.raw), "account.1.user_name = dev-"+devID) || !strings.Contains(string(file.raw), "account.1.display_name = Lena Hartmann") {
			t.Fatalf("the phone's file from the database: %d %s", file.status, file.raw)
		}
		list := owner.do("GET", "/api/phones", nil).want(t, 200, "list")
		item := list.items()[0].(map[string]any)
		if item["last_fetch"] == nil || item["department_id"] != head {
			t.Errorf("the list after the fetch: %s", list.raw)
		}
		log := owner.do("GET", "/api/provisioning/fetches", nil).want(t, 200, "fetches").items()
		if len(log) != 1 || log[0].(map[string]any)["reason"] != "config" {
			t.Errorf("the fetch log: %v", log)
		}
	})
}

func TestTheRedirectServiceFollowsANewURLAMoveAndADelete(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		fake := provisioning.NewFakeRedirector()
		s := newServerWith(t, db, nil, func(o *Options) {
			o.PhoneRedirector = func(context.Context, string) (provisioning.Redirector, error) { return fake, nil }
		})
		owner := s.setup()
		head := defaultDepartment(t, owner)
		dev1, _ := storeDevice(t, owner, head, "201")
		dev2, _ := storeDevice(t, owner, head, "202")
		owner.stepUp(ownerPassword)
		owner.do("PATCH", "/api/provisioning/settings", map[string]any{"base_url": "https://pbx.example"}).want(t, 200, "settings")
		id := owner.do("POST", "/api/phones", map[string]any{"mac": "001565aabb01", "model": "yealink-t54w", "device_id": dev1}).
			want(t, 201, "create").data()["id"].(string)
		owner.do("POST", "/api/phones/"+id+"/redirect", nil).want(t, 200, "redirect")
		first := fake.URL("001565aabb01")
		if first == "" {
			t.Fatal("the service got no URL")
		}

		rotated := owner.do("POST", "/api/phones/"+id+"/provisioning/rotate", nil).want(t, 200, "rotate").data()
		if fake.URL("001565aabb01") != rotated["url"] || rotated["url"] == first || rotated["redirect_error"] != nil {
			t.Fatalf("after the rotation the service has %q, the phone %v", fake.URL("001565aabb01"), rotated)
		}
		owner.do("PATCH", "/api/phones/"+id, map[string]any{"device_id": dev2}).want(t, 200, "move")
		moved := owner.do("GET", "/api/phones/"+id+"/provisioning", nil).want(t, 200, "provisioning").data()["url"]
		if fake.URL("001565aabb01") != moved || moved == rotated["url"] {
			t.Fatalf("after the move the service has %q, the phone %v", fake.URL("001565aabb01"), moved)
		}
		owner.do("PATCH", "/api/phones/"+id, map[string]any{"mac": "001565aabb09"}).want(t, 200, "new MAC")
		if fake.URL("001565aabb01") != "" || fake.URL("001565aabb09") == "" {
			t.Fatalf("after a new MAC: %v", fake.Assigned)
		}
		// A rotation while the service fails stands, and says so
		fake.Fail = errors.New("service down")
		r := owner.do("POST", "/api/phones/"+id+"/provisioning/rotate", nil).want(t, 200, "rotate while down").data()
		if r["redirect_error"] != "redirect_failed" {
			t.Errorf("the rotation's answer: %v", r)
		}
		// A delete while the service fails is refused, unless asked to keep it
		if a := owner.do("DELETE", "/api/phones/"+id, nil); a.status != 502 || a.code() != "redirect_failed" {
			t.Fatalf("delete while the service fails: %d %s", a.status, a.raw)
		}
		fake.Fail = nil
		owner.do("DELETE", "/api/phones/"+id, nil).want(t, 200, "delete")
		if len(fake.Assigned) != 0 {
			t.Errorf("the deleted phone stays at the service: %v", fake.Assigned)
		}
		var actions []string
		rows, err := db.Query(context.Background(), `SELECT action FROM audit_log WHERE action LIKE 'phone.redirect%' ORDER BY id`)
		if err != nil {
			t.Fatal(err)
		}
		for rows.Next() {
			var a string
			_ = rows.Scan(&a)
			actions = append(actions, a)
		}
		rows.Close()
		want := "phone.redirect_set phone.redirect_set phone.redirect_set phone.redirect_removed phone.redirect_set phone.redirect_failed phone.redirect_removed"
		if strings.Join(actions, " ") != want {
			t.Errorf("audit:\n got %s\nwant %s", strings.Join(actions, " "), want)
		}
	})
}

func TestPhonesGetThePhonesPortOnThePublicHostUntilAnAddressIsSet(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServerWith(t, db, map[string]string{"NEOPBX_PROVISIONING_PORT": "3377", "NEOPBX_PUBLIC_HOST": "pbx.example.com"}, nil)
		owner := s.setup()
		head := defaultDepartment(t, owner)
		dev, _ := storeDevice(t, owner, head, "201")
		set := owner.do("GET", "/api/provisioning/settings", nil).want(t, 200, "settings").data()
		if set["default_base_url"] != "https://pbx.example.com:3377" || set["base_url"] != "" || set["mac_url"] != "https://pbx.example.com:3377/provisioning/mac/" {
			t.Fatalf("settings: %v", set)
		}
		id := owner.do("POST", "/api/phones", map[string]any{"mac": "000413aabb01", "model": "snom-d385", "device_id": dev}).want(t, 201, "create").data()["id"].(string)
		owner.stepUp(ownerPassword)
		url := owner.do("GET", "/api/phones/"+id+"/provisioning", nil).want(t, 200, "provisioning").data()["url"].(string)
		if !strings.HasPrefix(url, "https://pbx.example.com:3377/provisioning/"+id+"/") {
			t.Fatalf("the phone's URL: %s", url)
		}
		owner.do("PATCH", "/api/provisioning/settings", map[string]any{"base_url": "https://phones.example.com"}).want(t, 200, "settings")
		url = owner.do("GET", "/api/phones/"+id+"/provisioning", nil).want(t, 200, "provisioning").data()["url"].(string)
		if !strings.HasPrefix(url, "https://phones.example.com/provisioning/") {
			t.Fatalf("the phone's URL after an address was set: %s", url)
		}
	})
}
