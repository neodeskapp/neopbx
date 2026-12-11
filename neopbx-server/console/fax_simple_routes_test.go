package console

import (
	"bytes"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/pbxcli"
)

// Fax without setup: the routes, through the whole pipeline.

func boxOf(t *testing.T, items []any, kind string) map[string]any {
	t.Helper()
	for _, it := range items {
		b := it.(map[string]any)
		if b["kind"] == kind && b["automatic"] == true {
			return b
		}
	}
	t.Fatalf("no automatic box of kind %s in %v", kind, items)
	return nil
}

func newTrunk(t *testing.T, owner *client) string {
	t.Helper()
	return owner.do("POST", "/api/trunks", map[string]any{"name": "Carrier", "template_id": "generic", "transport": "udp",
		"settings": map[string]any{"mode": "address", "host": "198.51.100.7"}}).want(t, 201, "trunk").data()["id"].(string)
}

// A person new to the server has their own box with no admin action, and
// sends with nothing but a number and a file. Their box cannot be deleted
// or given away; a box made by hand needs only a name and who reads it.
func TestANewPersonFaxesWithoutSetup(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, map[string]string{"NEOPBX_MEDIA_DIR": t.TempDir(), "NEOPBX_ASTERISK_SPOOL_DIR": t.TempDir()})
		owner := s.setup()
		owner.stepUp(ownerPassword)
		main := defaultDepartment(t, owner)
		sales := s.department(owner, "Sales")
		ben := s.addUser(owner, "ben", main, "user")
		tinaID := s.addUser(owner, "tina", sales, "user")
		benExt := owner.do("POST", "/api/extensions", map[string]any{"number": "201", "name": "Ben", "account_id": ben}).want(t, 201, "ben's extension").data()["id"].(string)

		b := s.login("ben", "ben-password", "192.0.2.201")
		own := boxOf(t, b.do("GET", "/api/fax/boxes", nil).want(t, 200, "ben's boxes").items(), "user")
		if own["extension_id"] != benExt || own["name"] != "ben" || own["department_id"] != main {
			t.Errorf("ben's own box %v", own)
		}
		if got := boxOf(t, b.do("GET", "/api/fax/boxes?sendable=true", nil).want(t, 200, "ben sends from").items(), "user"); got["id"] != own["id"] {
			t.Errorf("ben may send from %v", got)
		}
		sent := b.sendFax(map[string]string{"number": "030 23125950"}, faxPNG()).want(t, 201, "a fax without a box").data()
		if sent["box_id"] != own["id"] || sent["status"] != "queued" {
			t.Errorf("the fax %v", sent)
		}
		tina := s.login("tina", "tina-password", "192.0.2.202")
		if a := tina.sendFax(map[string]string{"number": "030 23125950"}, faxPNG()); a.status != 409 || a.code() != "fax_no_extension" {
			t.Errorf("tina without an extension: %d %s", a.status, a.raw)
		}

		id := own["id"].(string)
		if a := owner.do("DELETE", "/api/fax/boxes/"+id, nil); a.status != 409 || a.code() != "fax_box_automatic" {
			t.Errorf("deleting ben's box: %d %s", a.status, a.raw)
		}
		if a := owner.do("PATCH", "/api/fax/boxes/"+id, map[string]any{"kind": "shared"}); a.status != 409 || a.code() != "fax_box_automatic" {
			t.Errorf("giving ben's box away: %d %s", a.status, a.raw)
		}
		if got := owner.do("PATCH", "/api/fax/boxes/"+id, map[string]any{"header": "Fernhill IT"}).want(t, 200, "header").data(); got["name"] != "ben" || got["header"] != "Fernhill IT" {
			t.Errorf("after a header %v", got)
		}
		// Only a name and who reads it: a person's box goes into their
		// extension's department.
		tinaExt := owner.do("POST", "/api/extensions", map[string]any{"number": "301", "name": "Tina", "account_id": tinaID, "department_id": sales}).
			want(t, 201, "tina's extension").data()["id"].(string)
		made := owner.do("POST", "/api/fax/boxes", map[string]any{"name": "Tina's orders", "kind": "user", "extension_id": tinaExt}).want(t, 201, "a box for tina").data()
		if made["department_id"] != sales || made["automatic"] != false || made["mail_members"] != true {
			t.Errorf("tina's box %v", made)
		}
		if a := owner.do("POST", "/api/fax/boxes", map[string]any{"kind": "shared"}); a.status != 422 || a.code() != "fax_box_invalid" {
			t.Errorf("a box without a name: %d %s", a.status, a.raw)
		}

		// A department with nothing but its own box is deleted with it.
		projects := s.department(owner, "Projects")
		owner.do("GET", "/api/fax/boxes", nil).want(t, 200, "boxes")
		var n int
		_ = db.QueryRow(t.Context(), `SELECT COUNT(*) FROM fax_boxes WHERE department_id = ?`, projects).Scan(&n)
		if n != 1 {
			t.Fatalf("projects has %d boxes", n)
		}
		owner.do("DELETE", "/api/departments/"+projects, nil).want(t, 200, "delete projects")
	})
}

