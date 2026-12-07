package console

import (
	"context"
	"encoding/json"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/events"
	"github.com/neodeskapp/neopbx/neopbx-server/live"
	"github.com/neodeskapp/neopbx/neopbx-server/queues"
	"github.com/neodeskapp/neopbx/neopbx-server/queues/queuestore"
	"github.com/neodeskapp/neopbx/neopbx-server/supervisor"
)

// The routes of the call queues, through the whole pipeline.

func TestQueuesAreMadeChangedAndDeletedWithTheirAgents(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		a := owner.do("POST", "/api/extensions", map[string]any{"number": "201", "name": "Anna"}).want(t, 201, "ext").data()["id"].(string)
		b := owner.do("POST", "/api/extensions", map[string]any{"number": "202", "name": "Ben"}).want(t, 201, "ext").data()["id"].(string)
		q := owner.do("POST", "/api/queues", map[string]any{
			"number": "801", "name": "Support", "strategy": "round_robin", "wrap_up_seconds": 15,
			"agents": []any{map[string]any{"extension_id": a}, map[string]any{"extension_id": b, "skill": 2, "logged_in": false}},
		}).want(t, 201, "create").data()
		id := q["id"].(string)
		if q["strategy"] != "round_robin" || q["ring_seconds"] != float64(20) || q["stats_reset"] != "daily" ||
			q["timeout_destination"] != nil || len(q["agents"].([]any)) != 2 {
			t.Fatalf("queue %v", q)
		}
		second := q["agents"].([]any)[1].(map[string]any)
		if second["number"] != "202" || second["skill"] != float64(2) || second["logged_in"] != false {
			t.Fatalf("agent %v", second)
		}
		// The number is taken in the number space.
		if a := owner.do("POST", "/api/extensions", map[string]any{"number": "801", "name": "Clash"}); a.code() != "number_taken" {
			t.Fatalf("an extension on the queue's number: %d %s", a.status, a.raw)
		}
		if got := owner.do("GET", "/api/numbers/801", nil).want(t, 200, "lookup").data(); got["free"] != false {
			t.Fatalf("lookup %v", got)
		}
		// Nor a queue on an extension's number.
		if a := owner.do("POST", "/api/queues", map[string]any{"number": "201", "name": "Clash"}); a.status != 409 || a.code() != "number_taken" {
			t.Fatalf("a queue on an extension's number: %d %s", a.status, a.raw)
		}
		if a := owner.do("POST", "/api/queues", map[string]any{"number": "801", "name": "Twin"}); a.status != 409 || a.code() != "number_taken" {
			t.Fatalf("a queue on another queue's number: %d %s", a.status, a.raw)
		}
		upd := owner.do("PATCH", "/api/queues/"+id, map[string]any{
			"name": "Support line", "timeout_destination": map[string]any{"kind": "extension", "id": a},
			"agents": []any{map[string]any{"extension_id": b}},
		}).want(t, 200, "update").data()
		if upd["name"] != "Support line" || upd["timeout_destination"].(map[string]any)["id"] != a || len(upd["agents"].([]any)) != 1 ||
			upd["agents"].([]any)[0].(map[string]any)["logged_in"] != false || upd["wrap_up_seconds"] != float64(15) {
			t.Fatalf("updated %v", upd)
		}
		cleared := owner.do("PATCH", "/api/queues/"+id, map[string]any{"timeout_destination": nil}).want(t, 200, "clear").data()
		if cleared["timeout_destination"] != nil {
			t.Fatalf("cleared %v", cleared)
		}
		list := owner.do("GET", "/api/queues?q=support", nil).want(t, 200, "list")
		items := list.items()
		if len(items) != 1 || items[0].(map[string]any)["live"] != nil {
			t.Fatalf("list %s", list.raw)
		}
		owner.do("DELETE", "/api/queues/"+id, nil).want(t, 200, "delete")
		if a := owner.do("GET", "/api/queues/"+id, nil); a.status != 404 || a.code() != "queue_not_found" {
			t.Fatalf("deleted queue: %d %s", a.status, a.raw)
		}
		if got := owner.do("GET", "/api/numbers/801", nil).want(t, 200, "lookup").data(); got["free"] != true {
			t.Fatalf("the number stays taken: %v", got)
		}
		log := owner.do("GET", "/api/audit-log?limit=50", nil).want(t, 200, "audit")
		for _, action := range []string{"queue.created", "queue.updated", "queue.deleted"} {
			if !strings.Contains(string(log.raw), `"`+action+`"`) {
				t.Errorf("no audit entry %s", action)
			}
		}
	})
}

