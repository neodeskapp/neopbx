package console

import (
	"context"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/auth"
	"github.com/neodeskapp/neopbx/neopbx-server/console/auditlog"
	"github.com/neodeskapp/neopbx/neopbx-server/console/identity"
	"github.com/neodeskapp/neopbx/neopbx-server/console/passkeys/passkeytest"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/internal/fakeldap"
)

// A directory account belongs to a directory entry. When an admin gives
// it another entry, or the directory no longer has its entry, the person
// who held it must not keep signing in with what they made before: a
// passkey, an API token, a session (#995).

const (
	leaStaff       = "uid=lea,ou=people,dc=fernhill,dc=test"
	leaContractors = "uid=lea,ou=contractors,dc=fernhill,dc=test"
)

// twoLeas is a directory with two entries that sign in as lea, settings
// that find people by their address, and Lea of the first entry signed in
// with a passkey and an API token.
func twoLeas(t *testing.T, s *server, owner *client) (d *fakeldap.Server, lea *client, key *passkeytest.Authenticator, token, id string) {
	t.Helper()
	d, err := fakeldap.Start("127.0.0.1",
		fakeldap.Entry{DN: dirService, Password: dirPassword},
		fakeldap.Entry{DN: leaStaff, Password: "lea-directory-pass", Attrs: map[string][]string{
			"uid": {"lea"}, "mail": {"lea.brandt@fernhill.test"}, "objectClass": {"person"}}},
		fakeldap.Entry{DN: "uid=tom,ou=people,dc=fernhill,dc=test", Password: "tom-directory-pass", Attrs: map[string][]string{
			"uid": {"tom"}, "mail": {"tom.berg@fernhill.test"}, "objectClass": {"person"}}},
	)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(d.Close)
	owner.do("PATCH", "/api/settings/ldap", directorySettings(t, owner, d, map[string]any{
		"base_dn": "dc=fernhill,dc=test", "user_filter": "(&(objectClass=person)(|(mail={username})(uid={username})))", "group_map": []any{},
		"default_role": "manager",
	})).want(t, 200, "save")
	lea = secureClient(s, "192.0.2.140")
	lea.do("POST", "/api/auth/login", map[string]any{"username": "lea.brandt@fernhill.test", "password": "lea-directory-pass"}).want(t, 200, "lea")
	id = lea.do("GET", "/api/me", nil).want(t, 200, "me").data()["id"].(string)
	lea.stepUp("lea-directory-pass")
	// The second entry of the name comes later, as when the directory
	// reuses a name
	d.Put(fakeldap.Entry{DN: leaContractors, Password: "other-lea-pass", Attrs: map[string][]string{
		"uid": {"Lea"}, "mail": {"lea.other@fernhill.test"}, "objectClass": {"person"}}})
	key = passkeytest.New(pbxOrigin)
	addPasskey(t, lea, key, "Laptop").want(t, 201, "passkey")
	token = lea.do("POST", "/api/tokens", map[string]any{"name": "Wallboard", "full": true}).want(t, 201, "token").data()["token"].(string)
	return d, lea, key, token, id
}