// Receiving on a number is one switch: without a box it picks the
// person's own when the number leads straight to one, else the
// department's; every new number listens as the setting says; the
// number's own answers say whether and where it takes faxes.
func TestANumberTakesFaxesWithOneSwitch(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, map[string]string{"NEOPBX_MEDIA_DIR": t.TempDir(), "NEOPBX_ASTERISK_SPOOL_DIR": t.TempDir()})
		owner := s.setup()
		owner.stepUp(ownerPassword)
		main := defaultDepartment(t, owner)
		ben := s.addUser(owner, "ben", main, "user")
		benExt := owner.do("POST", "/api/extensions", map[string]any{"number": "201", "name": "Ben", "account_id": ben}).want(t, 201, "ben's extension").data()["id"].(string)
		trunk := newTrunk(t, owner)
		toBen := map[string]any{"kind": "extension", "id": benExt}

		if got := owner.do("GET", "/api/fax/settings", nil).want(t, 200, "settings").data(); got["detect_new_numbers"] != "all" {
			t.Fatalf("a new server's settings %v", got)
		}
		direct := owner.do("POST", "/api/dids", map[string]any{"number": "+493023125021", "trunk_id": trunk, "destination": toBen}).want(t, 201, "ben's number").data()
		office := owner.do("POST", "/api/dids", map[string]any{"number": "+493023125022", "trunk_id": trunk}).want(t, 201, "a number").data()
		if x, _ := direct["fax_detection"].(map[string]any); x == nil || x["box_name"] != "ben" {
			t.Errorf("ben's number takes faxes into %v", direct["fax_detection"])
		}
		if x, _ := office["fax_detection"].(map[string]any); x == nil || x["box_name"] != "Head office" {
			t.Errorf("a number of the office takes faxes into %v", office["fax_detection"])
		}
		for _, it := range owner.do("GET", "/api/dids", nil).want(t, 200, "numbers").items() {
			if it.(map[string]any)["fax_detection"] == nil {
				t.Errorf("the list says %v takes no faxes", it)
			}
		}
		// The setting is off: a new number does not listen, and says so.
		if got := owner.do("PATCH", "/api/fax/settings", map[string]any{"detect_new_numbers": "off"}).want(t, 200, "off").data(); got["detect_new_numbers"] != "off" {
			t.Errorf("settings %v", got)
		}
		if a := owner.do("PATCH", "/api/fax/settings", map[string]any{"detect_new_numbers": "sometimes"}); a.status != 422 || a.code() != "fax_settings_invalid" {
			t.Errorf("a value that does not exist: %d %s", a.status, a.raw)
		}
		quiet := owner.do("POST", "/api/dids", map[string]any{"number": "+493023125023", "trunk_id": trunk, "destination": toBen}).want(t, 201, "a quiet number").data()
		if quiet["fax_detection"] != nil {
			t.Errorf("a number entered while the setting is off listens: %v", quiet["fax_detection"])
		}
		if got := owner.do("GET", "/api/dids/"+quiet["id"].(string), nil).want(t, 200, "read").data(); got["fax_detection"] != nil {
			t.Errorf("read: %v", got["fax_detection"])
		}
		// One switch, no box: the answer names the box it picked.
		got := owner.do("PUT", "/api/fax/detection/"+quiet["id"].(string), map[string]any{}).want(t, 200, "switch on").data()
		if got["box_name"] != "ben" {
			t.Errorf("the switch picked %v", got)
		}
		owner.do("DELETE", "/api/fax/detection/"+office["id"].(string), nil).want(t, 200, "switch off")
		got = owner.do("PUT", "/api/fax/detection/"+office["id"].(string), map[string]any{}).want(t, 200, "switch on again").data()
		if got["box_name"] != "Head office" {
			t.Errorf("the switch picked %v for a number of nobody", got)
		}
		var audits int
		_ = db.QueryRow(t.Context(), `SELECT COUNT(*) FROM audit_log WHERE action = 'fax_detection.set' AND via = 'system'`).Scan(&audits)
		if audits != 2 {
			t.Errorf("%d audit entries for new numbers", audits)
		}
	})
}

