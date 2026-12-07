package console

import (
	"context"
	"strings"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"

	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/routeutil"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/internal/fakeneodesk"
)

// The lookup provider routes, through the whole pipeline, against a fake
// NeoDesk. The numbers come from the range for made-up numbers (P24).

func neoDeskProvider(url string) map[string]any {
	return map[string]any{"name": "NeoDesk", "template": "neodesk", "base_url": url, "secret": "nd-token",
		"allowed_networks": []string{"127.0.0.0/8"}}
}

func TestLookupProvidersNeedTheIntegrationPermissionAndAStepUp(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		main := defaultDepartment(t, owner)
		s.addUser(owner, "mia", main, "manager")
		mia := s.login("mia", "mia-password", "192.0.2.181")
		nd := fakeneodesk.Start("nd-token", fakeneodesk.People...)
		defer nd.Close()

		if a := mia.do("GET", "/api/lookup/providers", nil); a.status != 403 {
			t.Errorf("a manager lists providers: %d %s", a.status, a.raw)
		}
		if a := owner.do("POST", "/api/lookup/providers", neoDeskProvider(nd.URL)); a.status != 403 || a.code() != "step_up_required" {
			t.Fatalf("create without a step-up: %d %s", a.status, a.raw)
		}
		owner.stepUp(ownerPassword)
		p := owner.do("POST", "/api/lookup/providers", neoDeskProvider(nd.URL)).want(t, 201, "create").data()
		if p["secret_set"] != true || p["auth_kind"] != "bearer" || p["template"] != "neodesk" || strings.Contains(string(owner.do("GET", "/api/lookup/providers/"+p["id"].(string), nil).raw), "nd-token") {
			t.Errorf("provider %v", p)
		}
		id := p["id"].(string)
		// The secret never comes back, in no answer and no audit entry.
		if raw := string(owner.do("GET", "/api/lookup/providers", nil).want(t, 200, "list").raw); strings.Contains(raw, "nd-token") {
			t.Error("the list shows the secret")
		}
		var n int
		if err := db.QueryRow(context.Background(), `SELECT COUNT(*) FROM audit_log WHERE action = 'lookup_provider.created' AND details LIKE '%nd-token%'`).Scan(&n); err != nil {
			t.Fatal(err)
		}
		if n != 0 {
			t.Error("the audit entry holds the secret")
		}
		if err := db.QueryRow(context.Background(), `SELECT COUNT(*) FROM audit_log WHERE action = 'lookup_provider.created'`).Scan(&n); err != nil || n != 1 {
			t.Errorf("audit entries %d %v", n, err)
		}
		// A new host without the secret again is refused.
		if a := owner.do("PATCH", "/api/lookup/providers/"+id, map[string]any{"base_url": "http://127.0.0.2:9"}); a.status != 400 || a.code() != "lookup_secret_host" {
			t.Errorf("new host: %d %s", a.status, a.raw)
		}
		// The test finds Nora with her devices.
		res := owner.do("POST", "/api/lookup/providers/"+id+"/test", map[string]any{"number": "030 23125700"}).want(t, 200, "test").data()
		c, _ := res["contact"].(map[string]any)
		if res["found"] != true || res["number"] != "+493023125700" || c == nil || c["name"] != "Nora Vogel" || len(c["devices"].([]any)) != 2 {
			t.Fatalf("test %v", res)
		}
		if a := owner.do("POST", "/api/lookup/providers/"+id+"/test", map[string]any{"number": "hello"}); a.status != 400 || a.code() != "lookup_number_invalid" {
			t.Errorf("a bad number: %d %s", a.status, a.raw)
		}
		// The web caller gets the name and devices for a call of Mia's.
		seedLookupCall(t, db, owner, main, "mia", "211", "+493023125700", time.Now())
		look := mia.do("GET", "/api/phonebook/lookup?number=%2B493023125700", nil).want(t, 200, "lookup").data()
		contact, _ := look["contact"].(map[string]any)
		if look["source"] != "provider" || look["name"] != "Nora Vogel" || contact == nil || contact["provider_name"] != "NeoDesk" {
			t.Fatalf("lookup %v", look)
		}
		dev := contact["devices"].([]any)[0].(map[string]any)
		if dev["open_url"] != nd.URL+"/remote/481516234" || dev["online"] != true {
			t.Errorf("device %v", dev)
		}
		if look := mia.do("GET", "/api/phonebook/lookup?number=%2B493023125700&providers=off", nil).want(t, 200, "lookup").data(); look["source"] != "" {
			t.Errorf("without providers %v", look)
		}
		// Search, by name.
		found := mia.do("GET", "/api/lookup/search?q=hart", nil).want(t, 200, "search").items()
		if len(found) != 1 || found[0].(map[string]any)["name"] != "Emil Hartmann" {
			t.Errorf("search %v", found)
		}
		if a := mia.do("GET", "/api/lookup/search?q=h", nil); a.status != 400 {
			t.Errorf("a short search: %d", a.status)
		}
		// NeoDesk's template makes no contacts.
		if a := mia.do("POST", "/api/lookup/providers/"+id+"/contacts", map[string]any{"number": "+493023125799", "first_name": "Pia"}); a.status != 409 || a.code() != "lookup_no_create" {
			t.Errorf("create a contact: %d %s", a.status, a.raw)
		}
		// Order and delete.
		second := owner.do("POST", "/api/lookup/providers", map[string]any{"name": "CRM", "template": "rest_json", "base_url": "https://crm.example",
			"secret": "k"}).want(t, 201, "second").data()["id"].(string)
		// Nor may the secret given for https go over plain http.
		if a := owner.do("PATCH", "/api/lookup/providers/"+second, map[string]any{"base_url": "http://crm.example",
			"allowed_networks": []string{"10.20.0.0/16"}}); a.status != 400 || a.code() != "lookup_secret_host" {
			t.Errorf("https to http: %d %s", a.status, a.raw)
		}
		list := owner.do("PUT", "/api/lookup/providers/order", map[string]any{"ids": []string{second, id}}).want(t, 200, "order").items()
		if list[0].(map[string]any)["id"] != second {
			t.Errorf("order %v", list)
		}
		if a := owner.do("PUT", "/api/lookup/providers/order", map[string]any{"ids": []string{second}}); a.status != 400 || a.code() != "lookup_order_invalid" {
			t.Errorf("incomplete order: %d %s", a.status, a.raw)
		}
		owner.do("DELETE", "/api/lookup/providers/"+second, nil).want(t, 200, "delete")
		if a := owner.do("GET", "/api/lookup/providers/"+second, nil); a.status != 404 || a.code() != "lookup_provider_not_found" {
			t.Errorf("deleted: %d %s", a.status, a.raw)
		}
	})
}

