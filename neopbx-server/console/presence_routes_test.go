package console

import (
	"encoding/json"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/presence"
)

// The routes of BLF and presence, through the whole pipeline.

func numbersOf(items []any, key string) []string {
	var out []string
	for _, it := range items {
		out = append(out, it.(map[string]any)[key].(string))
	}
	return out
}

func TestDeviceKeysBelongToTheirPersonAndShowOnlyWhatTheyMaySee(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		main := defaultDepartment(t, owner)
		sales := s.department(owner, "Sales")
		ben := s.addUser(owner, "ben", main, "user")
		benExt := owner.do("POST", "/api/extensions", map[string]any{"number": "201", "name": "Ben", "account_id": ben}).want(t, 201, "ben's extension").data()["id"].(string)
		owner.stepUp(ownerPassword) // adding a device hands out a SIP login (#372)
		benDev := owner.do("POST", "/api/devices", map[string]any{"extension_id": benExt, "name": "Desk", "kind": "desk_phone"}).want(t, 201, "ben's phone").data()["id"].(string)
		colleague := owner.do("POST", "/api/extensions", map[string]any{"number": "202", "name": "Ada"}).want(t, 201, "202").data()["id"].(string)
		otherDev := owner.do("POST", "/api/devices", map[string]any{"extension_id": colleague, "name": "Desk", "kind": "desk_phone"}).want(t, 201, "ada's phone").data()["id"].(string)
		salesExt := owner.do("POST", "/api/extensions", map[string]any{"number": "301", "name": "Sales desk", "department_id": sales}).want(t, 201, "301").data()["id"].(string)
		b := s.login("ben", "ben-password", "192.0.2.171")

		// Ben has no device permission, and still reads and sets his own
		// phone's keys.
		if got := b.do("GET", "/api/devices/"+benDev+"/keys", nil).want(t, 200, "own keys").data(); got["device_id"] != benDev || len(got["keys"].([]any)) != 0 {
			t.Fatalf("own keys %v", got)
		}
		set := b.do("PUT", "/api/devices/"+benDev+"/keys", map[string]any{"keys": []any{
			map[string]any{"kind": "line"},
			map[string]any{"kind": "blf", "extension_id": colleague, "label": "Ada"},
			map[string]any{"kind": "speed_dial", "value": "+493023125000", "label": "Main number"},
		}}).want(t, 200, "set own keys").data()["keys"].([]any)
		if k := set[1].(map[string]any); k["position"] != float64(2) || k["number"] != "202" || k["extension_id"] != colleague {
			t.Errorf("the BLF key reads back as %v", k)
		}
		// Sales is not published: its extension is not a target.
		a := b.do("PUT", "/api/devices/"+benDev+"/keys", map[string]any{"keys": []any{map[string]any{"kind": "blf", "extension_id": salesExt}}})
		if a.status != 400 || a.code() != "key_target_hidden" {
			t.Errorf("a BLF key on a hidden extension: %d %s", a.status, a.raw)
		}
		if got := numbersOf(b.do("GET", "/api/devices/"+benDev+"/keys/targets", nil).want(t, 200, "targets").items(), "number"); strings.Join(got, ",") != "201,202" {
			t.Errorf("ben's phone may show %v", got)
		}
		// Another person's phone is not Ben's business.
		for _, req := range []struct{ method, path string }{{"GET", "/api/devices/" + otherDev + "/keys"}, {"PUT", "/api/devices/" + otherDev + "/keys"}, {"GET", "/api/devices/" + otherDev + "/keys/targets"}} {
			var body any
			if req.method == "PUT" {
				body = map[string]any{"keys": []any{}}
			}
			if a := b.do(req.method, req.path, body); a.status != 404 {
				t.Errorf("%s %s: %d %s", req.method, req.path, a.status, a.raw)
			}
		}
		// The presence list follows the same visibility.
		if got := numbersOf(b.do("GET", "/api/presence", nil).want(t, 200, "presence").items(), "number"); strings.Join(got, ",") != "201,202" {
			t.Errorf("ben sees the presence of %v", got)
		}
		if a := b.do("GET", "/api/presence/"+salesExt, nil); a.status != 404 {
			t.Errorf("presence of a hidden extension: %d", a.status)
		}
		entry := b.do("GET", "/api/presence/"+colleague, nil).want(t, 200, "one entry").data()
		if entry["line"] != "offline" || entry["status"] != "available" || entry["number"] != "202" {
			t.Errorf("entry %v", entry)
		}

		// Sales shares its presence with the head office: now Ben sees 301.
		rules := owner.do("GET", "/api/departments/"+sales+"/presence", nil).want(t, 200, "rules").data()
		if rules["pickup"] != "department" || len(rules["shared_with"].([]any)) != 0 {
			t.Fatalf("default rules %v", rules)
		}
		if a := b.do("PATCH", "/api/departments/"+sales+"/presence", map[string]any{"shared_with": []string{main}}); a.status != 403 && a.status != 404 {
			t.Errorf("a user changed presence rules: %d", a.status)
		}
		got := owner.do("PATCH", "/api/departments/"+sales+"/presence", map[string]any{"shared_with": []string{main}, "pickup": "permission"}).want(t, 200, "share").data()
		if got["pickup"] != "permission" || got["shared_with"].([]any)[0] != main {
			t.Errorf("saved rules %v", got)
		}
		if a := owner.do("PATCH", "/api/departments/"+sales+"/presence", map[string]any{"pickup": "anyone"}); a.status != 400 || a.code() != "pickup_rule_invalid" {
			t.Errorf("an unknown pickup rule: %d %s", a.status, a.raw)
		}
		if a := owner.do("PATCH", "/api/departments/"+sales+"/presence", map[string]any{"shared_with": []string{sales}}); a.status != 400 || a.code() != "presence_share_invalid" {
			t.Errorf("a department shared with itself: %d %s", a.status, a.raw)
		}
		b.do("PUT", "/api/devices/"+benDev+"/keys", map[string]any{"keys": []any{map[string]any{"kind": "blf", "extension_id": salesExt}}}).want(t, 200, "now visible")
		if got := numbersOf(b.do("GET", "/api/devices/"+benDev+"/keys/targets", nil).want(t, 200, "targets").items(), "number"); strings.Join(got, ",") != "201,202,301" {
			t.Errorf("after the share ben's phone may show %v", got)
		}

		log := owner.do("GET", "/api/audit-log?limit=50", nil).want(t, 200, "audit")
		for _, action := range []string{"device.keys_updated", "department.presence_updated"} {
			if !strings.Contains(string(log.raw), `"`+action+`"`) {
				t.Errorf("no audit entry %s", action)
			}
		}
	})
}

