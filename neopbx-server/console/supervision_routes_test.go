package console

import (
	"context"
	"encoding/json"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/supervisor"
)

// The routes of the call centre's live tools, through the whole pipeline
// (docs/supervisor.md). The server runs without the call engine here; the
// engine's side is tested in package monitor and the call tests.

// supervisedQueue makes a queue 801 with the agent Ben (202) and an
// account anna (role user) with extension 201.
func supervisedQueue(t *testing.T, s *server, owner *client) (queue, anna, ben string) {
	t.Helper()
	uid := s.addUser(owner, "anna", "", "user")
	anna = owner.do("POST", "/api/extensions", map[string]any{"number": "201", "name": "Anna", "account_id": uid}).want(t, 201, "anna").data()["id"].(string)
	ben = owner.do("POST", "/api/extensions", map[string]any{"number": "202", "name": "Ben"}).want(t, 201, "ben").data()["id"].(string)
	queue = owner.do("POST", "/api/queues", map[string]any{"number": "801", "name": "Support",
		"agents": []any{map[string]any{"extension_id": ben}}}).want(t, 201, "queue").data()["id"].(string)
	return queue, anna, ben
}

func TestQueueSupervisorsWatchTheirQueueAndChangeItsAgents(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		q, anna, ben := supervisedQueue(t, s, owner)
		other := owner.do("POST", "/api/queues", map[string]any{"number": "802", "name": "Sales"}).want(t, 201, "other").data()["id"].(string)
		a := s.login("anna", "anna-password", "192.0.2.181")

		// Before she is a supervisor, the queue is not hers to see.
		if r := a.do("GET", "/api/supervisor/queues/"+q, nil); r.status != 404 {
			t.Fatalf("a queue before she supervises it: %d %s", r.status, r.raw)
		}
		if items := a.do("GET", "/api/supervisor/queues", nil).want(t, 200, "none").items(); len(items) != 0 {
			t.Fatalf("queues before she supervises one: %v", items)
		}
		list := owner.do("PUT", "/api/queues/"+q+"/supervisors", map[string]any{"extension_ids": []string{anna}}).want(t, 200, "set").items()
		if len(list) != 1 || list[0].(map[string]any)["number"] != "201" {
			t.Fatalf("supervisors %v", list)
		}
		if r := owner.do("PUT", "/api/queues/"+q+"/supervisors", map[string]any{"extension_ids": []string{"999999"}}); r.status != 400 || r.code() != "queue_supervisor_invalid" {
			t.Fatalf("an unknown extension: %d %s", r.status, r.raw)
		}
		// She is no admin: she cannot change the list herself.
		if r := a.do("PUT", "/api/queues/"+q+"/supervisors", map[string]any{"extension_ids": []string{}}); r.status != 403 {
			t.Fatalf("a supervisor changing supervisors: %d %s", r.status, r.raw)
		}

		items := a.do("GET", "/api/supervisor/queues", nil).want(t, 200, "mine").items()
		if len(items) != 1 {
			t.Fatalf("queues %v", items)
		}
		it := items[0].(map[string]any)
		if it["id"] != q || it["supervised"] != true || it["may_change_agents"] != true || it["may_listen"] != true || it["waiting"] != nil {
			t.Fatalf("item %v", it)
		}
		live := a.do("GET", "/api/supervisor/queues/"+q, nil).want(t, 200, "live").data()
		agents := live["agents"].([]any)
		if live["live"] != false || len(agents) != 1 || agents[0].(map[string]any)["state"] != nil || agents[0].(map[string]any)["logged_in"] != true {
			t.Fatalf("live %v", live)
		}
		// The other queue stays closed to her.
		if r := a.do("GET", "/api/supervisor/queues/"+other, nil); r.status != 404 {
			t.Fatalf("a queue she does not supervise: %d %s", r.status, r.raw)
		}
		if r := a.do("PATCH", "/api/supervisor/queues/"+other+"/agents/"+ben, map[string]any{"logged_in": false}); r.status != 404 {
			t.Fatalf("an agent of another queue: %d %s", r.status, r.raw)
		}
		got := a.do("PATCH", "/api/supervisor/queues/"+q+"/agents/"+ben, map[string]any{"logged_in": false, "on_break": true}).want(t, 200, "agent").data()
		if got["logged_in"] != false || got["on_break"] != true {
			t.Fatalf("agent %v", got)
		}
		if r := a.do("PATCH", "/api/supervisor/queues/"+q+"/agents/"+anna, map[string]any{"logged_in": true}); r.status != 404 || r.code() != "queue_not_an_agent" {
			t.Fatalf("someone who is no agent: %d %s", r.status, r.raw)
		}
		if r := a.do("PATCH", "/api/supervisor/queues/"+q+"/agents/"+ben, map[string]any{}); r.status != 400 {
			t.Fatalf("an empty change: %d %s", r.status, r.raw)
		}
		log := owner.do("GET", "/api/audit-log?limit=50", nil).want(t, 200, "audit").raw
		for _, action := range []string{"queue.supervisors_updated", "queue.agent_logged_out", "queue.break_started"} {
			if !strings.Contains(string(log), `"`+action+`"`) {
				t.Errorf("no audit entry %s", action)
			}
		}
		// Removing her ends it.
		owner.do("PUT", "/api/queues/"+q+"/supervisors", map[string]any{"extension_ids": []string{}}).want(t, 200, "clear")
		if r := a.do("GET", "/api/supervisor/queues/"+q, nil); r.status != 404 {
			t.Fatalf("after she was removed: %d %s", r.status, r.raw)
		}
	})
}