func TestAnotherDirectoryEntryEndsEveryCredentialOfTheAccount(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		owner.stepUp(ownerPassword)
		_, lea, key, token, id := twoLeas(t, s, owner)
		script := s.client("192.0.2.141")
		script.bearer = token
		script.do("GET", "/api/me", nil).want(t, 200, "the token works before")
		passkeySignIn(t, secureClient(s, "192.0.2.142"), key, "").want(t, 200, "the passkey works before")

		sealer, err := auth.NewSealer("a-test-secret-of-length")
		if err != nil {
			t.Fatal(err)
		}
		ctx := context.Background()
		r, err := identity.BindEntry(ctx, db, sealer, "lea", leaContractors, auditlog.Actor{Name: "root", Via: auditlog.ViaLocal}, s.clock.Now())
		if err != nil {
			t.Fatal(err)
		}
		if r.Ended.Sessions != 2 || r.Ended.Tokens != 1 || r.Ended.Passkeys != 1 || !r.Ended.SecondFactor {
			t.Errorf("ended %+v, want 2 sessions, 1 token, 1 passkey and the second factor", r.Ended)
		}
		if a := lea.do("GET", "/api/me", nil); a.status != 401 {
			t.Errorf("a session of the old entry still answers: %d", a.status)
		}
		if a := script.do("GET", "/api/me", nil); a.status != 401 {
			t.Errorf("the API token of the old entry still answers: %d", a.status)
		}
		if a := passkeySignIn(t, secureClient(s, "192.0.2.143"), key, ""); a.status == 200 {
			t.Errorf("the passkey of the old entry still signs in: %s", a.raw)
		}
		var passkeys int
		var factor string
		_ = db.QueryRow(ctx, `SELECT COUNT(*) FROM passkeys WHERE account_id = ?`, id).Scan(&passkeys)
		_ = db.QueryRow(ctx, `SELECT second_factor FROM accounts WHERE id = ?`, id).Scan(&factor)
		if passkeys != 0 || factor != "" {
			t.Errorf("passkeys %d, second factor %q after the change", passkeys, factor)
		}
		entries := owner.do("GET", "/api/audit-log?action=account.directory_entry_changed", nil).want(t, 200, "audit").items()
		if len(entries) != 1 {
			t.Fatalf("audit entries %v", entries)
		}
		d := entries[0].(map[string]any)["details"].(map[string]any)
		if d["api_access_revoked"] != float64(1) || d["webauthn_credentials_removed"] != float64(1) || d["second_factor_removed"] != true ||
			d["previous_dn"] != leaStaff || d["dn"] != leaContractors {
			t.Errorf("audit details %v", d)
		}
		// The person of the named entry signs in to an account with
		// nothing of the former holder's
		moved := secureClient(s, "192.0.2.144")
		moved.do("POST", "/api/auth/login", map[string]any{"username": "lea.other@fernhill.test", "password": "other-lea-pass"}).want(t, 200, "the named entry")
		if me := moved.do("GET", "/api/me", nil).want(t, 200, "me").data(); me["id"] != id || me["second_factor"] != "" {
			t.Errorf("after the change: %v", me)
		}
	})
}