func TestLookupProvidersRefuseWhatDoesNotCheckOut(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		owner.stepUp(ownerPassword)
		cases := map[string]map[string]any{
			"lookup_url_invalid":         {"name": "x", "template": "neodesk", "base_url": "http://192.0.2.1"},
			"lookup_name_invalid":        {"name": "", "template": "neodesk", "base_url": "https://desk.example"},
			"lookup_template_unknown":    {"name": "x", "template": "salesforce", "base_url": "https://desk.example"},
			"lookup_auth_invalid":        {"name": "x", "template": "custom", "base_url": "https://desk.example", "auth_kind": "basic"},
			"lookup_limits_invalid":      {"name": "x", "template": "neodesk", "base_url": "https://desk.example", "timeout_ms": 60000},
			"lookup_networks_invalid":    {"name": "x", "template": "neodesk", "base_url": "https://desk.example", "allowed_networks": []string{"not a net"}},
			"lookup_departments_invalid": {"name": "x", "template": "neodesk", "base_url": "https://desk.example", "department_ids": []string{"999"}},
			"lookup_number_formats_invalid": {"name": "x", "template": "custom", "base_url": "https://desk.example",
				"mapping": map[string]any{"number_formats": []string{}, "lookup": map[string]any{"method": "GET", "path": "/x", "answer": "json"}, "contact": map[string]any{"id": "id", "name": "n"}}},
			"lookup_placeholder_unknown": {"name": "x", "template": "custom", "base_url": "https://desk.example",
				"mapping": map[string]any{"number_formats": []string{"e164"}, "lookup": map[string]any{"method": "GET", "path": "/x?k={secret}", "answer": "json"}, "contact": map[string]any{"id": "id", "name": "n"}}},
		}
		for code, body := range cases {
			if a := owner.do("POST", "/api/lookup/providers", body); a.code() != code {
				t.Errorf("%s: %d %s", code, a.status, a.raw)
			}
		}
		owner.do("POST", "/api/lookup/providers", map[string]any{"name": "Same", "template": "neodesk", "base_url": "https://desk.example"}).want(t, 201, "first")
		if a := owner.do("POST", "/api/lookup/providers", map[string]any{"name": "same", "template": "neodesk", "base_url": "https://desk.example"}); a.status != 409 || a.code() != "lookup_name_taken" {
			t.Errorf("a taken name: %d %s", a.status, a.raw)
		}
	})
}

