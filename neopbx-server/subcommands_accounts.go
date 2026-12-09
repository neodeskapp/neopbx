package main

import (
	"bufio"
	"context"
	"errors"
	"flag"
	"fmt"
	"io"
	"os"
	"os/user"
	"strings"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/auth"
	"github.com/neodeskapp/neopbx/neopbx-server/console/allowfrom"
	"github.com/neodeskapp/neopbx/neopbx-server/console/auditlog"
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/config"
	"github.com/neodeskapp/neopbx/neopbx-server/console/lifecycle"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// The local commands of the sign-in part (this file sorts after
// subcommands.go, whose init makes the table). They run on the server
// machine with the server's settings and need no sign-in: whoever can run
// them can read the database anyway.

func init() {
	subcommands["reset-password"] = subcommand{
		usage: "reset-password USERNAME [--password-stdin] [--remove-second-factor]   set a new password and end the account's sessions",
		run:   runResetPassword,
	}
	subcommands["forget-directory-entry"] = subcommand{
		usage: "forget-directory-entry USERNAME   let the next directory sign-in of this name take the account (after its entry moved)",
		run:   runForgetDirectoryEntry,
	}
	subcommands["console-allow-from"] = subcommand{
		usage: "console-allow-from show | clear   show or clear the console's network allow list",
		run:   runConsoleAllowFrom,
	}
}

// localStore opens and migrates the database the settings name.
func localStore(ctx context.Context, stderr io.Writer) (*store.DB, bool) {
	cfg, err := config.Load(os.Getenv, nil)
	if err != nil {
		fmt.Fprintf(stderr, "neopbx-server: %v\n", err)
		return nil, false
	}
	db, err := openStore(ctx, cfg)
	if err != nil {
		fmt.Fprintf(stderr, "neopbx-server: %v\n", err)
		return nil, false
	}
	if _, err := db.Migrate(ctx); err != nil {
		db.Close()
		fmt.Fprintf(stderr, "neopbx-server: %v\n", err)
		return nil, false
	}
	return db, true
}

// localActor is who the audit log names for a local command: $USER, or
// the user the process runs as where $USER is not set (docker exec -u).
func localActor() auditlog.Actor {
	name := os.Getenv("USER")
	if name == "" {
		if u, err := user.Current(); err == nil {
			name = u.Username
		}
	}
	if name == "" {
		name = "local"
	}
	return auditlog.Actor{Name: name, Via: auditlog.ViaLocal}
}

// runResetPassword is "reset-password": a new password for a local
// account, from standard input or made up and printed. The account's
// sessions end, its failed sign-ins are forgotten, and with
// --remove-second-factor its second factor is turned off.
func runResetPassword(args []string, stdout, stderr io.Writer) int {
	return resetPassword(args, os.Stdin, stdout, stderr)
}

func resetPassword(args []string, stdin io.Reader, stdout, stderr io.Writer) int {
	fs := flag.NewFlagSet("reset-password", flag.ContinueOnError)
	fs.SetOutput(stderr)
	fromStdin := fs.Bool("password-stdin", false, "read the new password from standard input")
	dropFactor := fs.Bool("remove-second-factor", false, "turn the account's second factor off")
	var username string
	if len(args) > 0 && !strings.HasPrefix(args[0], "-") {
		username, args = args[0], args[1:]
	}
	if err := fs.Parse(args); err != nil || username == "" || fs.NArg() > 0 {
		fmt.Fprintln(stderr, "usage: neopbx-server "+subcommands["reset-password"].usage)
		return exitUsage
	}
	password := ""
	if *fromStdin {
		line, err := bufio.NewReader(stdin).ReadString('\n')
		if err != nil && !errors.Is(err, io.EOF) {
			fmt.Fprintf(stderr, "neopbx-server: read the password: %v\n", err)
			return exitFailed
		}
		password = strings.TrimRight(line, "\r\n")
		if err := auth.CheckNewPassword(password); err != nil {
			fmt.Fprintf(stderr, "neopbx-server: %v\n", err)
			return exitFailed
		}
	} else {
		var err error
		if password, err = auth.RandomPassword(20); err != nil {
			fmt.Fprintf(stderr, "neopbx-server: %v\n", err)
			return exitFailed
		}
	}
	hash, err := auth.HashPassword(password)
	if err != nil {
		fmt.Fprintf(stderr, "neopbx-server: %v\n", err)
		return exitFailed
	}
	ctx, cancel := context.WithTimeout(context.Background(), time.Minute)
	defer cancel()
	db, ok := localStore(ctx, stderr)
	if !ok {
		return exitFailed
	}
	defer db.Close()
	a, found, err := authn.FindAccount(ctx, db, username)
	if err != nil {
		fmt.Fprintf(stderr, "neopbx-server: %v\n", err)
		return exitFailed
	}
	if !found {
		fmt.Fprintf(stderr, "neopbx-server: there is no account %q\n", authn.NormalizeUsername(username))
		return exitFailed
	}
	if a.IdentitySource != authn.SourceLocal {
		fmt.Fprintf(stderr, "neopbx-server: %s signs in through %s and has no password here\n", a.Username, a.IdentitySource)
		return exitFailed
	}
	now := time.Now()
	err = db.InTx(ctx, func(tx *store.Tx) error {
		if err := authn.SetPassword(ctx, tx, a.ID, hash, now); err != nil {
			return err
		}
		if err := lifecycle.EndAccess(ctx, tx, a.ID); err != nil {
			return err
		}
		if _, err := tx.Exec(ctx, `DELETE FROM sign_in_attempts WHERE username = ? AND success = 0`, a.Username); err != nil {
			return err
		}
		if *dropFactor {
			if _, err := tx.Exec(ctx, `UPDATE accounts SET second_factor = '', totp_secret = '', totp_pending_secret = '', recovery_codes = '' WHERE id = ?`, a.ID); err != nil {
				return err
			}
		}
		return auditlog.Write(ctx, tx, localActor(), auditlog.Entry{Action: "account.password_reset_locally", TargetType: "account",
			TargetID: fmt.Sprint(a.ID), Details: map[string]any{"username": a.Username, "second_factor_removed": *dropFactor}})
	})
	if err != nil {
		fmt.Fprintf(stderr, "neopbx-server: %v\n", err)
		return exitFailed
	}
	if *fromStdin {
		fmt.Fprintf(stdout, "The password of %s is set and its sessions have ended.\n", a.Username)
	} else {
		fmt.Fprintf(stdout, "The new password of %s is: %s\nIts sessions have ended. Change the password after signing in.\n", a.Username, password)
	}
	if a.Status != "active" {
		fmt.Fprintf(stdout, "The account is disabled; enable it in the console to sign in.\n")
	}
	return exitOK
}

// runConsoleAllowFrom is "console-allow-from show" and "console-allow-from
// clear", the way back in for an admin the allow list locked out. A
// running server reads the change within seconds.
func runConsoleAllowFrom(args []string, stdout, stderr io.Writer) int {
	if len(args) != 1 || (args[0] != "show" && args[0] != "clear") {
		fmt.Fprintln(stderr, "usage: neopbx-server "+subcommands["console-allow-from"].usage)
		return exitUsage
	}
	ctx, cancel := context.WithTimeout(context.Background(), time.Minute)
	defer cancel()
	db, ok := localStore(ctx, stderr)
	if !ok {
		return exitFailed
	}
	defer db.Close()
	value, _, err := db.GetConfig(ctx, allowfrom.Key)
	if err != nil {
		fmt.Fprintf(stderr, "neopbx-server: %v\n", err)
		return exitFailed
	}
	if args[0] == "show" {
		if value == "" {
			fmt.Fprintln(stdout, "The console takes requests from every address.")
		} else {
			fmt.Fprintf(stdout, "The console takes requests only from: %s\n", value)
		}
		return exitOK
	}
	err = db.InTx(ctx, func(tx *store.Tx) error {
		if _, err := tx.Exec(ctx, `DELETE FROM server_config WHERE key = ?`, allowfrom.Key); err != nil {
			return err
		}
		return auditlog.Write(ctx, tx, localActor(), auditlog.Entry{Action: "settings.allow_from_cleared", TargetType: "settings",
			TargetID: "accounts", Details: map[string]any{"was": value}})
	})
	if err != nil {
		fmt.Fprintf(stderr, "neopbx-server: %v\n", err)
		return exitFailed
	}
	fmt.Fprintln(stdout, "The allow list is cleared: the console takes requests from every address again.")
	return exitOK
}

// runForgetDirectoryEntry is "forget-directory-entry": a directory account
// keeps the DN of the entry it was made for, and a sign-in of another
// entry with the same name is refused. When the person's entry moved to
// another DN, this forgets the stored one; the next directory sign-in of
// the account's name takes the account and the audit log says
// account.directory_entry_changed with the new DN.
func runForgetDirectoryEntry(args []string, stdout, stderr io.Writer) int {
	if len(args) != 1 || strings.HasPrefix(args[0], "-") {
		fmt.Fprintln(stderr, "usage: neopbx-server "+subcommands["forget-directory-entry"].usage)
		return exitUsage
	}
	ctx, cancel := context.WithTimeout(context.Background(), time.Minute)
	defer cancel()
	db, ok := localStore(ctx, stderr)
	if !ok {
		return exitFailed
	}
	defer db.Close()
	a, found, err := authn.FindAccount(ctx, db, args[0])
	if err != nil {
		fmt.Fprintf(stderr, "neopbx-server: %v\n", err)
		return exitFailed
	}
	if !found {
		fmt.Fprintf(stderr, "neopbx-server: there is no account %q\n", authn.NormalizeUsername(args[0]))
		return exitFailed
	}
	if a.IdentitySource != authn.SourceLDAP {
		fmt.Fprintf(stderr, "neopbx-server: %s does not sign in through the directory\n", a.Username)
		return exitFailed
	}
	err = db.InTx(ctx, func(tx *store.Tx) error {
		if _, err := tx.Exec(ctx, `UPDATE accounts SET external_id = '', updated_at = ? WHERE id = ?`, store.TimeValue(time.Now()), a.ID); err != nil {
			return err
		}
		return auditlog.Write(ctx, tx, localActor(), auditlog.Entry{Action: "account.directory_entry_forgotten", TargetType: "account",
			TargetID: fmt.Sprint(a.ID), Details: map[string]any{"username": a.Username, "dn": a.ExternalID}})
	})
	if err != nil {
		fmt.Fprintf(stderr, "neopbx-server: %v\n", err)
		return exitFailed
	}
	fmt.Fprintf(stdout, "%s no longer belongs to %s. The next directory sign-in of this name takes the account.\n", a.Username, a.ExternalID)
	return exitOK
}
