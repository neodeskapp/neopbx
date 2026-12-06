package console

import (
	"strings"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// A phone never uses a web caller or app device (#468).
func TestAPhoneRefusesAWebOrAppDevice(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServerWith(t, db, nil, nil)
		owner := s.setup()
		head := defaultDepartment(t, owner)
		desk, _ := storeDevice(t, owner, head, "201")
		ext := owner.do("GET", "/api/devices/"+desk, nil).want(t, 200, "device").data()["extension_id"]
		for _, kind := range []string{"web", "app"} {
			dev := owner.do("POST", "/api/devices", map[string]any{"extension_id": ext, "name": "Browser " + kind, "kind": kind}).want(t, 201, kind).data()
			if a := owner.do("POST", "/api/phones", map[string]any{"mac": "001565aabb10", "model": "yealink-t54w", "device_id": dev["id"]}); a.status != 400 || a.code() != "device_kind" {
				t.Errorf("a phone on a %s device: %d %s", kind, a.status, a.raw)
			}
		}
		id := owner.do("POST", "/api/phones", map[string]any{"mac": "001565aabb10", "model": "yealink-t54w", "device_id": desk}).
			want(t, 201, "a phone on the desk phone device").data()["id"].(string)
		web := owner.do("POST", "/api/devices", map[string]any{"extension_id": ext, "name": "Laptop", "kind": "web"}).want(t, 201, "web").data()["id"]
		if a := owner.do("PATCH", "/api/phones/"+id, map[string]any{"device_id": web}); a.status != 400 || a.code() != "device_kind" {
			t.Errorf("moving a phone to a web device: %d %s", a.status, a.raw)
		}
	})
}

// A phone can bring its own new desk phone device in one request, and a
// refused phone leaves no device behind (#469). Its SIP password goes to
// the phone only, so no step-up is asked.
func TestANewPhoneMakesItsDeviceAndLeavesNoneWhenRefused(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServerWith(t, db, nil, nil)
		owner := s.setup()
		sales := s.department(owner, "Sales")
		support := s.department(owner, "Support")
		s.addUser(owner, "mia", sales, "manager")
		own := owner.do("POST", "/api/extensions", map[string]any{"number": "201", "name": "Lena Hartmann", "department_id": sales}).want(t, 201, "own").data()["id"]
		other := owner.do("POST", "/api/extensions", map[string]any{"number": "202", "name": "Jonas Weber", "department_id": support}).want(t, 201, "other").data()["id"]
		mia := s.login("mia", "mia-password", "192.0.2.61")
		devices := func(ext any) int {
			return len(owner.do("GET", "/api/devices?extension_id="+ext.(string), nil).want(t, 200, "devices").items())
		}

		made := mia.do("POST", "/api/phones", map[string]any{"mac": "001565aabb20", "model": "yealink-t54w",
			"new_device": map[string]any{"extension_id": own, "name": "Front desk"}}).want(t, 201, "a phone with a new device").data()
		dev := owner.do("GET", "/api/devices/"+made["device_id"].(string), nil).want(t, 200, "the new device").data()
		if dev["kind"] != "desk_phone" || dev["name"] != "Front desk" || dev["extension_id"] != own || made["department_id"] != sales {
			t.Fatalf("device %v, phone %v", dev, made)
		}
		if _, ok := made["sip_password"]; ok {
			t.Error("the answer holds a SIP password")
		}
		// The same MAC again: refused, and the device made for it is gone.
		if a := mia.do("POST", "/api/phones", map[string]any{"mac": "00:15:65:AA:BB:20", "model": "yealink-t54w",
			"new_device": map[string]any{"extension_id": own}}); a.status != 409 || a.code() != "mac_taken" {
			t.Fatalf("the same MAC twice: %d %s", a.status, a.raw)
		}
		if n := devices(own); n != 1 {
			t.Fatalf("%d devices after the refused phone, want 1", n)
		}
		// Another department's extension, and both kinds of device at once.
		if a := mia.do("POST", "/api/phones", map[string]any{"mac": "001565aabb21", "model": "yealink-t54w",
			"new_device": map[string]any{"extension_id": other}}); a.status != 400 || a.code() != "device_not_found" {
			t.Errorf("a device on another department's extension: %d %s", a.status, a.raw)
		}
		if a := mia.do("POST", "/api/phones", map[string]any{"mac": "001565aabb21", "model": "yealink-t54w", "device_id": made["device_id"],
			"new_device": map[string]any{"extension_id": own}}); a.status != 400 || a.code() != "device_choice" {
			t.Errorf("a device and a new device: %d %s", a.status, a.raw)
		}
		for _, bad := range []string{"", "x", "99999999999999999999"} {
			if a := mia.do("POST", "/api/phones", map[string]any{"mac": "001565aabb21", "model": "yealink-t54w",
				"new_device": map[string]any{"extension_id": bad}}); a.status != 400 || a.code() != "device_not_found" {
				t.Errorf("the extension id %q: %d %s", bad, a.status, a.raw)
			}
		}
		if devices(other) != 0 || devices(own) != 1 {
			t.Error("a refused phone made a device")
		}
		log := string(owner.do("GET", "/api/audit-log?limit=100", nil).want(t, 200, "audit").raw)
		for _, action := range []string{`"device.created"`, `"device.deleted"`, `"phone.created"`} {
			if !strings.Contains(log, action) {
				t.Errorf("no audit entry %s", action)
			}
		}
	})
}