func TestQueueSettingsAreChecked(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		ext := owner.do("POST", "/api/extensions", map[string]any{"number": "201", "name": "Anna"}).want(t, 201, "ext").data()["id"].(string)
		cases := []struct {
			body map[string]any
			code string
		}{
			{map[string]any{"strategy": "loudest"}, "queue_strategy_invalid"},
			{map[string]any{"ring_seconds": 2}, "queue_timing_invalid"},
			{map[string]any{"position_interval_seconds": 5}, "queue_timing_invalid"},
			{map[string]any{"comfort_prompts": []string{"Not a prompt"}}, "queue_prompt_invalid"},
			{map[string]any{"callback": "offer", "callback_key": "22"}, "queue_callback_invalid"},
			{map[string]any{"priority_callers": []string{"+49*30*"}}, "queue_pattern_invalid"},
			{map[string]any{"agents": []any{map[string]any{"extension_id": ext}, map[string]any{"extension_id": ext}}}, "queue_agent_invalid"},
			{map[string]any{"agents": []any{map[string]any{"extension_id": ext, "skill": 6}}}, "queue_agent_invalid"},
			{map[string]any{"agents": []any{map[string]any{"extension_id": "999999"}}}, "queue_agent_invalid"},
			{map[string]any{"music_class": "Jazz Night"}, "queue_music_invalid"},
			{map[string]any{"language": "german"}, "queue_language_invalid"},
			{map[string]any{"full_destination": map[string]any{"kind": "extension", "id": "999999"}}, "destination_invalid"},
			{map[string]any{"number": "110"}, "number_invalid"},
			{map[string]any{"name": ""}, "name_invalid"},
		}
		for _, tc := range cases {
			body := map[string]any{"number": "801", "name": "Support"}
			for k, v := range tc.body {
				body[k] = v
			}
			if a := owner.do("POST", "/api/queues", body); a.status != 400 || a.code() != tc.code {
				t.Errorf("%v: %d %s, want %s", tc.body, a.status, a.raw, tc.code)
			}
		}
	})
}

func TestQueuesThatWouldLoopAreRefused(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		q1 := owner.do("POST", "/api/queues", map[string]any{"number": "801", "name": "First"}).want(t, 201, "q1").data()["id"].(string)
		q2 := owner.do("POST", "/api/queues", map[string]any{"number": "802", "name": "Second",
			"no_agents_destination": map[string]any{"kind": "queue", "id": q1}}).want(t, 201, "q2").data()["id"].(string)
		if a := owner.do("PATCH", "/api/queues/"+q1, map[string]any{"full_destination": map[string]any{"kind": "queue", "id": q2}}); a.code() != "queue_loop" {
			t.Fatalf("a loop of two queues: %d %s", a.status, a.raw)
		}
		if a := owner.do("PATCH", "/api/queues/"+q1, map[string]any{"timeout_destination": map[string]any{"kind": "queue", "id": q1}}); a.code() != "queue_loop" {
			t.Fatalf("a queue into itself: %d %s", a.status, a.raw)
		}
		// Deleting q1 clears q2's destination.
		owner.do("DELETE", "/api/queues/"+q1, nil).want(t, 200, "delete")
		if got := owner.do("GET", "/api/queues/"+q2, nil).want(t, 200, "q2").data(); got["no_agents_destination"] != nil {
			t.Fatalf("q2 still points at the deleted queue: %v", got)
		}
	})
}

