package console

import (
	"context"
	"strings"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/internal/fakeldap"
)

// Sign-in against an LDAP directory, through the real handler, with a
// fake directory on 127.0.0.1.

const (
	dirService  = "cn=svc,dc=fernhill,dc=test"
	dirPassword = "service-bind-secret"
)

func fakeDirectory(t *testing.T) *fakeldap.Server {
	t.Helper()
	d, err := fakeldap.Start("127.0.0.1",
		fakeldap.Entry{DN: dirService, Password: dirPassword},
		fakeldap.Entry{DN: "uid=lea,ou=people,dc=fernhill,dc=test", Password: "lea-directory-pass", Attrs: map[string][]string{
			"uid": {"Lea"}, "mail": {"lea.brandt@fernhill.test"}, "displayName": {"Lea Brandt"}, "objectClass": {"person"},
			"memberOf": {"cn=reception,ou=groups,dc=fernhill,dc=test"},
		}},
		fakeldap.Entry{DN: "uid=olivia,ou=people,dc=fernhill,dc=test", Password: "olivia-directory-pass", Attrs: map[string][]string{
			"uid": {"olivia"}, "objectClass": {"person"},
		}},
		fakeldap.Entry{DN: "uid=tom,ou=people,dc=fernhill,dc=test", Password: "tom-directory-pass", Attrs: map[string][]string{
			"uid": {"tom"}, "displayName": {"Tom Berg"}, "objectClass": {"person"},
		}},
	)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(d.Close)
	return d
}

// directorySettings are settings for the fake directory, with its CA.
func directorySettings(t *testing.T, owner *client, d *fakeldap.Server, extra map[string]any) map[string]any {
	t.Helper()
	dept := defaultDepartment(t, owner)
	body := map[string]any{
		"enabled": true, "host": "127.0.0.1", "port": d.Port, "security": "starttls", "ca_certificate": d.CertificatePEM,
		"bind_dn": dirService, "bind_password": dirPassword, "base_dn": "ou=people,dc=fernhill,dc=test",
		"user_filter": "(&(objectClass=person)(uid={username}))", "attr_username": "uid",
		"allowed_networks": []string{"127.0.0.1"}, "auto_create": true, "default_department_id": dept, "default_role": "user",
		"group_map": []map[string]any{{"group": "reception", "role": "receptionist", "department_id": dept}},
	}
	for k, v := range extra {
		body[k] = v
	}
	return body
}

func TestDirectorySignInMakesTheAccountAndNeverTakesOverALocalOne(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		owner.stepUp(ownerPassword)
		d := fakeDirectory(t)
		v := owner.do("PATCH", "/api/settings/ldap", directorySettings(t, owner, d, nil)).want(t, 200, "save").data()
		if _, has := v["bind_password"]; has || v["bind_password_set"] != true || v["enabled"] != true {
			t.Fatalf("view: %v", v)
		}
		if o := s.client("192.0.2.100").do("GET", "/api/auth/sign-in-options", nil).data(); o["directory"] != true {
			t.Errorf("options: %v", o)
		}

		// Lea signs in with her directory password, in any letter case
		lea := s.client("192.0.2.101")
		lea.do("POST", "/api/auth/login", map[string]any{"username": "LEA", "password": "lea-directory-pass"}).want(t, 200, "lea")
		me := lea.do("GET", "/api/me", nil).want(t, 200, "me").data()
		if me["username"] != "lea" || me["identity_source"] != "ldap" || me["email"] != "lea.brandt@fernhill.test" || me["last_name"] != "Brandt" {
			t.Errorf("account: %v", me)
		}
		if ms := me["memberships"].([]any); len(ms) != 1 || ms[0].(map[string]any)["role"] != "receptionist" {
			t.Errorf("memberships: %v", ms)
		}
		if a := s.client("192.0.2.102").do("POST", "/api/auth/login", map[string]any{"username": "lea", "password": "wrong"}); a.status != 401 || a.code() != "invalid_credentials" {
			t.Errorf("wrong directory password: %d %s", a.status, a.raw)
		}
		// A directory account has no password here to change or reset
		if a := lea.do("PUT", "/api/me/password", map[string]any{"current_password": "lea-directory-pass", "new_password": "something-new-1"}); a.status != 409 {
			t.Errorf("password change: %d", a.status)
		}

		// The local owner olivia is in the directory too: the directory's
		// password does not sign her in, her own still does
		if a := s.client("192.0.2.103").do("POST", "/api/auth/login", map[string]any{"username": "olivia", "password": "olivia-directory-pass"}); a.status != 401 {
			t.Errorf("directory password of a local account: %d %s", a.status, a.raw)
		}
		s.login("olivia", ownerPassword, "192.0.2.104")

		// Auto-create off: Tom has no account and gets none
		owner.do("PATCH", "/api/settings/ldap", map[string]any{"auto_create": false}).want(t, 200, "auto-create off")
		if a := s.client("192.0.2.105").do("POST", "/api/auth/login", map[string]any{"username": "tom", "password": "tom-directory-pass"}); a.status != 403 || a.code() != "no_account" {
			t.Errorf("no auto-create: %d %s", a.status, a.raw)
		}
		var audit int
		_ = db.QueryRow(context.Background(), `SELECT COUNT(*) FROM audit_log WHERE action = 'account.created_at_sign_in'`).Scan(&audit)
		if audit != 1 {
			t.Errorf("audit entries of made accounts: %d", audit)
		}
		// The bind password is sealed and never in the audit log
		var raw string
		_ = db.QueryRow(context.Background(), `SELECT value FROM server_config WHERE key = 'ldap.directory'`).Scan(&raw)
		if strings.Contains(raw, dirPassword) {
			t.Error("the stored settings hold the bind password")
		}
		var leaks int
		_ = db.QueryRow(context.Background(), `SELECT COUNT(*) FROM audit_log WHERE details LIKE ?`, "%"+dirPassword+"%").Scan(&leaks)
		if leaks != 0 {
			t.Error("the audit log holds the bind password")
		}
	})
}

