package console

import (
	"context"
	"strings"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

func auditCount(t *testing.T, db *store.DB, action string) int {
	t.Helper()
	var n int
	if err := db.QueryRow(context.Background(), `SELECT COUNT(*) FROM audit_log WHERE action = ?`, action).Scan(&n); err != nil {
		t.Fatal(err)
	}
	return n
}

func TestTheAddressListCannotLockTheAdminOut(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup() // from 192.0.2.10
		owner.stepUp(ownerPassword)
		owner.do("POST", "/api/security/addresses", map[string]any{"action": "block", "address": "192.0.2.0/24"}).
			want(t, 409, "a block of the own network")
		owner.do("POST", "/api/security/addresses", map[string]any{"action": "block", "address": "10.0.0.0/7"}).
			want(t, 400, "a network that is too wide")
		blocked := owner.do("POST", "/api/security/addresses", map[string]any{"action": "block", "address": "198.51.100.0/24", "reason": "Scanner network"}).
			want(t, 201, "block a network").data()
		if blocked["address"] != "198.51.100.0/24" || blocked["source"] != "manual" || blocked["created_by_name"] != "olivia" {
			t.Fatalf("entry %+v", blocked)
		}
		// The blocked network gets 403 everywhere, before any sign-in.
		scanner := s.client("198.51.100.7")
		if a := scanner.send("GET", "/api/auth/state", nil, ""); a.status != 403 || a.code() != "address_blocked" {
			t.Fatalf("blocked API request: %d %s", a.status, a.raw)
		}
		if a := scanner.send("GET", "/", nil, ""); a.status != 403 || !strings.Contains(string(a.raw), "Forbidden") {
			t.Fatalf("blocked page request: %d %s", a.status, a.raw)
		}
		if a := s.client("198.51.101.7").send("GET", "/api/auth/state", nil, ""); a.status != 200 {
			t.Fatalf("another network: %d", a.status)
		}
		// An allow entry wins.
		allow := owner.do("POST", "/api/security/addresses", map[string]any{"action": "allow", "address": "198.51.100.7"}).want(t, 201, "allow").data()
		if a := scanner.send("GET", "/api/auth/state", nil, ""); a.status != 200 {
			t.Fatalf("an allowed address in a blocked network: %d", a.status)
		}
		check := owner.do("POST", "/api/security/addresses/check", map[string]any{"address": "198.51.100.7"}).want(t, 200, "check").data()
		if check["action"] != "allow" || check["entry_id"] != allow["id"] {
			t.Fatalf("check %+v", check)
		}
		// The owner's own address: allowed, then a block over it, then the
		// allow entry cannot go.
		own := owner.do("POST", "/api/security/addresses", map[string]any{"action": "allow", "address": "192.0.2.10"}).want(t, 201, "allow own").data()
		owner.do("POST", "/api/security/addresses", map[string]any{"action": "block", "address": "192.0.2.0/24"}).want(t, 201, "block with the own address allowed")
		owner.do("DELETE", "/api/security/addresses/"+own["id"].(string), nil).want(t, 409, "remove the allow entry that keeps the owner in")
		list := owner.do("GET", "/api/security/addresses?action=block", nil).want(t, 200, "list blocks")
		if n := len(list.items()); n != 2 {
			t.Fatalf("blocks %d: %s", n, list.raw)
		}
		owner.do("DELETE", "/api/security/addresses/"+blocked["id"].(string), nil).want(t, 200, "unblock")
		if a := s.client("198.51.100.8").send("GET", "/api/auth/state", nil, ""); a.status != 200 {
			t.Fatalf("after the unblock: %d", a.status)
		}
		for action, want := range map[string]int{"security.address_added": 4, "security.address_removed": 1} {
			if n := auditCount(t, db, action); n != want {
				t.Errorf("%s: %d audit entries, want %d", action, n, want)
			}
		}
	})
}

func TestFailedSignInsBlockAnAddressForTheWholeConsole(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		owner.stepUp(ownerPassword)
		owner.do("PATCH", "/api/security/settings", map[string]any{"web_failures": 3, "web_window_seconds": 600, "web_block_seconds": 3600}).
			want(t, 200, "thresholds")
		guesser := s.client("203.0.113.9")
		for i := range 3 {
			a := guesser.do("POST", "/api/auth/login", map[string]any{"username": "olivia", "password": "guess"})
			if a.status != 401 && !(i == 2 && a.status == 403) {
				t.Fatalf("guess %d: %d %s", i, a.status, a.raw)
			}
		}
		if a := guesser.send("GET", "/api/auth/state", nil, ""); a.status != 403 || a.code() != "address_blocked" {
			t.Fatalf("after three failed sign-ins: %d %s", a.status, a.raw)
		}
		// The right password from there does not help any more; another
		// address still signs in.
		if a := guesser.do("POST", "/api/auth/login", map[string]any{"username": "olivia", "password": ownerPassword}); a.status != 403 {
			t.Fatalf("right password from a blocked address: %d", a.status)
		}
		s.login("olivia", ownerPassword, "203.0.113.200")
		events := owner.do("GET", "/api/security/events?kind=blocked", nil).want(t, 200, "events").items()
		if len(events) != 1 || events[0].(map[string]any)["service"] != "web" || events[0].(map[string]any)["username"] != "olivia" {
			t.Fatalf("events %+v", events)
		}
		// The owner signed in from 192.0.2.10 and is spared there.
		for range 5 {
			s.client("192.0.2.10").do("POST", "/api/auth/login", map[string]any{"username": "olivia", "password": "typo"})
		}
		if a := owner.send("GET", "/api/auth/state", nil, ""); a.status != 200 {
			t.Fatalf("a known address was blocked: %d", a.status)
		}
		if n := auditCount(t, db, "security.address_blocked"); n != 1 {
			t.Errorf("audit entries %d", n)
		}
	})
}