// A person's numbers take faxes into their own box in one step (#1300),
// in two departments: an admin of one department changes the numbers of
// that department only, and the switch changes all of a person's numbers
// or none.
func TestAPersonsNumbersTakeFaxesInOneStep(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, map[string]string{"NEOPBX_MEDIA_DIR": t.TempDir(), "NEOPBX_ASTERISK_SPOOL_DIR": t.TempDir()})
		owner := s.setup()
		owner.stepUp(ownerPassword)
		main := defaultDepartment(t, owner)
		sales := s.department(owner, "Sales")
		owner.do("PATCH", "/api/fax/settings", map[string]any{"detect_new_numbers": "off"}).want(t, 200, "off")
		ben := s.addUser(owner, "ben", sales, "user")
		kim := s.addUser(owner, "kim", main, "user")
		lea := s.addUser(owner, "lea", sales, "user")
		s.addUser(owner, "sven", sales, "group_admin")
		s.addUser(owner, "mona", main, "group_admin")
		benExt := owner.do("POST", "/api/extensions", map[string]any{"number": "301", "name": "Ben", "account_id": ben, "department_id": sales}).want(t, 201, "ben's extension").data()["id"].(string)
		kimExt := owner.do("POST", "/api/extensions", map[string]any{"number": "201", "name": "Kim", "account_id": kim}).want(t, 201, "kim's extension").data()["id"].(string)
		owner.do("POST", "/api/extensions", map[string]any{"number": "302", "name": "Lea", "account_id": lea, "department_id": sales}).want(t, 201, "lea's extension")
		trunk := newTrunk(t, owner)
		benNo := owner.do("POST", "/api/dids", map[string]any{"number": "+493023125031", "trunk_id": trunk, "department_id": sales,
			"destination": map[string]any{"kind": "extension", "id": benExt}}).want(t, 201, "ben's number").data()["id"].(string)
		// Kim's number of the main department and one of Sales.
		owner.do("POST", "/api/dids", map[string]any{"number": "+493023125021", "trunk_id": trunk,
			"destination": map[string]any{"kind": "extension", "id": kimExt}}).want(t, 201, "kim's number")
		owner.do("POST", "/api/dids", map[string]any{"number": "+493023125032", "trunk_id": trunk, "department_id": sales,
			"destination": map[string]any{"kind": "extension", "id": kimExt}}).want(t, 201, "kim's sales number")

		sven := s.login("sven", "sven-password", "192.0.2.211")
		mona := s.login("mona", "mona-password", "192.0.2.212")
		b := s.login("ben", "ben-password", "192.0.2.213")

		if a := b.do("PUT", "/api/users/"+ben+"/fax", nil); a.status != 403 {
			t.Errorf("ben switches his own numbers: %d %s", a.status, a.raw)
		}
		if a := mona.do("PUT", "/api/users/"+ben+"/fax", nil); a.status != 404 {
			t.Errorf("an admin of the main department switches ben's numbers: %d %s", a.status, a.raw)
		}
		got := sven.do("PUT", "/api/users/"+ben+"/fax", nil).want(t, 200, "ben's numbers on").data()
		nums := got["numbers"].([]any)
		if got["box_name"] != "ben" || len(nums) != 1 || nums[0].(map[string]any)["fax_detection"].(map[string]any)["box_id"] != got["box_id"] {
			t.Fatalf("ben's numbers %v", got)
		}
		if d := owner.do("GET", "/api/dids/"+benNo, nil).want(t, 200, "ben's number").data(); d["fax_detection"] == nil {
			t.Error("the number does not say it takes faxes")
		}
		// Kim has a number in each department: one admin alone may not
		// switch them.
		for _, c := range []*client{sven, mona} {
			if a := c.do("PUT", "/api/users/"+kim+"/fax", nil); a.status != 403 && a.status != 404 {
				t.Errorf("one department's admin switches kim's numbers: %d %s", a.status, a.raw)
			}
		}
		if a := mona.do("PUT", "/api/users/"+kim+"/fax", nil); a.status != 403 || a.code() != "fax_numbers_not_covered" {
			t.Errorf("mona: %d %s", a.status, a.raw)
		}
		var n int
		_ = db.QueryRow(t.Context(), `SELECT COUNT(*) FROM fax_detection`).Scan(&n)
		if n != 1 {
			t.Fatalf("%d numbers listen after the refusals", n)
		}
		owner.do("PUT", "/api/users/"+kim+"/fax", nil).want(t, 200, "kim's numbers on")
		_ = db.QueryRow(t.Context(), `SELECT COUNT(*) FROM fax_detection`).Scan(&n)
		if n != 3 {
			t.Fatalf("%d numbers listen", n)
		}
		if a := owner.do("PUT", "/api/users/"+lea+"/fax", nil); a.status != 409 || a.code() != "fax_no_direct_number" {
			t.Errorf("lea without a number: %d %s", a.status, a.raw)
		}
		// Off keeps the box and its faxes.
		got = sven.do("DELETE", "/api/users/"+ben+"/fax", nil).want(t, 200, "ben's numbers off").data()
		if got["numbers"].([]any)[0].(map[string]any)["fax_detection"] != nil {
			t.Errorf("still listening %v", got)
		}
		if a := owner.do("GET", "/api/fax/boxes/"+got["box_id"].(string), nil); a.status != 200 {
			t.Errorf("the box went: %d", a.status)
		}
		var audits int
		_ = db.QueryRow(t.Context(), `SELECT COUNT(*) FROM audit_log WHERE action IN ('fax_detection.set', 'fax_detection.removed') AND details LIKE '%"person":true%'`).Scan(&audits)
		if audits != 4 {
			t.Errorf("%d audit entries", audits)
		}
	})
}

