package console

import (
	"context"
	"strings"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/exportfile"
)

// journalWorld is a head office and Sales, an extension in each, a
// manager in Sales with an extension of her own, and three calls in the
// journal: one in the head office, two in Sales (one of them to the
// manager's extension, ended by the callee).
type journalWorld struct {
	s                     *server
	owner, mira           *client
	main, sales           string
	office, salesX, miraX string
}

func newJournalWorld(t *testing.T, db *store.DB) *journalWorld {
	t.Helper()
	w := &journalWorld{s: newServer(t, db, nil)}
	w.owner = w.s.setup()
	w.main = defaultDepartment(t, w.owner)
	w.sales = w.s.department(w.owner, "Sales")
	miraID := w.s.addUser(w.owner, "mira", w.sales, "manager")
	w.mira = w.s.login("mira", "mira-password", "192.0.2.21")
	w.office = w.owner.do("POST", "/api/extensions", map[string]any{"number": "201", "name": "Reception"}).want(t, 201, "office").data()["id"].(string)
	w.salesX = w.owner.do("POST", "/api/extensions", map[string]any{"number": "301", "name": "Sales desk", "department_id": w.sales}).
		want(t, 201, "sales").data()["id"].(string)
	w.miraX = w.owner.do("POST", "/api/extensions", map[string]any{"number": "302", "name": "Mira Novak", "department_id": w.sales,
		"account_id": miraID}).want(t, 201, "mira's").data()["id"].(string)
	at := time.Date(2026, 12, 4, 10, 0, 0, 0, time.UTC)
	recs := []engine.CallRecord{
		{ID: "callmain1", Direction: engine.DirectionInternal, DepartmentID: w.main, StartedAt: at, EndedAt: at.Add(time.Minute),
			From: engine.Party{ExtensionID: w.office, Number: "201", Name: "Reception"}, To: engine.Party{Number: "202"},
			Outcome: engine.OutcomeNoAnswer, EndedBy: engine.EndedBySystem},
		{ID: "callsales1", Direction: engine.DirectionInbound, DepartmentID: w.sales, StartedAt: at.Add(time.Hour), TrunkID: "9",
			AnsweredAt: at.Add(time.Hour + 5*time.Second), EndedAt: at.Add(time.Hour + 2*time.Minute),
			From: engine.Party{Number: "+493023125000", Name: "=SUM(A1)"}, To: engine.Party{ExtensionID: w.miraX, Number: "302", Name: "Mira Novak"},
			AnsweredBy: &engine.Party{ExtensionID: w.miraX}, Outcome: engine.OutcomeAnswered, EndedBy: engine.EndedByCallee},
		{ID: "callsales2", Direction: engine.DirectionOutbound, DepartmentID: w.sales, StartedAt: at.Add(2 * time.Hour),
			From: engine.Party{ExtensionID: w.salesX, Number: "301"}, To: engine.Party{Number: "+493023125999"},
			Outcome: engine.OutcomeBusy, EndedBy: engine.EndedByCaller, EndedAt: at.Add(2*time.Hour + time.Second)},
	}
	if err := db.InTx(context.Background(), func(tx *store.Tx) error { return calling.WriteCalls(context.Background(), tx, recs) }); err != nil {
		t.Fatal(err)
	}
	return w
}

func ids(a answer) []string {
	var out []string
	for _, it := range a.items() {
		out = append(out, it.(map[string]any)["id"].(string))
	}
	return out
}

func TestTheJournalFiltersByDepartmentAndHowACallEnded(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		w := newJournalWorld(t, db)
		if got := strings.Join(ids(w.owner.do("GET", "/api/calls?department_id="+w.sales, nil).want(t, 200, "by department")), ","); got != "callsales2,callsales1" {
			t.Errorf("Sales' calls: %s", got)
		}
		if got := strings.Join(ids(w.owner.do("GET", "/api/calls?ended_by=callee", nil).want(t, 200, "by end")), ","); got != "callsales1" {
			t.Errorf("ended by the callee: %s", got)
		}
		if a := w.owner.do("GET", "/api/calls?department_id=sales", nil); a.status != 400 || a.code() != "filter_invalid" {
			t.Errorf("a department that is no id: %d %s", a.status, a.raw)
		}
		// The manager reaches Sales only, even when she asks for the head office.
		if got := ids(w.mira.do("GET", "/api/calls?department_id="+w.main, nil).want(t, 200, "other department")); len(got) != 0 {
			t.Errorf("the manager sees the head office's calls: %v", got)
		}
	})
}