func TestLookupProvidersStayInTheirDepartments(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		owner.stepUp(ownerPassword)
		main := defaultDepartment(t, owner)
		sales := s.department(owner, "Sales")
		s.addUser(owner, "mia", main, "manager")
		s.addUser(owner, "sam", sales, "manager")
		mia := s.login("mia", "mia-password", "192.0.2.181")
		sam := s.login("sam", "sam-password", "192.0.2.182")
		nd := fakeneodesk.Start("nd-token", fakeneodesk.People...)
		defer nd.Close()
		body := neoDeskProvider(nd.URL)
		body["department_ids"] = []string{sales}
		id := owner.do("POST", "/api/lookup/providers", body).want(t, 201, "create").data()["id"].(string)

		// Both accounts have calls from Nora. Only the Sales provider knows her.
		seedLookupCall(t, db, owner, sales, "sam", "213", "+493023125700", time.Now())
		seedLookupCall(t, db, owner, main, "mia", "214", "+493023125700", time.Now())
		if look := sam.do("GET", "/api/phonebook/lookup?number=%2B493023125700", nil).want(t, 200, "sales lookup").data(); look["source"] != "provider" {
			t.Errorf("sales lookup %v", look)
		}
		if look := mia.do("GET", "/api/phonebook/lookup?number=%2B493023125700", nil).want(t, 200, "lookup").data(); look["source"] != "" || look["contact"] != nil {
			t.Errorf("another department's lookup %v", look)
		}
		if found := sam.do("GET", "/api/lookup/search?q=hart", nil).want(t, 200, "sales search").items(); len(found) != 1 {
			t.Errorf("sales search %v", found)
		}
		if found := mia.do("GET", "/api/lookup/search?q=hart", nil).want(t, 200, "search").items(); len(found) != 0 {
			t.Errorf("another department's search %v", found)
		}
		// The provider of Sales is not there for others to make contacts at.
		if a := mia.do("POST", "/api/lookup/providers/"+id+"/contacts", map[string]any{"number": "+493023125799", "first_name": "Pia"}); a.status != 404 || a.code() != "lookup_provider_not_found" {
			t.Errorf("another department makes a contact: %d %s", a.status, a.raw)
		}
		if a := sam.do("POST", "/api/lookup/providers/"+id+"/contacts", map[string]any{"number": "+493023125799", "first_name": "Pia"}); a.status != 409 {
			t.Errorf("sales makes a contact: %d %s", a.status, a.raw)
		}
		if err := db.InTx(t.Context(), func(tx *store.Tx) error { return access.SetMultiCompany(t.Context(), tx, true) }); err != nil {
			t.Fatal(err)
		}
		global := neoDeskProvider(nd.URL)
		global["name"] = "Unassigned"
		owner.do("POST", "/api/lookup/providers", global).want(t, 201, "unassigned provider")
		if found := sam.do("GET", "/api/lookup/search?q=hart", nil).want(t, 200, "sales company search").items(); len(found) != 1 {
			t.Errorf("sales company search: %v", found)
		}
		if found := mia.do("GET", "/api/lookup/search?q=hart", nil).want(t, 200, "other company search").items(); len(found) != 0 {
			t.Errorf("other company search: %v", found)
		}
	})
}