func TestSecurityRoutesNeedServerConfigAndAStepUp(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		dept := defaultDepartment(t, owner)
		s.addUser(owner, "mia", dept, "manager")
		mia := s.login("mia", "mia-password", "192.0.2.20")
		for _, path := range []string{"/api/security/addresses", "/api/security/settings", "/api/security/call-limits", "/api/security/password-policy"} {
			mia.do("GET", path, nil).want(t, 403, "a manager reads "+path)
		}
		// A browser session needs a step-up for changes.
		if a := owner.do("POST", "/api/security/addresses", map[string]any{"action": "block", "address": "203.0.113.1"}); a.status != 403 || a.code() != "step_up_required" {
			t.Fatalf("without a step-up: %d %s", a.status, a.raw)
		}
		owner.stepUp(ownerPassword)
		owner.do("PUT", "/api/security/call-limits", map[string]any{"allowed_countries": []string{"43", "999"}}).want(t, 400, "an unknown country code")
		lim := owner.do("PUT", "/api/security/call-limits", map[string]any{"allowed_countries": []string{"43"}, "max_outbound_calls": 2}).
			want(t, 200, "server limits").data()
		owner.do("PUT", "/api/security/call-limits/departments/999999", map[string]any{"max_outbound_calls": 1}).want(t, 404, "an unknown department")
		lim = owner.do("PUT", "/api/security/call-limits/departments/"+dept, map[string]any{"max_outbound_calls": 1}).want(t, 200, "department limits").data()
		d := lim["departments"].([]any)[0].(map[string]any)
		eff := d["effective"].(map[string]any)
		if eff["max_outbound_calls"] != float64(1) || eff["allowed_countries"].([]any)[0] != "43" {
			t.Fatalf("effective limits %+v", d)
		}
		if n := auditCount(t, db, "security.department_call_limits_changed"); n != 1 {
			t.Errorf("audit entries %d", n)
		}
	})
}

func TestThePasswordRulesApplyToNewPasswords(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		dept := defaultDepartment(t, owner)
		s.addUser(owner, "ben", dept, "user") // password "ben-password" before the rules
		owner.stepUp(ownerPassword)
		owner.do("PUT", "/api/security/password-policy", map[string]any{"min_length": 12, "require_mixed_case": true, "require_digit": false,
			"require_symbol": false, "refuse_common": true, "refuse_username": true}).want(t, 200, "rules")
		a := owner.do("POST", "/api/users", map[string]any{"username": "lena", "password": "lena-password-x", "role": "user", "department_id": dept})
		if a.status != 400 || a.code() != "password_policy" {
			t.Fatalf("a password without upper case: %d %s", a.status, a.raw)
		}
		if msg, _ := a.body["error"].(string); !strings.Contains(msg, "upper") {
			t.Errorf("message %q", msg)
		}
		owner.do("POST", "/api/users", map[string]any{"username": "lena", "password": "Lena-Weber-Phone", "role": "user", "department_id": dept}).
			want(t, 400, "a password with the username")
		owner.do("POST", "/api/users", map[string]any{"username": "lena", "password": "Correct-Horse-Battery", "role": "user", "department_id": dept}).
			want(t, 201, "a good password")
		// Ben's old password still signs in and flags his account.
		ben := s.login("ben", "ben-password", "192.0.2.30")
		weak := owner.do("GET", "/api/security/weak-passwords", nil).want(t, 200, "weak passwords").items()
		if len(weak) != 1 || weak[0].(map[string]any)["username"] != "ben" {
			t.Fatalf("weak %+v", weak)
		}
		ben.do("PUT", "/api/me/password", map[string]any{"current_password": "ben-password", "new_password": "short-but-ok"}).
			want(t, 400, "a change to a weak password")
		ben.do("PUT", "/api/me/password", map[string]any{"current_password": "ben-password", "new_password": "Purple-Kettle-Morning"}).
			want(t, 200, "a change to a good password")
		if weak := owner.do("GET", "/api/security/weak-passwords", nil).want(t, 200, "weak passwords").items(); len(weak) != 0 {
			t.Fatalf("still flagged after the change: %+v", weak)
		}
	})
}