func TestTheExportHoldsWhatTheListShowsAndIsAudited(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		w := newJournalWorld(t, db)
		a := w.mira.do("GET", "/api/calls/export?direction=inbound", nil).want(t, 200, "export")
		if ct := a.header.Get("Content-Type"); !strings.HasPrefix(ct, "text/csv") {
			t.Errorf("content type %q", ct)
		}
		if cd := a.header.Get("Content-Disposition"); !strings.Contains(cd, "attachment") || !strings.Contains(cd, ".csv") {
			t.Errorf("content disposition %q", cd)
		}
		rows, err := exportfile.Read(a.raw, ',')
		if err != nil {
			t.Fatal(err)
		}
		if len(rows) != 2 || rows[0][0] != "id" || rows[1][0] != "callsales1" {
			t.Fatalf("rows %v", rows)
		}
		head := map[string]int{}
		for i, h := range rows[0] {
			head[h] = i
		}
		row := rows[1]
		if row[head["started_at"]] != "2026-12-04T11:00:00.000Z" || row[head["talk_ms"]] != "115000" || row[head["ended_by"]] != "callee" {
			t.Errorf("row %v", row)
		}
		if row[head["from_name"]] != "'=SUM(A1)" {
			t.Errorf("a formula is written as text: %q", row[head["from_name"]])
		}
		// Everything she may see: Sales, not the head office.
		all, _ := exportfile.Read(w.mira.do("GET", "/api/calls/export", nil).want(t, 200, "all").raw, ',')
		if len(all) != 3 {
			t.Errorf("the manager's export holds %d rows", len(all)-1)
		}
		entries := w.owner.do("GET", "/api/audit-log?action=call.exported", nil).want(t, 200, "audit").items()
		if len(entries) != 2 {
			t.Fatalf("audit entries %v", entries)
		}
		if a := w.owner.do("GET", "/api/calls/export?from=yesterday", nil); a.status != 400 {
			t.Errorf("a time that does not read: %d", a.status)
		}
	})
}

func TestTheCallLogFiltersNameWhatThePersonMaySee(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		w := newJournalWorld(t, db)
		names := func(c *client, key string) []string {
			var out []string
			for _, it := range c.do("GET", "/api/calls/filters", nil).want(t, 200, "filters").data()[key].([]any) {
				m := it.(map[string]any)
				out = append(out, m["name"].(string))
			}
			return out
		}
		if got := strings.Join(names(w.mira, "departments"), ","); got != "Sales" {
			t.Errorf("the manager's departments: %s", got)
		}
		if got := strings.Join(names(w.mira, "extensions"), ","); got != "Sales desk,Mira Novak" {
			t.Errorf("the manager's extensions: %s", got)
		}
		if got := len(names(w.owner, "extensions")); got != 3 {
			t.Errorf("the owner's extensions: %d", got)
		}
		// A person without call.view sees only their own extension.
		w.s.addUser(w.owner, "ben", w.sales, "user")
		ben := w.s.login("ben", "ben-password", "192.0.2.22")
		data := ben.do("GET", "/api/calls/filters", nil).want(t, 200, "user").data()
		if len(data["departments"].([]any)) != 0 || len(data["trunks"].([]any)) != 0 || len(data["extensions"].([]any)) != 0 {
			t.Errorf("a user without an extension: %v", data)
		}
	})
}

func TestTheOverviewFollowsThePermissionsOfEachPart(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		w := newJournalWorld(t, db)
		w.owner.stepUp(ownerPassword) // adding a device hands out a SIP login (#372)
		w.owner.do("POST", "/api/devices", map[string]any{"extension_id": w.salesX, "name": "Desk phone", "kind": "desk_phone"}).want(t, 201, "device")
		w.owner.do("POST", "/api/devices", map[string]any{"extension_id": w.office, "name": "Reception phone", "kind": "desk_phone"}).want(t, 201, "device")
		w.owner.do("POST", "/api/trunks", map[string]any{"name": "Carrier", "template_id": "generic", "transport": "udp",
			"settings": map[string]any{"mode": "address", "host": "192.0.2.10"}}).want(t, 201, "trunk")

		ov := w.owner.do("GET", "/api/overview", nil).want(t, 200, "owner").data()
		if ov["asterisk"] != "off" || ov["calls_now"] != float64(0) {
			t.Errorf("owner: %v", ov)
		}
		if ov["devices_on"] != float64(2) || ov["devices_registered"] != float64(0) || len(ov["devices"].([]any)) != 2 {
			t.Errorf("owner's devices: %v", ov)
		}
		trunks := ov["trunks"].([]any)
		if len(trunks) != 1 || trunks[0].(map[string]any)["state"] != "unknown" {
			t.Errorf("owner's trunks: %v", trunks)
		}

		// The manager: Sales' devices, the trunks Sales may use (none here).
		mov := w.mira.do("GET", "/api/overview", nil).want(t, 200, "manager").data()
		if items := mov["devices"].([]any); len(items) != 1 || items[0].(map[string]any)["name"] != "Desk phone" {
			t.Errorf("manager's devices: %v", items)
		}

		// A user: her own extension's devices, no trunks.
		uid := w.s.addUser(w.owner, "ben", w.sales, "user")
		benX := w.owner.do("POST", "/api/extensions", map[string]any{"number": "303", "name": "Ben", "department_id": w.sales, "account_id": uid}).
			want(t, 201, "ben's").data()["id"].(string)
		w.owner.do("POST", "/api/devices", map[string]any{"extension_id": benX, "name": "Ben's app", "kind": "app"}).want(t, 201, "app")
		ben := w.s.login("ben", "ben-password", "192.0.2.22")
		bov := ben.do("GET", "/api/overview", nil).want(t, 200, "user").data()
		if bov["trunks"] != nil {
			t.Errorf("the user sees trunks: %v", bov["trunks"])
		}
		if items := bov["devices"].([]any); len(items) != 1 || items[0].(map[string]any)["name"] != "Ben's app" {
			t.Errorf("the user's devices: %v", items)
		}
		// Without an extension and device.view: no devices at all.
		w.s.addUser(w.owner, "ada", w.sales, "user")
		ada := w.s.login("ada", "ada-password", "192.0.2.23")
		if got := ada.do("GET", "/api/overview", nil).want(t, 200, "no extension").data()["devices"]; got != nil {
			t.Errorf("devices without an extension: %v", got)
		}
	})
}