func seedLookupCall(t *testing.T, db *store.DB, owner *client, dept, username, extension, number string, at time.Time) {
	t.Helper()
	ctx := t.Context()
	var account int64
	if err := db.QueryRow(ctx, `SELECT id FROM accounts WHERE username = ?`, username).Scan(&account); err != nil {
		t.Fatal(err)
	}
	x, found, err := calling.ExtensionOfAccount(ctx, db, account)
	if err != nil {
		t.Fatal(err)
	}
	var id string
	if found {
		id = routeutil.IDText(x.ID)
	} else {
		id = owner.do("POST", "/api/extensions", map[string]any{"number": extension, "name": username,
			"department_id": dept, "account_id": routeutil.IDText(account)}).want(t, 201, "extension").data()["id"].(string)
	}
	err = db.InTx(ctx, func(tx *store.Tx) error {
		return calling.WriteCalls(ctx, tx, []engine.CallRecord{{
			ID: "lookup-" + extension + "-" + number, Direction: engine.DirectionInbound, DepartmentID: dept,
			From: engine.Party{Number: number}, To: engine.Party{ExtensionID: id, Number: extension},
			StartedAt: at.Add(-time.Minute), EndedAt: at, Outcome: engine.OutcomeNoAnswer,
		}})
	})
	if err != nil {
		t.Fatal(err)
	}
}

func TestLookupSearchAndContactCreationNeedTheDepartmentPermission(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		owner.stepUp(ownerPassword)
		main := defaultDepartment(t, owner)
		s.addUser(owner, "ben", main, "user")
		s.addUser(owner, "lea", main, "receptionist")
		ben := s.login("ben", "ben-password", "192.0.2.181")
		lea := s.login("lea", "lea-password", "192.0.2.182")
		nd := fakeneodesk.Start("nd-token", fakeneodesk.People...)
		defer nd.Close()
		p := owner.do("POST", "/api/lookup/providers", neoDeskProvider(nd.URL)).want(t, 201, "provider").data()
		contacts := "/api/lookup/providers/" + p["id"].(string) + "/contacts"
		body := map[string]any{"number": "+493023125799", "first_name": "Pia"}
		if a := ben.do("GET", "/api/lookup/search?q=vogel", nil); a.status != 403 || a.code() != "permission_denied" {
			t.Errorf("user search: %d %s", a.status, a.raw)
		}
		if a := ben.do("POST", contacts, body); a.status != 403 || a.code() != "permission_denied" {
			t.Errorf("user create: %d %s", a.status, a.raw)
		}
		if found := lea.do("GET", "/api/lookup/search?q=vogel", nil).want(t, 200, "receptionist search").items(); len(found) != 1 {
			t.Errorf("receptionist search: %v", found)
		}
		if a := lea.do("POST", contacts, body); a.status != 409 || a.code() != "lookup_no_create" {
			t.Errorf("receptionist create: %d %s", a.status, a.raw)
		}
	})
}

func TestCallerLookupRequiresAnOwnRecentCall(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		owner.stepUp(ownerPassword)
		main := defaultDepartment(t, owner)
		s.addUser(owner, "ben", main, "user")
		s.addUser(owner, "lea", main, "receptionist")
		ben := s.login("ben", "ben-password", "192.0.2.181")
		nd := fakeneodesk.Start("nd-token", fakeneodesk.People...)
		defer nd.Close()
		owner.do("POST", "/api/lookup/providers", neoDeskProvider(nd.URL)).want(t, 201, "provider")
		seedLookupCall(t, db, owner, main, "lea", "211", "+493023125700", time.Now())
		seedLookupCall(t, db, owner, main, "ben", "212", "+493023125700", time.Now().Add(-25*time.Hour))
		const path = "/api/phonebook/lookup?number=030%2023125700"
		if a := ben.do("GET", path, nil); a.status != 404 || a.code() != "call_not_found" {
			t.Errorf("another account's recent call: %d %s", a.status, a.raw)
		}
		seedLookupCall(t, db, owner, main, "ben", "213", "+493023125700", time.Now())
		if look := ben.do("GET", path, nil).want(t, 200, "own call").data(); look["source"] != "provider" || look["name"] != "Nora Vogel" {
			t.Errorf("own call: %v", look)
		}
	})
}