func TestADIDCanSendCallsToAQueue(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		q := owner.do("POST", "/api/queues", map[string]any{"number": "801", "name": "Support"}).want(t, 201, "queue").data()["id"].(string)
		trunk := owner.do("POST", "/api/trunks", map[string]any{"name": "Carrier", "template_id": "generic", "transport": "udp",
			"settings": map[string]any{"mode": "address", "host": "192.0.2.10"}}).want(t, 201, "trunk").data()["id"].(string)
		did := owner.do("POST", "/api/dids", map[string]any{"number": "+493023125100", "trunk_id": trunk,
			"destination": map[string]any{"kind": "queue", "id": q}}).want(t, 201, "did").data()
		if did["destination"].(map[string]any)["kind"] != "queue" {
			t.Fatalf("did %v", did)
		}
		owner.do("DELETE", "/api/queues/"+q, nil).want(t, 200, "delete")
		if got := owner.do("GET", "/api/dids/"+did["id"].(string), nil).want(t, 200, "did").data(); got["destination"] != nil {
			t.Fatalf("the DID still points at the deleted queue: %v", got)
		}
	})
}

func TestQueueRoutesKeepDepartmentsApart(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		sales := s.department(owner, "Sales")
		s.addUser(owner, "gina", sales, "group_admin")
		gina := s.login("gina", "gina-password", "192.0.2.171")
		other := owner.do("POST", "/api/queues", map[string]any{"number": "801", "name": "Head office"}).want(t, 201, "owner").data()["id"].(string)
		mine := gina.do("POST", "/api/queues", map[string]any{"number": "802", "name": "Sales", "department_id": sales}).want(t, 201, "own").data()["id"].(string)
		for _, req := range []struct{ method, path string }{
			{"GET", "/api/queues/" + other}, {"PATCH", "/api/queues/" + other}, {"DELETE", "/api/queues/" + other},
			{"GET", "/api/queues/" + other + "/live"},
		} {
			var body any
			if req.method == "PATCH" {
				body = map[string]any{"name": "Taken over"}
			}
			if a := gina.do(req.method, req.path, body); a.status != 404 {
				t.Errorf("%s %s of another department: %d %s", req.method, req.path, a.status, a.raw)
			}
		}
		list := gina.do("GET", "/api/queues", nil).want(t, 200, "list").items()
		if len(list) != 1 || list[0].(map[string]any)["id"] != mine {
			t.Errorf("the group admin lists %v", list)
		}
		// A group admin has no queue.agents: logging agents in for others is refused.
		if a := gina.do("PATCH", "/api/queues/"+mine+"/agents/1", map[string]any{"logged_in": true}); a.status != 403 {
			t.Errorf("queue.agents without the permission: %d %s", a.status, a.raw)
		}
		// Without the engine the live state answers asterisk_off.
		if a := gina.do("GET", "/api/queues/"+mine+"/live", nil); a.status != 409 || a.code() != "asterisk_off" {
			t.Errorf("live without the engine: %d %s", a.status, a.raw)
		}
	})
}