func TestQueueSupervisorRoutesKeepDepartmentsApart(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		q, _, _ := supervisedQueue(t, s, owner)
		sales := s.department(owner, "Sales")
		s.addUser(owner, "gina", sales, "group_admin")
		gina := s.login("gina", "gina-password", "192.0.2.182")
		for _, req := range []struct{ method, path string }{
			{"GET", "/api/queues/" + q + "/supervisors"}, {"PUT", "/api/queues/" + q + "/supervisors"},
			{"GET", "/api/supervisor/queues/" + q},
		} {
			var body any
			if req.method == "PUT" {
				body = map[string]any{"extension_ids": []string{}}
			}
			if r := gina.do(req.method, req.path, body); r.status != 404 {
				t.Errorf("%s %s of another department: %d %s", req.method, req.path, r.status, r.raw)
			}
		}
		board := owner.do("POST", "/api/wallboards", map[string]any{"name": "Floor", "department_id": defaultDepartment(t, owner), "queue_ids": []string{q}}).
			want(t, 201, "board").data()["id"].(string)
		for _, path := range []string{"/api/wallboards/" + board, "/api/wallboards/" + board + "/live"} {
			if r := gina.do("GET", path, nil); r.status != 404 {
				t.Errorf("GET %s of another department: %d %s", path, r.status, r.raw)
			}
		}
		if items := gina.do("GET", "/api/wallboards", nil).want(t, 200, "list").items(); len(items) != 0 {
			t.Errorf("another department's boards: %v", items)
		}
		// A board of her department may not show another department's queue.
		if r := gina.do("POST", "/api/wallboards", map[string]any{"name": "Mine", "department_id": sales, "queue_ids": []string{q}}); r.status != 400 || r.code() != "wallboard_queues_invalid" {
			t.Errorf("a board with another department's queue: %d %s", r.status, r.raw)
		}
		// A queue that moves to another department leaves the board: those
		// who watch the board may not see it any more.
		if got := owner.do("GET", "/api/wallboards/"+board+"/live", nil).want(t, 200, "before the move").data(); len(got["queues"].([]any)) != 1 {
			t.Fatalf("board before the move %v", got)
		}
		owner.do("PATCH", "/api/queues/"+q, map[string]any{"department_id": sales}).want(t, 200, "move")
		if got := owner.do("GET", "/api/wallboards/"+board+"/live", nil).want(t, 200, "after the move").data(); len(got["queues"].([]any)) != 0 {
			t.Errorf("a queue of another department on the board: %v", got["queues"])
		}
	})
}