// Deleting a fax, received or sent, from a box one reads: a session may,
// an API token only with fax.send, the right it needs to send from the
// box. A token made to read faxes deletes none, by one or by many.
func TestATokenThatReadsFaxesDeletesNone(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, map[string]string{"NEOPBX_MEDIA_DIR": t.TempDir(), "NEOPBX_ASTERISK_SPOOL_DIR": t.TempDir()})
		owner := s.setup()
		owner.stepUp(ownerPassword)
		main := defaultDepartment(t, owner)
		sales := s.department(owner, "Sales")
		owner.do("POST", "/api/roles", map[string]any{"key": "fax_clerk", "name": "Fax clerk", "base_role": "receptionist",
			"permissions": []string{"fax.view", "fax.send", "token.create"}}).want(t, 201, "a role that reads and sends faxes")
		s.addUser(owner, "vera", main, "fax_clerk")
		vera := s.login("vera", "vera-password", "192.0.2.221")
		boxes := vera.do("GET", "/api/fax/boxes", nil).want(t, 200, "vera's boxes").items()
		office := boxOf(t, boxes, "department")["id"].(string)
		owner.do("GET", "/api/fax/boxes", nil).want(t, 200, "make the boxes")
		var salesBox int64
		if err := db.QueryRow(t.Context(), `SELECT id FROM fax_boxes WHERE department_id = ?`, sales).Scan(&salesBox); err != nil {
			t.Fatal(err)
		}
		received := func(box any, dept string) string {
			t.Helper()
			id, err := db.Insert(t.Context(), `INSERT INTO faxes (box_id, department_id, direction, status, created_at) VALUES (?, ?, 'in', 'received', ?)`,
				box, dept, store.TimeValue(time.Now()))
			if err != nil {
				t.Fatal(err)
			}
			return strconv.FormatInt(id, 10)
		}
		token := func(name string, perms []string) *client {
			c := s.client("192.0.2.222")
			c.bearer = vera.do("POST", "/api/tokens", map[string]any{"name": name, "permissions": perms}).want(t, 201, name).data()["token"].(string)
			return c
		}
		reader := token("reader", []string{"fax.view"})
		sender := token("sender", []string{"fax.view", "fax.send"})

		one, two := received(office, main), received(office, main)
		if a := reader.do("DELETE", "/api/faxes/"+one, nil); a.status != 403 {
			t.Errorf("a token that reads faxes deletes one: %d %s", a.status, a.raw)
		}
		if a := reader.do("POST", "/api/faxes/delete", map[string]any{"ids": []string{one, two}}); a.status != 403 {
			t.Errorf("a token that reads faxes deletes several: %d %s", a.status, a.raw)
		}
		if a := reader.do("GET", "/api/faxes/"+one, nil); a.status != 200 {
			t.Errorf("the token reads the fax: %d", a.status)
		}
		sender.do("DELETE", "/api/faxes/"+one, nil).want(t, 200, "a token that sends deletes")
		vera.do("POST", "/api/faxes/delete", map[string]any{"ids": []string{two}}).want(t, 200, "vera deletes")
		// Reach does not widen: a fax of Sales stays out of vera's reach.
		other := received(salesBox, sales)
		if a := sender.do("DELETE", "/api/faxes/"+other, nil); a.status != 404 {
			t.Errorf("a token deletes a fax of another department: %d %s", a.status, a.raw)
		}
	})
}

