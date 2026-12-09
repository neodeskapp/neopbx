package console

import (
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// A change sent with If-Match (the updated_at of the copy the page loaded)
// is refused with 412 changed_meanwhile when someone changed the record
// since, on the account, the extension and the voicemail box the person
// page saves (#813). Without the header a change goes through as before.
func TestAChangeOnAnOldCopyIsRefused(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		sales := s.department(owner, "Sales")
		s.addUser(owner, "mira", sales, "manager")
		mira := s.login("mira", "mira-password", "192.0.2.181")
		made := mira.do("POST", "/api/people", map[string]any{"username": "lena", "first_name": "Lena", "department_id": sales,
			"password": "lena-password", "extension": map[string]any{"number": "301"}}).want(t, 201, "lena").data()
		user := made["user"].(map[string]any)
		uid := user["id"].(string)
		ext := made["extension"].(map[string]any)["id"].(string)
		box := made["voicemail_box_id"].(string)

		// One part each: the account, the extension and the box, loaded by
		// both admins, changed by the owner first, then by mira on her copy
		parts := []struct {
			name, read, path string
			first, second    map[string]any
		}{
			{"account", "/api/users/" + uid, "/api/users/" + uid, map[string]any{"language": "de"}, map[string]any{"last_name": "Hoffmann"}},
			{"extension", "/api/extensions/" + ext, "/api/extensions/" + ext, map[string]any{"name": "Lena H."}, map[string]any{"outbound_caller_id": "+493023125301"}},
			{"box", "/api/voicemail/boxes/" + box, "/api/voicemail/boxes/" + box, map[string]any{"play_caller_id": false}, map[string]any{"enabled": false}},
		}
		for _, p := range parts {
			loaded := mira.do("GET", p.read, nil).want(t, 200, p.name).data()["updated_at"].(string)
			s.clock.Add(1500e6) // a later updated_at, also on a store that keeps seconds
			owner.do("PATCH", p.path, p.first).want(t, 200, p.name+" by the owner")
			mira.headers = map[string]string{"If-Match": `"` + loaded + `"`}
			a := mira.do("PATCH", p.path, p.second)
			mira.headers = nil
			if a.status != 412 || a.code() != "changed_meanwhile" {
				t.Fatalf("%s on an old copy: %d %s", p.name, a.status, a.raw)
			}
			// The current copy goes through, and so does a change without the header
			now := mira.do("GET", p.read, nil).want(t, 200, p.name).data()["updated_at"].(string)
			mira.headers = map[string]string{"If-Match": now}
			mira.do("PATCH", p.path, p.second).want(t, 200, p.name+" on the current copy")
			mira.headers = nil
			mira.do("PATCH", p.path, p.second).want(t, 200, p.name+" without If-Match")
		}
		// What the owner changed is still there: the old copy overwrote nothing
		if got := owner.do("GET", "/api/users/"+uid, nil).want(t, 200, "lena").data(); got["language"] != "de" || got["last_name"] != "Hoffmann" {
			t.Fatalf("lena %v", got)
		}
	})
}
