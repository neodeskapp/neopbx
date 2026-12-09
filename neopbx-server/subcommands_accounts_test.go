package main

import (
	"bytes"
	"context"
	"os"
	"strings"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/auth"
	"github.com/neodeskapp/neopbx/neopbx-server/console/allowfrom"
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/config"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// account makes an account with a password, a session, a second factor
// and failed sign-ins in the isolated data folder's database.
func account(t *testing.T) *store.DB {
	t.Helper()
	ctx := context.Background()
	cfg, err := config.Load(os.Getenv, nil)
	if err != nil {
		t.Fatal(err)
	}
	db, err := openStore(ctx, cfg)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { db.Close() })
	if _, err := db.Migrate(ctx); err != nil {
		t.Fatal(err)
	}
	hash, _ := auth.HashPasswordFrom(strings.NewReader(strings.Repeat("s", 16)), 1000, "old-password")
	err = db.InTx(ctx, func(tx *store.Tx) error {
		id, err := authn.CreateAccount(ctx, tx, authn.NewAccount{Username: "olivia", SystemRole: "owner", PasswordHash: hash}, time.Now())
		if err != nil {
			return err
		}
		now := store.TimeValue(time.Now())
		for _, stmt := range []string{
			`INSERT INTO sessions (token_hash, account_id, created_at, last_seen_at, expires_at) VALUES ('x', ?, ?, ?, ?)`,
		} {
			if _, err := tx.Exec(ctx, stmt, id, now, now, now); err != nil {
				return err
			}
		}
		if _, err := tx.Exec(ctx, `UPDATE accounts SET second_factor = 'totp', totp_secret = 'v1:x' WHERE id = ?`, id); err != nil {
			return err
		}
		_, err = tx.Exec(ctx, `INSERT INTO sign_in_attempts (username, ip, success, at) VALUES ('olivia', '192.0.2.1', 0, ?)`, now)
		return err
	})
	if err != nil {
		t.Fatal(err)
	}
	return db
}

func TestResetPasswordSetsANewOneAndEndsSessions(t *testing.T) {
	isolate(t)
	db := account(t)
	ctx := context.Background()
	var out, errOut bytes.Buffer
	if code := resetPassword([]string{"Olivia", "--remove-second-factor"}, strings.NewReader(""), &out, &errOut); code != 0 {
		t.Fatalf("%d %s", code, errOut.String())
	}
	_, pw, ok := strings.Cut(strings.SplitN(out.String(), "\n", 2)[0], "is: ")
	if !ok || len(pw) != 20 {
		t.Fatalf("output %q", out.String())
	}
	a, _, _ := authn.FindAccount(ctx, db, "olivia")
	if !auth.VerifyPassword(a.PasswordHash, pw) || a.SecondFactor != "" {
		t.Errorf("account after the reset: factor %q", a.SecondFactor)
	}
	var sessions, failures, audit int
	_ = db.QueryRow(ctx, `SELECT COUNT(*) FROM sessions`).Scan(&sessions)
	_ = db.QueryRow(ctx, `SELECT COUNT(*) FROM sign_in_attempts`).Scan(&failures)
	_ = db.QueryRow(ctx, `SELECT COUNT(*) FROM audit_log WHERE action = 'account.password_reset_locally' AND via = 'local'`).Scan(&audit)
	if sessions != 0 || failures != 0 || audit != 1 {
		t.Errorf("sessions %d, failures %d, audit %d", sessions, failures, audit)
	}

	out.Reset()
	if code := resetPassword([]string{"olivia", "--password-stdin"}, strings.NewReader("short\n"), &out, &errOut); code != 1 {
		t.Errorf("a short password from stdin: %d", code)
	}
	if code := resetPassword([]string{"olivia", "--password-stdin"}, strings.NewReader("chosen-by-hand\n"), &out, &errOut); code != 0 {
		t.Fatalf("stdin: %d %s", code, errOut.String())
	}
	a, _, _ = authn.FindAccount(ctx, db, "olivia")
	if !auth.VerifyPassword(a.PasswordHash, "chosen-by-hand") || strings.Contains(out.String(), "chosen-by-hand") {
		t.Errorf("the password from stdin: %q", out.String())
	}
	if code := resetPassword([]string{"nobody"}, strings.NewReader(""), &out, &errOut); code != 1 {
		t.Errorf("an unknown account: %d", code)
	}
	if code := resetPassword(nil, strings.NewReader(""), &out, &errOut); code != 2 {
		t.Errorf("no username: %d", code)
	}
}

func TestConsoleAllowFromClear(t *testing.T) {
	isolate(t)
	db := account(t)
	ctx := context.Background()
	if err := db.SetConfig(ctx, allowfrom.Key, "192.0.2.0/24"); err != nil {
		t.Fatal(err)
	}
	var out, errOut bytes.Buffer
	if code := run([]string{"console-allow-from", "show"}, &out, &errOut); code != 0 || !strings.Contains(out.String(), "192.0.2.0/24") {
		t.Errorf("show: %d %q", code, out.String())
	}
	if code := run([]string{"console-allow-from", "clear"}, &out, &errOut); code != 0 {
		t.Fatalf("clear: %d %s", code, errOut.String())
	}
	if v, ok, _ := db.GetConfig(ctx, allowfrom.Key); ok || v != "" {
		t.Errorf("the list after clear: %q", v)
	}
	if code := run([]string{"console-allow-from"}, &out, &errOut); code != 2 {
		t.Errorf("no argument: %d", code)
	}
}

func TestForgetDirectoryEntryClearsTheDNOfADirectoryAccountOnly(t *testing.T) {
	isolate(t)
	db := account(t)
	ctx := context.Background()
	err := db.InTx(ctx, func(tx *store.Tx) error {
		_, err := authn.CreateAccount(ctx, tx, authn.NewAccount{Username: "lea", IdentitySource: authn.SourceLDAP,
			ExternalID: "uid=lea,ou=people,dc=fernhill,dc=test"}, time.Now())
		return err
	})
	if err != nil {
		t.Fatal(err)
	}
	var out, errOut bytes.Buffer
	if code := run([]string{"forget-directory-entry", "Lea"}, &out, &errOut); code != 0 {
		t.Fatalf("%d %s", code, errOut.String())
	}
	a, _, _ := authn.FindAccount(ctx, db, "lea")
	if a.ExternalID != "" || a.IdentitySource != authn.SourceLDAP {
		t.Errorf("after forgetting: %q %q", a.IdentitySource, a.ExternalID)
	}
	var audit int
	_ = db.QueryRow(ctx, `SELECT COUNT(*) FROM audit_log WHERE action = 'account.directory_entry_forgotten' AND via = 'local' AND details LIKE ?`,
		"%ou=people%").Scan(&audit)
	if audit != 1 {
		t.Errorf("audit entries: %d", audit)
	}
	// A local account has no entry to forget
	if code := run([]string{"forget-directory-entry", "olivia"}, &out, &errOut); code != 1 {
		t.Errorf("a local account: %d", code)
	}
	if code := run([]string{"forget-directory-entry", "nobody"}, &out, &errOut); code != 1 {
		t.Errorf("an unknown account: %d", code)
	}
	if code := run([]string{"forget-directory-entry"}, &out, &errOut); code != 2 {
		t.Errorf("no username: %d", code)
	}
}