// An admin who edits another person's phone sees and sets only the
// targets both of them may see, and keeps what the person set.
func TestAnAdminSeesNoMoreThroughAnotherPersonsPhone(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		main := defaultDepartment(t, owner)
		sales := s.department(owner, "Sales")
		me := owner.do("GET", "/api/me", nil).want(t, 200, "me").data()
		ownExt := owner.do("POST", "/api/extensions", map[string]any{"number": "201", "name": "Olivia", "account_id": me["id"]}).want(t, 201, "olivia's extension").data()["id"].(string)
		owner.stepUp(ownerPassword) // adding a device hands out a SIP login (#372)
		ownDev := owner.do("POST", "/api/devices", map[string]any{"extension_id": ownExt, "name": "Desk", "kind": "desk_phone"}).want(t, 201, "olivia's phone").data()["id"].(string)
		salesExt := owner.do("POST", "/api/extensions", map[string]any{"number": "301", "name": "Sales desk", "department_id": sales}).want(t, 201, "301").data()["id"].(string)
		s.addUser(owner, "gina", main, "group_admin")
		g := s.login("gina", "gina-password", "192.0.2.172")

		// The owner's phone may show Sales; Gina may not see Sales.
		if got := numbersOf(owner.do("GET", "/api/devices/"+ownDev+"/keys/targets", nil).want(t, 200, "owner's targets").items(), "number"); strings.Join(got, ",") != "201,301" {
			t.Errorf("the owner's phone may show %v", got)
		}
		if got := numbersOf(g.do("GET", "/api/devices/"+ownDev+"/keys/targets", nil).want(t, 200, "gina's targets").items(), "number"); strings.Join(got, ",") != "201" {
			t.Errorf("gina lists %v through the owner's phone", got)
		}
		if a := g.do("PUT", "/api/devices/"+ownDev+"/keys", map[string]any{"keys": []any{map[string]any{"kind": "blf", "extension_id": salesExt}}}); a.status != 400 || a.code() != "key_target_hidden" {
			t.Errorf("gina put a key on a hidden extension: %d %s", a.status, a.raw)
		}
		// A key the owner set stays when Gina saves the list again.
		owner.do("PUT", "/api/devices/"+ownDev+"/keys", map[string]any{"keys": []any{map[string]any{"kind": "blf", "extension_id": salesExt}}}).want(t, 200, "owner's key")
		g.do("PUT", "/api/devices/"+ownDev+"/keys", map[string]any{"keys": []any{
			map[string]any{"kind": "line"}, map[string]any{"kind": "blf", "extension_id": salesExt},
		}}).want(t, 200, "gina keeps the owner's key")
	})
}

// Every refusal of presence has a text in English, the source of every
// other language file.
func TestEveryPresenceRefusalHasAText(t *testing.T) {
	raw, err := os.ReadFile(filepath.Join("static", "files", "lang", "en.json"))
	if err != nil {
		t.Fatal(err)
	}
	var en struct {
		APIErrors map[string]string `json:"api_errors"`
	}
	if err := json.Unmarshal(raw, &en); err != nil {
		t.Fatal(err)
	}
	for _, err := range presence.Refusals {
		p, _ := presence.AsProblem(err)
		if en.APIErrors[p.Code] == "" {
			t.Errorf("api_errors.%s has no English text", p.Code)
		}
	}
	if len(presence.Refusals) < 10 {
		t.Fatalf("only %d refusals listed", len(presence.Refusals))
	}
}