func TestAgentsLogInAndOutAndTakeABreak(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		uid := s.addUser(owner, "anna", "", "user")
		ext := owner.do("POST", "/api/extensions", map[string]any{"number": "201", "name": "Anna", "account_id": uid}).want(t, 201, "ext").data()["id"].(string)
		q1 := owner.do("POST", "/api/queues", map[string]any{"number": "801", "name": "Support",
			"agents": []any{map[string]any{"extension_id": ext}}}).want(t, 201, "q1").data()["id"].(string)
		owner.do("POST", "/api/queues", map[string]any{"number": "802", "name": "Sales",
			"agents": []any{map[string]any{"extension_id": ext, "logged_in": false}}}).want(t, 201, "q2")
		anna := s.login("anna", "anna-password", "192.0.2.172")

		mine := anna.do("GET", "/api/me/queues", nil).want(t, 200, "mine").items()
		if len(mine) != 2 || mine[0].(map[string]any)["logged_in"] != true || mine[1].(map[string]any)["logged_in"] != false ||
			mine[0].(map[string]any)["state"] != nil {
			t.Fatalf("my queues %v", mine)
		}
		got := anna.do("PATCH", "/api/me/queues/"+q1, map[string]any{"logged_in": false}).want(t, 200, "logout").data()
		if got["logged_in"] != false || got["queue_id"] != q1 {
			t.Fatalf("after logout %v", got)
		}
		agent := anna.do("PATCH", "/api/me/agent", map[string]any{"logged_in": true, "on_break": true}).want(t, 200, "agent").data()
		if agent["queues"] != float64(2) || agent["logged_in_queues"] != float64(2) || agent["on_break"] != true || agent["break_started_at"] == nil {
			t.Fatalf("agent %v", agent)
		}
		agent = anna.do("PATCH", "/api/me/agent", map[string]any{"on_break": false}).want(t, 200, "break off").data()
		if agent["on_break"] != false || agent["break_started_at"] != nil {
			t.Fatalf("agent %v", agent)
		}
		// Someone who is no agent of a queue cannot log into it.
		other := owner.do("POST", "/api/queues", map[string]any{"number": "803", "name": "Other"}).want(t, 201, "q3").data()["id"].(string)
		if a := anna.do("PATCH", "/api/me/queues/"+other, map[string]any{"logged_in": true}); a.status != 404 || a.code() != "queue_not_an_agent" {
			t.Fatalf("login into a queue one is no agent of: %d %s", a.status, a.raw)
		}
		// A supervisor logs her out.
		sup := owner.do("PATCH", "/api/queues/"+q1+"/agents/"+ext, map[string]any{"logged_in": false}).want(t, 200, "supervisor").data()
		if sup["logged_in"] != false {
			t.Fatalf("supervisor %v", sup)
		}
		// An account without an extension has no queues.
		if a := owner.do("GET", "/api/me/queues", nil); a.status != 409 || a.code() != "queue_no_extension" {
			t.Fatalf("own queues without an extension: %d %s", a.status, a.raw)
		}
		log := owner.do("GET", "/api/audit-log?limit=50", nil).want(t, 200, "audit")
		for _, action := range []string{"queue.agent_logged_in", "queue.agent_logged_out", "queue.break_started", "queue.break_ended"} {
			if !strings.Contains(string(log.raw), `"`+action+`"`) {
				t.Errorf("no audit entry %s", action)
			}
		}
	})
}

func TestEveryQueueRefusalHasItsText(t *testing.T) {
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
	for _, err := range queuestore.Refusals {
		p, _ := calling.AsProblem(err)
		if en.APIErrors[p.Code] == "" {
			t.Errorf("api_errors.%s has no English text", p.Code)
		}
	}
}