func TestDirectoryVerifiesCertificatesAndItsTestSaysWhy(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		owner.stepUp(ownerPassword)
		d := fakeDirectory(t)
		owner.do("PATCH", "/api/settings/ldap", directorySettings(t, owner, d, map[string]any{"ca_certificate": ""})).want(t, 200, "save")
		// StartTLS against a certificate no authority vouches for
		if a := owner.do("POST", "/api/settings/ldap/test", map[string]any{}); a.status != 502 || a.code() != "target_tls_failed" {
			t.Errorf("without the CA: %d %s", a.status, a.raw)
		}
		if a := s.client("192.0.2.110").do("POST", "/api/auth/login", map[string]any{"username": "lea", "password": "lea-directory-pass"}); a.status != 503 || a.code() != "directory_unavailable" {
			t.Errorf("sign-in without the CA: %d %s", a.status, a.raw)
		}
		// The test takes settings that are not saved yet, and keeps the saved password
		res := owner.do("POST", "/api/settings/ldap/test", map[string]any{"ca_certificate": d.CertificatePEM, "username": "lea"}).want(t, 200, "test").data()
		if res["found"] != true || res["username"] != "lea" || len(res["groups"].([]any)) != 1 {
			t.Errorf("test: %v", res)
		}
		if a := owner.do("POST", "/api/settings/ldap/test", map[string]any{"ca_certificate": d.CertificatePEM, "bind_password": "wrong"}); a.status != 502 || a.code() != "directory_bind_failed" {
			t.Errorf("wrong bind password: %d %s", a.status, a.raw)
		}
		if a := owner.do("POST", "/api/settings/ldap/test", map[string]any{"ca_certificate": d.CertificatePEM, "allowed_networks": []string{}}); a.status != 502 || a.code() != "target_not_allowed" {
			t.Errorf("loopback not allowed: %d %s", a.status, a.raw)
		}
		if a := owner.do("POST", "/api/settings/ldap/test", map[string]any{"ca_certificate": "not a certificate"}); a.status != 400 || a.code() != "ca_certificate_invalid" {
			t.Errorf("bad CA: %d %s", a.status, a.raw)
		}
		// Nothing of the tests was saved
		if v := owner.do("GET", "/api/settings/ldap", nil).data(); v["ca_certificate"] != "" {
			t.Errorf("a test saved: %v", v["ca_certificate"])
		}
		// A user without integration.view
		dept := defaultDepartment(t, owner)
		s.addUser(owner, "ulf", dept, "manager")
		if a := s.login("ulf", "ulf-password", "192.0.2.111").do("GET", "/api/settings/ldap", nil); a.status != 403 {
			t.Errorf("a manager reads the directory: %d", a.status)
		}
	})
}