func TestWallboardsAndTheirKioskLink(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		q, anna, _ := supervisedQueue(t, s, owner)
		dept := defaultDepartment(t, owner)
		b := owner.do("POST", "/api/wallboards", map[string]any{"name": "Support floor", "department_id": dept, "queue_ids": []string{q}}).want(t, 201, "create").data()
		id := b["id"].(string)
		if b["kiosk"] != false || b["may_edit"] != true || len(b["queue_ids"].([]any)) != 1 {
			t.Fatalf("board %v", b)
		}
		for _, bad := range []map[string]any{
			{"name": "", "department_id": dept, "queue_ids": []string{q}},
			{"name": "Empty", "department_id": dept, "queue_ids": []string{}},
			{"name": "Twice", "department_id": dept, "queue_ids": []string{q, q}},
		} {
			if r := owner.do("POST", "/api/wallboards", bad); r.status != 400 {
				t.Errorf("%v: %d %s", bad, r.status, r.raw)
			}
		}
		upd := owner.do("PATCH", "/api/wallboards/"+id, map[string]any{"name": "Support"}).want(t, 200, "update").data()
		if upd["name"] != "Support" {
			t.Fatalf("updated %v", upd)
		}
		board := owner.do("GET", "/api/wallboards/"+id+"/live", nil).want(t, 200, "live").data()
		if board["live"] != false || board["name"] != "Support" || len(board["queues"].([]any)) != 1 {
			t.Fatalf("live board %v", board)
		}

		// A browser session needs a step-up for the kiosk link.
		if r := owner.do("POST", "/api/wallboards/"+id+"/kiosk-link", nil); r.status != 403 || r.code() != "step_up_required" {
			t.Fatalf("kiosk link without a step-up: %d %s", r.status, r.raw)
		}
		owner.stepUp(ownerPassword)
		link := owner.do("POST", "/api/wallboards/"+id+"/kiosk-link", nil).want(t, 200, "kiosk").data()
		token := link["token"].(string)
		if !strings.HasPrefix(token, supervisor.KioskPrefix) || link["path"] != "/kiosk#"+token {
			t.Fatalf("link %v", link)
		}
		kiosk := s.client("192.0.2.190")
		kiosk.headers["X-NeoPBX-Kiosk"] = token
		if got := kiosk.do("GET", "/api/kiosk/wallboard", nil).want(t, 200, "kiosk board").data(); got["name"] != "Support" {
			t.Fatalf("kiosk board %v", got)
		}
		// The token reads that board and nothing else.
		if r := kiosk.do("GET", "/api/wallboards/"+id, nil); r.status != 401 {
			t.Fatalf("the kiosk token on another route: %d %s", r.status, r.raw)
		}
		// The token with its last two characters changed; a random token
		// can end in 00 itself.
		changed := token[:len(token)-2] + "00"
		if changed == token {
			changed = token[:len(token)-2] + "ff"
		}
		for _, bad := range []string{"", "npk_nothing", changed} {
			kiosk.headers["X-NeoPBX-Kiosk"] = bad
			if r := kiosk.do("GET", "/api/kiosk/wallboard", nil); r.status != 401 || r.code() != "kiosk_token_invalid" {
				t.Fatalf("token %q: %d %s", bad, r.status, r.raw)
			}
		}
		// A new link replaces the old one.
		second := owner.do("POST", "/api/wallboards/"+id+"/kiosk-link", nil).want(t, 200, "again").data()["token"].(string)
		kiosk.headers["X-NeoPBX-Kiosk"] = token
		if r := kiosk.do("GET", "/api/kiosk/wallboard", nil); r.status != 401 {
			t.Fatalf("the replaced token: %d %s", r.status, r.raw)
		}
		got := owner.do("GET", "/api/wallboards/"+id, nil).want(t, 200, "get").data()
		if got["kiosk"] != true || got["kiosk_hint"] != second[4:16] || got["kiosk_created_at"] == nil {
			t.Fatalf("board with a link %v", got)
		}
		// The queue's supervisor sees the board; nobody else without
		// queue.view does.
		owner.do("PUT", "/api/queues/"+q+"/supervisors", map[string]any{"extension_ids": []string{anna}}).want(t, 200, "sup")
		a := s.login("anna", "anna-password", "192.0.2.183")
		if items := a.do("GET", "/api/wallboards", nil).want(t, 200, "anna list").items(); len(items) != 1 || items[0].(map[string]any)["may_edit"] != false {
			t.Fatalf("the supervisor's boards: %v", items)
		}
		a.do("GET", "/api/wallboards/"+id+"/live", nil).want(t, 200, "anna live")
		if r := a.do("PATCH", "/api/wallboards/"+id, map[string]any{"name": "Mine"}); r.status != 403 {
			t.Fatalf("a supervisor changing the board: %d %s", r.status, r.raw)
		}
		s.addUser(owner, "carl", "", "user")
		c := s.login("carl", "carl-password", "192.0.2.184")
		if r := c.do("GET", "/api/wallboards/"+id+"/live", nil); r.status != 404 {
			t.Fatalf("someone else: %d %s", r.status, r.raw)
		}
		owner.do("DELETE", "/api/wallboards/"+id+"/kiosk-link", nil).want(t, 200, "revoke")
		kiosk.headers["X-NeoPBX-Kiosk"] = second
		if r := kiosk.do("GET", "/api/kiosk/wallboard", nil); r.status != 401 {
			t.Fatalf("the revoked token: %d %s", r.status, r.raw)
		}
		owner.do("DELETE", "/api/wallboards/"+id, nil).want(t, 200, "delete")
		if r := owner.do("GET", "/api/wallboards/"+id, nil); r.status != 404 || r.code() != "wallboard_not_found" {
			t.Fatalf("deleted board: %d %s", r.status, r.raw)
		}
		log := string(owner.do("GET", "/api/audit-log?limit=100", nil).want(t, 200, "audit").raw)
		for _, action := range []string{"wallboard.created", "wallboard.updated", "wallboard.kiosk_link_created", "wallboard.kiosk_link_revoked", "wallboard.deleted"} {
			if !strings.Contains(log, `"`+action+`"`) {
				t.Errorf("no audit entry %s", action)
			}
		}
		if strings.Contains(log, second) || strings.Contains(log, token) {
			t.Error("a kiosk token is in the audit log")
		}
	})
}

