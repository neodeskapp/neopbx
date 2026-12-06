package console

import (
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