// queue.changed reaches the queue's own agents with only the fields of
// GET /api/me/queues, reaches queue.view in the queue's department with
// the full numbers, and never reaches non-agents or other departments.
func TestQueueChangedLiveEventsForAgentsAndSupervisors(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		ls := newLiveServer(t, db)
		owner := ls.setup()
		support := ls.department(owner, "Support")
		sales := ls.department(owner, "Sales")

		// Start PushQueues alongside the live server's jobs.
		pqCtx, pqCancel := context.WithCancel(context.Background())
		pqDone := make(chan struct{})
		go func() {
			defer close(pqDone)
			supervisor.PushQueues(pqCtx, db, ls.srv.Deps().Bus)
		}()
		t.Cleanup(func() {
			pqCancel()
			<-pqDone
		})

		agentID := ls.addUser(owner, "agent1", support, "user")
		otherSupID := ls.addUser(owner, "plain1", support, "user")
		salesUserID := ls.addUser(owner, "sales1", sales, "user")
		ls.addUser(owner, "supmgr", support, "manager")
		ls.addUser(owner, "salemgr", sales, "manager")

		agentExt := owner.do("POST", "/api/extensions", map[string]any{"number": "201", "name": "Agent", "department_id": support, "account_id": agentID}).want(t, 201, "agent ext").data()["id"].(string)
		owner.do("POST", "/api/extensions", map[string]any{"number": "202", "name": "Plain", "department_id": support, "account_id": otherSupID}).want(t, 201, "plain ext")
		owner.do("POST", "/api/extensions", map[string]any{"number": "301", "name": "Sales", "department_id": sales, "account_id": salesUserID}).want(t, 201, "sales ext")

		qID := owner.do("POST", "/api/queues", map[string]any{
			"number": "801", "name": "Support Queue", "department_id": support,
			"agents": []any{map[string]any{"extension_id": agentExt}},
		}).want(t, 201, "queue").data()["id"].(string)

		agentClient := ls.login("agent1", "agent1-password", "192.0.2.31")
		plainClient := ls.login("plain1", "plain1-password", "192.0.2.32")
		salesClient := ls.login("sales1", "sales1-password", "192.0.2.33")
		supMgrClient := ls.login("supmgr", "supmgr-password", "192.0.2.34")
		saleMgrClient := ls.login("salemgr", "salemgr-password", "192.0.2.35")

		agentSock, _ := ls.dial(agentClient)
		plainSock, _ := ls.dial(plainClient)
		salesSock, _ := ls.dial(salesClient)
		supMgrSock, _ := ls.dial(supMgrClient)
		saleMgrSock, _ := ls.dial(saleMgrClient)

		deadline := time.Now().Add(5 * time.Second)
		for ls.srv.Sockets().Count() < 5 && time.Now().Before(deadline) {
			time.Sleep(20 * time.Millisecond)
		}
		time.Sleep(100 * time.Millisecond)

		ls.srv.Deps().Bus.Publish(events.Event{
			Type: queuestore.EventQueueChanged,
			Data: map[string]string{
				"queue_id":              qID,
				"waiting":               "2",
				"longest_waiting_since": "2026-12-07T10:00:00.000Z",
				"agents_available":      "0",
				"agents_on_break":       "1",
			},
			Payload: queues.LiveSummary{
				QueueID: qID,
				Waiting: 2,
				Members: map[string]queues.AgentState{
					agentExt: queues.AgentOnBreak,
				},
			},
		})

		isQ := func(ev map[string]any) bool {
			if ev["type"] != live.TypeQueue {
				return false
			}
			q, _ := ev["queue"].(map[string]any)
			return q != nil && q["id"] == qID
		}

		// Plain agent gets only id, waiting, logged_in and state.
		ev := waitLiveEvent(t, agentSock, 3*time.Second, isQ)
		if ev == nil {
			t.Fatal("agent did not receive queue.changed")
		}
		q := ev["queue"].(map[string]any)
		if q["waiting"] != float64(2) || q["logged_in"] != true || q["state"] != "on_break" {
			t.Fatalf("agent got unexpected queue payload: %v", q)
		}
		for _, forbidden := range []string{"agents", "longest_waiting_since", "department_id"} {
			if _, exists := q[forbidden]; exists {
				t.Errorf("plain agent received restricted field %q: %v", forbidden, q)
			}
		}

		// Manager in Support gets the full queue payload.
		mgrEv := waitLiveEvent(t, supMgrSock, 3*time.Second, isQ)
		if mgrEv == nil {
			t.Fatal("support manager did not receive queue.changed")
		}
		mq := mgrEv["queue"].(map[string]any)
		if mq["agents"] == nil || mq["department_id"] != support || mq["longest_waiting_since"] == nil {
			t.Fatalf("support manager missing full fields: %v", mq)
		}

		// Plain colleague in Support, plain user in Sales, and manager in Sales get nothing.
		assertNoLiveEvent(t, plainSock, 400*time.Millisecond, isQ, "non-agent user in Support")
		assertNoLiveEvent(t, salesSock, 400*time.Millisecond, isQ, "user in Sales")
		assertNoLiveEvent(t, saleMgrSock, 400*time.Millisecond, isQ, "manager in Sales")
	})
}