func TestListenInNeedsTheEngineAnExtensionAndAMode(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		_, _, _ = supervisedQueue(t, s, owner)
		if r := owner.do("POST", "/api/calls/c1/monitor", map[string]any{"mode": "spy"}); r.status != 400 || r.code() != "monitor_mode_invalid" {
			t.Fatalf("an unknown mode: %d %s", r.status, r.raw)
		}
		if r := owner.do("POST", "/api/calls/c1/monitor", map[string]any{"mode": "listen"}); r.status != 409 || r.code() != "monitor_no_extension" {
			t.Fatalf("without an extension: %d %s", r.status, r.raw)
		}
		a := s.login("anna", "anna-password", "192.0.2.185")
		if r := a.do("POST", "/api/calls/c1/monitor", map[string]any{"mode": "listen"}); r.status != 409 || r.code() != "asterisk_off" {
			t.Fatalf("without the engine: %d %s", r.status, r.raw)
		}
		if items := a.do("GET", "/api/monitor/sessions", nil).want(t, 200, "sessions").items(); len(items) != 0 {
			t.Fatalf("sessions %v", items)
		}
		if r := a.do("PATCH", "/api/monitor/sessions/c2", map[string]any{"mode": "barge"}); r.status != 409 || r.code() != "asterisk_off" {
			t.Fatalf("a mode without the engine: %d %s", r.status, r.raw)
		}
		if r := a.do("POST", "/api/calls/c1/divert", map[string]any{"number": "201"}); r.status != 404 {
			t.Fatalf("divert without the engine: %d %s", r.status, r.raw)
		}
	})
}

