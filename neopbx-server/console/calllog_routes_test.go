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
	"github.com/neodeskapp/neopbx/neopbx-server/live"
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

// Unseen missed calls count only ended unanswered calls directed to the
// signed-in account's own extension, mark-seen rejects other extensions'
// call ids, and calls.missed_seen goes only to that account's other devices.
func TestMissedCallsUnseenAndMarkSeen(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		ls := newLiveServer(t, db)
		owner := ls.setup()
		support := ls.department(owner, "Support")
		sales := ls.department(owner, "Sales")

		miraID := ls.addUser(owner, "mira", support, "user")
		noahID := ls.addUser(owner, "noah", sales, "user")
		ls.addUser(owner, "supmgr", support, "manager")
		ls.addUser(owner, "noext", support, "user")

		miraExt := owner.do("POST", "/api/extensions", map[string]any{"number": "201", "name": "Mira", "department_id": support, "account_id": miraID}).want(t, 201, "mira ext").data()["id"].(string)
		noahExt := owner.do("POST", "/api/extensions", map[string]any{"number": "301", "name": "Noah", "department_id": sales, "account_id": noahID}).want(t, 201, "noah ext").data()["id"].(string)

		base := time.Date(2026, 12, 7, 9, 0, 0, 0, time.UTC)
		recs := []engine.CallRecord{
			// Two missed calls to Mira.
			{ID: "mira-missed-1", Direction: engine.DirectionInbound, DepartmentID: support,
				StartedAt: base, EndedAt: base.Add(20 * time.Second),
				From: engine.Party{Number: "+493023125001"}, To: engine.Party{ExtensionID: miraExt, Number: "201"},
				Outcome: engine.OutcomeNoAnswer, EndedBy: engine.EndedByCaller},
			{ID: "mira-missed-2", Direction: engine.DirectionInternal, DepartmentID: support,
				StartedAt: base.Add(time.Minute), EndedAt: base.Add(time.Minute + 15*time.Second),
				From: engine.Party{ExtensionID: noahExt, Number: "301"}, To: engine.Party{ExtensionID: miraExt, Number: "201"},
				Outcome: engine.OutcomeNoAnswer, EndedBy: engine.EndedBySystem},
			// Answered call to Mira: not missed.
			{ID: "mira-answered", Direction: engine.DirectionInbound, DepartmentID: support,
				StartedAt: base.Add(2 * time.Minute), AnsweredAt: base.Add(2*time.Minute + 5*time.Second), EndedAt: base.Add(3 * time.Minute),
				From: engine.Party{Number: "+493023125002"}, To: engine.Party{ExtensionID: miraExt, Number: "201"},
				AnsweredBy: &engine.Party{ExtensionID: miraExt}, Outcome: engine.OutcomeAnswered, EndedBy: engine.EndedByCallee},
			// Unanswered outgoing call FROM Mira: not missed for Mira.
			{ID: "mira-outgoing", Direction: engine.DirectionOutbound, DepartmentID: support,
				StartedAt: base.Add(4 * time.Minute), EndedAt: base.Add(4*time.Minute + 10*time.Second),
				From: engine.Party{ExtensionID: miraExt, Number: "201"}, To: engine.Party{Number: "+493023125003"},
				Outcome: engine.OutcomeNoAnswer, EndedBy: engine.EndedByCaller},
			// Missed call to Noah in Sales: must not count for Mira.
			{ID: "noah-missed-1", Direction: engine.DirectionInbound, DepartmentID: sales,
				StartedAt: base.Add(5 * time.Minute), EndedAt: base.Add(5*time.Minute + 20*time.Second),
				From: engine.Party{Number: "+493023125004"}, To: engine.Party{ExtensionID: noahExt, Number: "301"},
				Outcome: engine.OutcomeNoAnswer, EndedBy: engine.EndedByCaller},
		}
		if err := db.InTx(context.Background(), func(tx *store.Tx) error { return calling.WriteCalls(context.Background(), tx, recs) }); err != nil {
			t.Fatal(err)
		}

		miraPhone := ls.login("mira", "mira-password", "192.0.2.21")
		miraWeb := ls.login("mira", "mira-password", "192.0.2.22")
		noah := ls.login("noah", "noah-password", "192.0.2.23")
		supMgr := ls.login("supmgr", "supmgr-password", "192.0.2.24")
		noExt := ls.login("noext", "noext-password", "192.0.2.25")

		// Account without an extension gets unseen 0, seen_at null.
		if got := noExt.do("GET", "/api/me/missed-calls", nil).want(t, 200, "noext").data(); got["unseen"] != float64(0) || got["seen_at"] != nil {
			t.Fatalf("noext missed calls: %v", got)
		}
		// Mira sees 2 unseen missed calls; Noah sees 1.
		if got := miraPhone.do("GET", "/api/me/missed-calls", nil).want(t, 200, "mira count").data(); got["unseen"] != float64(2) || got["seen_at"] != nil {
			t.Fatalf("mira initial missed calls: %v", got)
		}
		if got := noah.do("GET", "/api/me/missed-calls", nil).want(t, 200, "noah count").data(); got["unseen"] != float64(1) {
			t.Fatalf("noah initial missed calls: %v", got)
		}

		// Mira cannot mark Noah's call id as seen (404).
		if got := miraPhone.do("POST", "/api/me/missed-calls/seen", map[string]any{"call_id": "noah-missed-1"}); got.status != 404 {
			t.Fatalf("mira marking noah's call: %d %s", got.status, got.raw)
		}

		// Open /ws/console-events for Mira's second device, Noah, and Support manager.
		miraWebSock, _ := ls.dial(miraWeb)
		noahSock, _ := ls.dial(noah)
		supMgrSock, _ := ls.dial(supMgr)
		deadline := time.Now().Add(5 * time.Second)
		for ls.srv.Sockets().Count() < 3 && time.Now().Before(deadline) {
			time.Sleep(20 * time.Millisecond)
		}
		time.Sleep(100 * time.Millisecond)

		isMissedSeen := func(ev map[string]any) bool {
			return ev["type"] == live.TypeCallsMissedSeen
		}

		// Mark seen up to mira-missed-1: leaves mira-missed-2 unseen (unseen: 1).
		got := miraPhone.do("POST", "/api/me/missed-calls/seen", map[string]any{"call_id": "mira-missed-1"}).want(t, 200, "mark first").data()
		if got["unseen"] != float64(1) || got["seen_at"] == nil {
			t.Fatalf("after marking first: %v", got)
		}
		ev := waitLiveEvent(t, miraWebSock, 3*time.Second, isMissedSeen)
		if ev == nil {
			t.Fatal("mira's second device did not receive calls.missed_seen")
		}
		if mc := ev["missed_calls"].(map[string]any); mc["unseen"] != float64(1) {
			t.Fatalf("unexpected live missed_calls payload: %v", mc)
		}
		assertNoLiveEvent(t, noahSock, 400*time.Millisecond, isMissedSeen, "noah on mira mark-seen")
		assertNoLiveEvent(t, supMgrSock, 400*time.Millisecond, isMissedSeen, "supmgr on mira mark-seen")

		// Mark all seen with empty body -> unseen: 0; monotonic check with earlier timestamp stays 0.
		got = miraPhone.do("POST", "/api/me/missed-calls/seen", map[string]any{}).want(t, 200, "mark all").data()
		if got["unseen"] != float64(0) {
			t.Fatalf("after marking all: %v", got)
		}
		ev = waitLiveEvent(t, miraWebSock, 3*time.Second, func(ev map[string]any) bool {
			if ev["type"] != live.TypeCallsMissedSeen {
				return false
			}
			mc, _ := ev["missed_calls"].(map[string]any)
			return mc != nil && mc["unseen"] == float64(0)
		})
		if ev == nil {
			t.Fatal("mira's second device did not receive unseen:0 calls.missed_seen")
		}
		// Sending an older timestamp must not move seen_at backwards.
		got = miraPhone.do("POST", "/api/me/missed-calls/seen", map[string]any{"seen_at": base.Format("2006-01-02T15:04:05.000Z")}).want(t, 200, "older ts").data()
		if got["unseen"] != float64(0) {
			t.Fatalf("older timestamp moved seen_at backwards: %v", got)
		}
		// Noah's unseen count is untouched.
		if got := noah.do("GET", "/api/me/missed-calls", nil).want(t, 200, "noah still 1").data(); got["unseen"] != float64(1) {
			t.Fatalf("noah count changed after mira mark-seen: %v", got)
		}
	})
}