// A directory account whose entry the directory no longer has: a passkey
// sign-in asks the directory and is refused at once, and the job
// disables the account, which ends its sessions and stops its token.
func TestADirectoryAccountWithoutItsEntryStopsSigningIn(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		owner := s.setup()
		owner.stepUp(ownerPassword)
		d, lea, key, token, id := twoLeas(t, s, owner)
		tom := s.client("192.0.2.145")
		tom.do("POST", "/api/auth/login", map[string]any{"username": "tom.berg@fernhill.test", "password": "tom-directory-pass"}).want(t, 200, "tom")
		script := s.client("192.0.2.146")
		script.bearer = token
		sealer, err := auth.NewSealer("a-test-secret-of-length")
		if err != nil {
			t.Fatal(err)
		}
		ctx := context.Background()

		// The directory cannot be asked: the passkey is refused as a
		// password would be, and the job changes nothing
		d.Close()
		if a := passkeySignIn(t, secureClient(s, "192.0.2.147"), key, ""); a.status != 503 || a.code() != "directory_unavailable" {
			t.Errorf("a passkey while the directory is down: %d %s", a.status, a.raw)
		}
		if _, err := identity.CheckEntries(ctx, db, sealer, s.clock.Now()); err == nil {
			t.Error("the job had an answer from a directory that is down")
		}
		lea.do("GET", "/api/me", nil).want(t, 200, "a directory that is down disables nobody")

		d2, err := fakeldap.Start("127.0.0.1",
			fakeldap.Entry{DN: dirService, Password: dirPassword},
			fakeldap.Entry{DN: leaStaff, Password: "lea-directory-pass", Attrs: map[string][]string{
				"uid": {"lea"}, "mail": {"lea.brandt@fernhill.test"}, "objectClass": {"person"}}},
			fakeldap.Entry{DN: "uid=tom,ou=people,dc=fernhill,dc=test", Password: "tom-directory-pass", Attrs: map[string][]string{
				"uid": {"tom"}, "mail": {"tom.berg@fernhill.test"}, "objectClass": {"person"}}},
		)
		if err != nil {
			t.Fatal(err)
		}
		t.Cleanup(d2.Close)
		owner.stepUp(ownerPassword)
		owner.do("PATCH", "/api/settings/ldap", directorySettings(t, owner, d2, map[string]any{
			"base_dn": "dc=fernhill,dc=test", "user_filter": "(&(objectClass=person)(|(mail={username})(uid={username})))", "group_map": []any{},
			"default_role": "manager",
		})).want(t, 200, "the directory is back")
		passkeySignIn(t, secureClient(s, "192.0.2.148"), key, "").want(t, 200, "the passkey while the entry is there")

		// Every entry gone at once reads as a fault of the directory or
		// its settings: nothing changes
		d2.Remove(leaStaff)
		d2.Remove("uid=tom,ou=people,dc=fernhill,dc=test")
		got, err := identity.CheckEntries(ctx, db, sealer, s.clock.Now())
		if err != nil || !got.Held || len(got.Disabled) != 0 {
			t.Fatalf("every entry gone: %+v %v", got, err)
		}
		d2.Put(fakeldap.Entry{DN: "uid=tom,ou=people,dc=fernhill,dc=test", Password: "tom-directory-pass", Attrs: map[string][]string{
			"uid": {"tom"}, "mail": {"tom.berg@fernhill.test"}, "objectClass": {"person"}}})

		// Lea's entry is gone: her passkey is refused at once
		if a := passkeySignIn(t, secureClient(s, "192.0.2.149"), key, ""); a.status != 403 || a.code() != "account_disabled" {
			t.Errorf("a passkey of a gone entry: %d %s", a.status, a.raw)
		}
		got, err = identity.CheckEntries(ctx, db, sealer, s.clock.Now())
		if err != nil || got.Held || len(got.Disabled) != 1 || got.Disabled[0] != "lea" {
			t.Fatalf("the job: %+v %v", got, err)
		}
		if a := lea.do("GET", "/api/me", nil); a.status != 401 {
			t.Errorf("a session of the gone entry: %d", a.status)
		}
		if a := script.do("GET", "/api/me", nil); a.status != 401 && a.status != 403 {
			t.Errorf("the token of the gone entry: %d %s", a.status, a.raw)
		}
		if u := owner.do("GET", "/api/users/"+id, nil).want(t, 200, "lea").data(); u["status"] != "disabled" {
			t.Errorf("lea after the job: %v", u["status"])
		}
		tom.do("GET", "/api/me", nil).want(t, 200, "tom keeps his session")
		var audited int
		_ = db.QueryRow(ctx, `SELECT COUNT(*) FROM audit_log WHERE action = 'account.directory_entry_gone' AND via = 'system'`).Scan(&audited)
		if audited != 1 {
			t.Errorf("audit entries of the gone entry: %d", audited)
		}

		// An Active Directory entry marked disabled counts as gone
		d2.Put(fakeldap.Entry{DN: "uid=tom,ou=people,dc=fernhill,dc=test", Password: "tom-directory-pass", Attrs: map[string][]string{
			"uid": {"tom"}, "mail": {"tom.berg@fernhill.test"}, "objectClass": {"person"}, "userAccountControl": {"514"}}})
		d2.Put(fakeldap.Entry{DN: leaStaff, Password: "lea-directory-pass", Attrs: map[string][]string{
			"uid": {"lea"}, "mail": {"lea.brandt@fernhill.test"}, "objectClass": {"person"}, "userAccountControl": {"512"}}})
		owner.do("POST", "/api/users/"+id+"/enable", nil).want(t, 200, "an admin enables lea")
		got, err = identity.CheckEntries(ctx, db, sealer, s.clock.Now())
		if err != nil || len(got.Disabled) != 1 || got.Disabled[0] != "tom" {
			t.Fatalf("a disabled entry: %+v %v", got, err)
		}
	})
}