func TestListenInSettingsNeedAStepUp(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		if got := owner.do("GET", "/api/settings/monitor", nil).want(t, 200, "get").data(); got["tone"] != false {
			t.Fatalf("default %v", got)
		}
		if r := owner.do("PATCH", "/api/settings/monitor", map[string]any{"tone": true}); r.status != 403 || r.code() != "step_up_required" {
			t.Fatalf("without a step-up: %d %s", r.status, r.raw)
		}
		owner.stepUp(ownerPassword)
		if got := owner.do("PATCH", "/api/settings/monitor", map[string]any{"tone": true}).want(t, 200, "set").data(); got["tone"] != true {
			t.Fatalf("set %v", got)
		}
		if got := owner.do("GET", "/api/settings/monitor", nil).want(t, 200, "again").data(); got["tone"] != true {
			t.Fatalf("saved %v", got)
		}
		if r := owner.do("PATCH", "/api/settings/monitor", map[string]any{}); r.status != 400 {
			t.Fatalf("an empty change: %d %s", r.status, r.raw)
		}
		s.addUser(owner, "mia", "", "manager")
		mia := s.login("mia", "mia-password", "192.0.2.186")
		if r := mia.do("GET", "/api/settings/monitor", nil); r.status != 403 {
			t.Fatalf("a manager reads server settings: %d %s", r.status, r.raw)
		}
		if !strings.Contains(string(owner.do("GET", "/api/audit-log?limit=20", nil).want(t, 200, "audit").raw), `"settings.monitor_updated"`) {
			t.Error("no audit entry settings.monitor_updated")
		}
	})
}

func TestSwitchboardShowsTheExtensionsAndTheAgentsQueues(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		uid := s.addUser(owner, "rita", "", "receptionist")
		rita := owner.do("POST", "/api/extensions", map[string]any{"number": "200", "name": "Rita", "account_id": uid}).want(t, 201, "rita").data()["id"].(string)
		owner.do("POST", "/api/queues", map[string]any{"number": "801", "name": "Support",
			"agents": []any{map[string]any{"extension_id": rita}}}).want(t, 201, "queue")
		r := s.login("rita", "rita-password", "192.0.2.187")
		sb := r.do("GET", "/api/switchboard", nil).want(t, 200, "switchboard").data()
		own := sb["own_extension"].(map[string]any)
		if own["number"] != "200" || sb["live"] != false || len(sb["waiting"].([]any)) != 0 {
			t.Fatalf("switchboard %v", sb)
		}
		exts := sb["extensions"].([]any)
		if len(exts) != 1 || exts[0].(map[string]any)["number"] != "200" || len(exts[0].(map[string]any)["calls"].([]any)) != 0 {
			t.Fatalf("extensions %v", exts)
		}
		agent := sb["agent"].(map[string]any)
		qs := agent["queues"].([]any)
		if agent["on_break"] != false || len(qs) != 1 || qs[0].(map[string]any)["number"] != "801" || qs[0].(map[string]any)["logged_in"] != true {
			t.Fatalf("agent %v", agent)
		}
		// Someone without an extension sees the board without an agent part.
		sb = owner.do("GET", "/api/switchboard", nil).want(t, 200, "owner").data()
		if sb["own_extension"] != nil || sb["agent"] != nil {
			t.Fatalf("owner's switchboard %v", sb)
		}
	})
}

func TestEverySupervisorRefusalHasItsText(t *testing.T) {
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
	for _, err := range []error{supervisor.ErrWallboardNotFound, supervisor.ErrWallboardName, supervisor.ErrWallboardQueues,
		supervisor.ErrSupervisorInvalid, supervisor.ErrKioskInvalid, supervisor.ErrNoExtension} {
		p, _ := calling.AsProblem(err)
		if en.APIErrors[p.Code] == "" {
			t.Errorf("no text for %s", p.Code)
		}
	}
	for _, code := range []string{"monitor_no_device", "monitor_not_allowed", "monitor_emergency", "call_not_waiting", "monitor_mode_invalid"} {
		if en.APIErrors[code] == "" {
			t.Errorf("no text for %s", code)
		}
	}
}