// A directory account belongs to the entry it was made for (its DN).
// Another entry whose name attribute is the same name, here found by its
// mail address, never signs into it; once the stored entry is forgotten
// on purpose, the next sign-in of the name takes the account.
func TestDirectorySignInOfAnotherEntryWithTheSameNameIsRefused(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		owner.stepUp(ownerPassword)
		d, err := fakeldap.Start("127.0.0.1",
			fakeldap.Entry{DN: dirService, Password: dirPassword},
			fakeldap.Entry{DN: "uid=lea,ou=people,dc=fernhill,dc=test", Password: "lea-directory-pass", Attrs: map[string][]string{
				"uid": {"lea"}, "mail": {"lea.brandt@fernhill.test"}, "objectClass": {"person"},
			}},
			fakeldap.Entry{DN: "uid=lea,ou=contractors,dc=fernhill,dc=test", Password: "other-lea-pass", Attrs: map[string][]string{
				"uid": {"Lea"}, "mail": {"lea.other@fernhill.test"}, "objectClass": {"person"},
			}},
		)
		if err != nil {
			t.Fatal(err)
		}
		t.Cleanup(d.Close)
		owner.do("PATCH", "/api/settings/ldap", directorySettings(t, owner, d, map[string]any{
			"base_dn": "dc=fernhill,dc=test", "user_filter": "(&(objectClass=person)(mail={username}))", "group_map": []any{},
		})).want(t, 200, "save")

		lea := s.client("192.0.2.130")
		lea.do("POST", "/api/auth/login", map[string]any{"username": "lea.brandt@fernhill.test", "password": "lea-directory-pass"}).want(t, 200, "lea")
		leaID := lea.do("GET", "/api/me", nil).want(t, 200, "me").data()["id"]

		other := s.client("192.0.2.131")
		a := other.do("POST", "/api/auth/login", map[string]any{"username": "lea.other@fernhill.test", "password": "other-lea-pass"})
		if a.status != 409 || a.code() != "account_signs_in_otherwise" || other.cookies["neopbx.sid"] != nil {
			t.Fatalf("another entry of the same name: %d %s", a.status, a.raw)
		}
		var dn string
		_ = db.QueryRow(context.Background(), `SELECT external_id FROM accounts WHERE username = 'lea'`).Scan(&dn)
		if dn != "uid=lea,ou=people,dc=fernhill,dc=test" {
			t.Errorf("the account's entry became %q", dn)
		}
		var refused int
		_ = db.QueryRow(context.Background(), `SELECT COUNT(*) FROM audit_log WHERE action = 'auth.directory_entry_refused' AND details LIKE ?`,
			"%ou=contractors%").Scan(&refused)
		if refused != 1 {
			t.Errorf("audit entries of the refusal: %d", refused)
		}
		// Lea herself still signs in
		s.client("192.0.2.132").do("POST", "/api/auth/login", map[string]any{"username": "lea.brandt@fernhill.test", "password": "lea-directory-pass"}).
			want(t, 200, "lea again")

		// An admin forgets the stored entry on purpose, as after Lea's entry
		// moved (neopbx-server forget-directory-entry); here the second entry
		// stands for the moved one. The next sign-in of the name takes the
		// account and the audit log says so
		if _, err := db.Exec(context.Background(), `UPDATE accounts SET external_id = '' WHERE username = 'lea'`); err != nil {
			t.Fatal(err)
		}
		moved := s.client("192.0.2.133")
		moved.do("POST", "/api/auth/login", map[string]any{"username": "lea.other@fernhill.test", "password": "other-lea-pass"}).want(t, 200, "after forgetting")
		if me := moved.do("GET", "/api/me", nil).want(t, 200, "me").data(); me["id"] != leaID {
			t.Errorf("signed into %v, not the account %v", me["id"], leaID)
		}
		var changed int
		_ = db.QueryRow(context.Background(), `SELECT COUNT(*) FROM audit_log WHERE action = 'account.directory_entry_changed' AND details LIKE ?`,
			"%ou=contractors%").Scan(&changed)
		if changed != 1 {
			t.Errorf("audit entries of the change: %d", changed)
		}
		// From now on the first entry is the one refused
		if a := s.client("192.0.2.134").do("POST", "/api/auth/login", map[string]any{"username": "lea.brandt@fernhill.test", "password": "lea-directory-pass"}); a.status != 409 {
			t.Errorf("the old entry after the change: %d %s", a.status, a.raw)
		}
	})
}

// A directory account is found by its entry first: when the entry's name
// attribute changes and its DN stays, the person keeps the account, and
// the new name makes no second one.
func TestDirectoryAccountFollowsItsEntryWhenTheNameChanges(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		owner.stepUp(ownerPassword)
		const dn = "cn=Lea Brandt,ou=people,dc=fernhill,dc=test"
		start := func(uid string) *fakeldap.Server {
			d, err := fakeldap.Start("127.0.0.1",
				fakeldap.Entry{DN: dirService, Password: dirPassword},
				fakeldap.Entry{DN: dn, Password: "lea-directory-pass", Attrs: map[string][]string{
					"uid": {uid}, "objectClass": {"person"},
				}},
			)
			if err != nil {
				t.Fatal(err)
			}
			t.Cleanup(d.Close)
			owner.do("PATCH", "/api/settings/ldap", directorySettings(t, owner, d, map[string]any{"group_map": []any{}})).want(t, 200, "save")
			return d
		}
		start("lea")
		lea := s.client("192.0.2.135")
		lea.do("POST", "/api/auth/login", map[string]any{"username": "lea", "password": "lea-directory-pass"}).want(t, 200, "lea")
		leaID := lea.do("GET", "/api/me", nil).want(t, 200, "me").data()["id"]

		// The directory renames the entry's uid; its DN stays
		start("lea.brandt")
		renamed := s.client("192.0.2.136")
		renamed.do("POST", "/api/auth/login", map[string]any{"username": "lea.brandt", "password": "lea-directory-pass"}).want(t, 200, "renamed")
		if me := renamed.do("GET", "/api/me", nil).want(t, 200, "me").data(); me["id"] != leaID {
			t.Errorf("the renamed entry signed into %v, not its account %v", me["id"], leaID)
		}
		var n int
		_ = db.QueryRow(context.Background(), `SELECT COUNT(*) FROM accounts WHERE identity_source = 'ldap'`).Scan(&n)
		if n != 1 {
			t.Errorf("directory accounts after the rename: %d", n)
		}
	})
}