// The command line sends without a box, switches a number and a
// person's numbers without one, and changes the setting for new numbers.
func TestTheFaxCommandsNeedNoBox(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, map[string]string{"NEOPBX_MEDIA_DIR": t.TempDir(), "NEOPBX_ASTERISK_SPOOL_DIR": t.TempDir()})
		web := httptest.NewServer(s.srv)
		t.Cleanup(web.Close)
		owner := s.setup()
		owner.stepUp(ownerPassword)
		main := defaultDepartment(t, owner)
		owner.do("POST", "/api/roles", map[string]any{"key": "scripting_user", "name": "Scripting user", "base_role": "user",
			"permissions": []string{"token.create"}}).want(t, 201, "a user who makes API tokens")
		ben := s.addUser(owner, "ben", main, "scripting_user")
		benExt := owner.do("POST", "/api/extensions", map[string]any{"number": "201", "name": "Ben", "account_id": ben}).want(t, 201, "ben's extension").data()["id"].(string)
		trunk := newTrunk(t, owner)
		owner.do("PATCH", "/api/fax/settings", map[string]any{"detect_new_numbers": "off"}).want(t, 200, "off")
		did := owner.do("POST", "/api/dids", map[string]any{"number": "+493023125021", "trunk_id": trunk,
			"destination": map[string]any{"kind": "extension", "id": benExt}}).want(t, 201, "ben's number").data()["id"].(string)
		b := s.login("ben", "ben-password", "192.0.2.231")
		benToken := b.do("POST", "/api/tokens", map[string]any{"name": "laptop", "full": true}).want(t, 201, "ben's token").data()["token"].(string)
		ownerToken := owner.do("POST", "/api/tokens", map[string]any{"name": "admin", "full": true}).want(t, 201, "owner's token").data()["token"].(string)

		cli := func(token string, args ...string) (int, string) {
			t.Helper()
			var out, errOut bytes.Buffer
			env := &pbxcli.Env{
				Stdin: strings.NewReader(""), Stdout: &out, Stderr: &errOut,
				Getenv: func(k string) string {
					return map[string]string{pbxcli.EnvURL: web.URL, pbxcli.EnvToken: token}[k]
				},
				UserConfigDir: func() (string, error) { return t.TempDir(), nil },
				Terminal:      func(any) bool { return false },
				Version:       "test",
			}
			code := pbxcli.Main(args, env)
			return code, out.String() + errOut.String()
		}
		page := filepath.Join(t.TempDir(), "page.png")
		if err := os.WriteFile(page, faxPNG(), 0o600); err != nil {
			t.Fatal(err)
		}
		if code, out := cli(benToken, "fax", "send", "--number", "030 23125950", "--file", page); code != 0 || !strings.Contains(out, "queued") {
			t.Errorf("fax send without a box: %d %s", code, out)
		}
		if code, out := cli(ownerToken, "fax", "settings-set", "--detect-new-numbers", "direct"); code != 0 || !strings.Contains(out, "direct") {
			t.Errorf("settings-set: %d %s", code, out)
		}
		if code, out := cli(ownerToken, "users", "fax-on", ben); code != 0 || !strings.Contains(out, "+493023125021") {
			t.Errorf("users fax-on: %d %s", code, out)
		}
		if code, out := cli(ownerToken, "users", "fax-off", ben, "--yes"); code != 0 {
			t.Errorf("users fax-off: %d %s", code, out)
		}
		if code, out := cli(ownerToken, "fax", "detection-set", did); code != 0 || !strings.Contains(out, "ben") {
			t.Errorf("detection-set without a box: %d %s", code, out)
		}
	})
}