// TestSupervisorLiveBoardEnforcesPermissionsDepartmentsAndCompanies proves
// GET /api/supervisor/live refuses plain users, scopes queues, ring groups,
// parking slots and agents across two departments and two companies in
// multi-company mode, and respects panel access levels.
func TestSupervisorLiveBoardEnforcesPermissionsDepartmentsAndCompanies(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		deptA := defaultDepartment(t, owner)
		deptB := s.department(owner, "Company B")

		// Accounts in both departments.
		plainID := s.addUser(owner, "plain", deptA, "user")
		supID := s.addUser(owner, "qsup", deptA, "user")
		mgrAID := s.addUser(owner, "mgra", deptA, "manager")
		mgrBID := s.addUser(owner, "mgrb", deptB, "manager")

		extPlain := owner.do("POST", "/api/extensions", map[string]any{"number": "201", "name": "Plain User", "department_id": deptA, "account_id": plainID}).want(t, 201, "ext plain").data()["id"].(string)
		extSup := owner.do("POST", "/api/extensions", map[string]any{"number": "202", "name": "Queue Sup", "department_id": deptA, "account_id": supID}).want(t, 201, "ext sup").data()["id"].(string)
		extMgrA := owner.do("POST", "/api/extensions", map[string]any{"number": "203", "name": "Manager A", "department_id": deptA, "account_id": mgrAID}).want(t, 201, "ext mgrA").data()["id"].(string)
		extMgrB := owner.do("POST", "/api/extensions", map[string]any{"number": "301", "name": "Manager B", "department_id": deptB, "account_id": mgrBID}).want(t, 201, "ext mgrB").data()["id"].(string)

		// Queues, ring groups and parking slots in both departments.
		qA := owner.do("POST", "/api/queues", map[string]any{
			"number": "701", "name": "Support A", "department_id": deptA,
			"agents": []any{map[string]any{"extension_id": extPlain}},
		}).want(t, 201, "qA").data()["id"].(string)
		owner.do("POST", "/api/queues", map[string]any{
			"number": "702", "name": "Other A", "department_id": deptA,
			"agents": []any{map[string]any{"extension_id": extMgrA}},
		}).want(t, 201, "qA2")
		owner.do("POST", "/api/queues", map[string]any{
			"number": "801", "name": "Support B", "department_id": deptB,
			"agents": []any{map[string]any{"extension_id": extMgrB}},
		}).want(t, 201, "qB")
		owner.do("PUT", "/api/queues/"+qA+"/supervisors", map[string]any{"extension_ids": []string{extSup}}).want(t, 200, "set sup")

		owner.do("POST", "/api/ring-groups", map[string]any{
			"number": "601", "name": "Front A", "department_id": deptA, "member_ids": []string{extPlain},
		}).want(t, 201, "rgA")
		owner.do("POST", "/api/ring-groups", map[string]any{
			"number": "602", "name": "Front B", "department_id": deptB, "member_ids": []string{extMgrB},
		}).want(t, 201, "rgB")

		owner.do("POST", "/api/park-slots", map[string]any{"number": "70", "name": "Lot A", "department_id": deptA}).want(t, 201, "slotA")
		owner.do("POST", "/api/park-slots", map[string]any{"number": "71", "name": "Lot B", "department_id": deptB}).want(t, 201, "slotB")

		// 1. Plain user without supervisor role or supervised queue gets 403.
		plain := s.login("plain", "plain-password", "192.0.2.210")
		if r := plain.do("GET", "/api/supervisor/live", nil); r.status != 403 {
			t.Fatalf("plain user on live board: %d %s", r.status, r.raw)
		}

		// 2. Plain user who supervises qA sees ONLY qA and its agent (extPlain),
		// never qA2, qB, ring groups, parking slots or unrelated extensions.
		qsup := s.login("qsup", "qsup-password", "192.0.2.211")
		supBoard := qsup.do("GET", "/api/supervisor/live", nil).want(t, 200, "qsup board").data()
		supSecs := supBoard["sections"].(map[string]any)
		if supSecs["queues"] != true || supSecs["agents"] != true || supSecs["calls"] != false || supSecs["parking"] != false || supSecs["ring_groups"] != false {
			t.Fatalf("qsup sections %v", supSecs)
		}
		supQueues := supBoard["queues"].([]any)
		if len(supQueues) != 1 || supQueues[0].(map[string]any)["name"] != "Support A" {
			t.Fatalf("qsup queues %v", supQueues)
		}
		supAgents := supBoard["agents"].([]any)
		if len(supAgents) != 1 || supAgents[0].(map[string]any)["number"] != "201" {
			t.Fatalf("qsup agents %v", supAgents)
		}
		if len(supBoard["ring_groups"].([]any)) != 0 || len(supBoard["park_slots"].([]any)) != 0 {
			t.Fatalf("qsup saw ring groups or park slots: %v", supBoard)
		}

		// 3. Manager of Dept A sees ONLY Dept A's queues, ring groups and parking slots.
		mgrA := s.login("mgra", "mgra-password", "192.0.2.212")
		mgrB := s.login("mgrb", "mgrb-password", "192.0.2.213")
		namesOf := func(list []any) []string {
			out := make([]string, 0, len(list))
			for _, it := range list {
				out = append(out, it.(map[string]any)["name"].(string))
			}
			return out
		}
		bA := mgrA.do("GET", "/api/supervisor/live", nil).want(t, 200, "mgrA board").data()
		if got := strings.Join(namesOf(bA["queues"].([]any)), ","); got != "Support A,Other A" {
			t.Errorf("mgrA queues: %s", got)
		}
		if got := strings.Join(namesOf(bA["ring_groups"].([]any)), ","); got != "Front A" {
			t.Errorf("mgrA ring groups: %s", got)
		}
		if got := strings.Join(namesOf(bA["park_slots"].([]any)), ","); got != "Lot A" {
			t.Errorf("mgrA park slots: %s", got)
		}
		if strings.Contains(string(mgrA.do("GET", "/api/supervisor/live", nil).raw), "Support B") {
			t.Error("mgrA response mentions Support B")
		}

		// 4. Multi-company mode: departments become separate companies; even presence
		// must never cross between Company A and Company B.
		if _, err := db.Exec(context.Background(), `INSERT INTO server_config (key, value, updated_at) VALUES (?, '1', ?)`,
			access.MultiCompanyKey, store.TimeValue(time.Now())); err != nil {
			t.Fatal(err)
		}
		bAMulti := mgrA.do("GET", "/api/supervisor/live", nil).want(t, 200, "mgrA multi").data()
		for _, a := range bAMulti["agents"].([]any) {
			if a.(map[string]any)["number"] == "301" {
				t.Errorf("mgrA saw Company B extension 301 in multi-company mode: %v", bAMulti["agents"])
			}
		}
		bBMulti := mgrB.do("GET", "/api/supervisor/live", nil).want(t, 200, "mgrB multi").data()
		if got := strings.Join(namesOf(bBMulti["queues"].([]any)), ","); got != "Support B" {
			t.Errorf("mgrB queues in multi-company: %s", got)
		}
		if got := strings.Join(namesOf(bBMulti["ring_groups"].([]any)), ","); got != "Front B" {
			t.Errorf("mgrB ring groups in multi-company: %s", got)
		}
		if got := strings.Join(namesOf(bBMulti["park_slots"].([]any)), ","); got != "Lot B" {
			t.Errorf("mgrB park slots in multi-company: %s", got)
		}
		for _, a := range bBMulti["agents"].([]any) {
			num := a.(map[string]any)["number"].(string)
			if num == "201" || num == "202" || num == "203" {
				t.Errorf("mgrB saw Company A extension %s in multi-company mode", num)
			}
		}

		// 5. Panel access cap: stripping queues and live_calls leaves only parking visible.
		if err := db.InTx(context.Background(), func(tx *store.Tx) error {
			uid, _ := strconv.ParseInt(mgrBID, 10, 64)
			return access.SetPanelRows(context.Background(), tx, access.AccountSubject(uid), map[string]string{
				"live_calls":  "none",
				"queues":      "none",
				"ring_groups": "none",
				"parking":     "read",
			})
		}); err != nil {
			t.Fatal(err)
		}
		bBCapped := mgrB.do("GET", "/api/supervisor/live", nil).want(t, 200, "mgrB capped").data()
		secsCapped := bBCapped["sections"].(map[string]any)
		if secsCapped["calls"] != false || secsCapped["queues"] != false || secsCapped["ring_groups"] != false || secsCapped["parking"] != true {
			t.Fatalf("mgrB capped sections: %v", secsCapped)
		}
		if len(bBCapped["queues"].([]any)) != 0 || len(bBCapped["ring_groups"].([]any)) != 0 {
			t.Errorf("mgrB capped saw queues or ring groups: %v", bBCapped)
		}
		if len(bBCapped["park_slots"].([]any)) != 1 {
			t.Errorf("mgrB capped park slots: %v", bBCapped["park_slots"])
		}
	})
}
