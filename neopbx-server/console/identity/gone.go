package identity

import (
	"context"
	"database/sql"
	"encoding/json"
	"errors"
	"strings"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/auth"
	"github.com/neodeskapp/neopbx/neopbx-server/auth/ldap"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/auditlog"
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/lifecycle"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/eventlog"
)

// A directory account signs in with its directory password only while the
// directory has its entry. What signs in without the password (a passkey,
// a session, an app session, an API token) follows the entry too:
//
//   - A passkey sign-in asks the directory each time (directory.Holds) and
//     passes only when the user filter finds the entry and it is not
//     disabled; a directory that cannot be reached refuses it.
//   - The job "directory entries" (CheckEntries, every EntryInterval) asks
//     for the entry of every directory account by its DN and disables an
//     account only on a clear answer for that entry (no such object, or
//     disabled in Active Directory) heard in two runs in a row. It enables
//     the accounts it disabled again when their entry is back, unless an
//     admin enabled or disabled them meanwhile. An entry that was missing
//     and is back may be another person's, so that account comes back
//     with its credentials ended (lifecycle.EndCredentials).
//
// The job never acts on a search that found less than it should: an entry
// the user filter no longer finds, a referral, a directory that cannot be
// reached. When the directory says of too many entries at once that they
// are gone, it holds back and tells the admins instead (CheckHeld).

// EntryInterval is how often the job asks the directory for the entries
// of the directory accounts.
const EntryInterval = 15 * time.Minute

// confirmAfter is how long the job waits between hearing that an entry is
// gone and disabling the account: the next run must hear it again.
const confirmAfter = EntryInterval / 2

// CheckStateKey is the server_config key of the job's last run.
const CheckStateKey = "identity.directory_check"

// CheckState is the job's last run, for the Admin home.
type CheckState struct {
	At httpx.Time `json:"at"`
	// Held is set when the directory said of too many entries at once
	// that they are gone and the job changed nothing.
	Held bool `json:"held"`
	// Gone and Accounts count the entries the directory said are gone and
	// the active directory accounts asked for.
	Gone     int `json:"gone"`
	Accounts int `json:"accounts"`
}

// ReadCheckState reads the job's last run; false before the first one.
func ReadCheckState(ctx context.Context, q store.Querier) (CheckState, bool, error) {
	var raw string
	err := q.QueryRow(ctx, `SELECT value FROM server_config WHERE key = ?`, CheckStateKey).Scan(&raw)
	if errors.Is(err, sql.ErrNoRows) {
		return CheckState{}, false, nil
	}
	if err != nil {
		return CheckState{}, false, err
	}
	var s CheckState
	if err := json.Unmarshal([]byte(raw), &s); err != nil {
		return CheckState{}, false, nil
	}
	return s, true, nil
}

// Holds asks the directory whether the account's entry still signs in.
func (d directory) Holds(ctx context.Context, a authn.Account) error {
	set, err := LoadDirectory(ctx, d.s.db)
	if err != nil {
		return err
	}
	cfg, err := d.s.LDAPConfig(set)
	if err != nil {
		return authn.ErrDirectoryDown
	}
	states, err := ldap.EntryStates(ctx, cfg, Dialer(set), []string{a.ExternalID})
	if err != nil {
		d.s.log("directory entry of %s: %v", a.Username, err)
		return authn.ErrDirectoryDown
	}
	if states[0] != ldap.EntryHere {
		return authn.ErrEntryGone
	}
	return nil
}

// Checked is what CheckEntries did.
type Checked struct {
	// Accounts is how many active directory accounts it asked for.
	Accounts int
	// Waiting names the accounts whose entry it heard gone for the first
	// time, Disabled those it disabled, Enabled those it enabled again.
	Waiting, Disabled, Enabled []string
	// Held is set when the directory said of too many entries at once
	// that they are gone, and nothing was disabled.
	Held bool
}

// tooMany says whether gone of active entries at once looks like a fault
// of the directory or its settings rather than people who left: all of
// several, or at least three and half of them.
func tooMany(gone, active int) bool {
	return (gone >= 2 && gone == active) || (gone >= 3 && 2*gone >= active)
}

// CheckEntries runs the check once (see the top of this file).
func CheckEntries(ctx context.Context, db *store.DB, sealer *auth.Sealer, now time.Time) (Checked, error) {
	var out Checked
	set, err := LoadDirectory(ctx, db)
	if err != nil || !set.Enabled || set.Host == "" {
		return out, err
	}
	type acct struct {
		id           int64
		name, dn     string
		active       bool
		goneSince    time.Time
		disabledByUs bool
		// reason is why the job disabled it: missing or disabled
		reason string
	}
	var list []acct
	rows, err := db.Query(ctx, `SELECT id, username, external_id, status, directory_gone_since, directory_disabled_at IS NOT NULL,
		directory_disabled_reason FROM accounts WHERE identity_source = 'ldap' AND (status = ? OR directory_disabled_at IS NOT NULL) ORDER BY id`, access.StatusActive)
	if err != nil {
		return out, err
	}
	for rows.Next() {
		var a acct
		var status string
		var since httpx.Time
		if err := rows.Scan(&a.id, &a.name, &a.dn, &status, &since, &a.disabledByUs, &a.reason); err != nil {
			rows.Close()
			return out, err
		}
		a.active = status == access.StatusActive
		a.goneSince = since.Time
		list = append(list, a)
	}
	rows.Close()
	if err := rows.Err(); err != nil {
		return out, err
	}
	if len(list) == 0 {
		return out, nil
	}
	cfg, err := LDAPConfigOf(sealer, set)
	if err != nil {
		return out, err
	}
	dns := make([]string, len(list))
	for i, a := range list {
		dns[i] = a.dn
	}
	states, err := ldap.EntryStates(ctx, cfg, Dialer(set), dns)
	if err != nil {
		return out, err
	}
	gone := 0
	for i, a := range list {
		if a.active {
			out.Accounts++
			if states[i] == ldap.EntryMissing || states[i] == ldap.EntryDisabled {
				gone++
			}
		}
	}
	out.Held = tooMany(gone, out.Accounts)
	was, _, err := ReadCheckState(ctx, db)
	if err != nil {
		return out, err
	}
	actor := auditlog.Actor{Via: auditlog.ViaSystem}
	for i, a := range list {
		var err error
		switch st := states[i]; {
		case st == ldap.EntryHere:
			err = db.InTx(ctx, func(tx *store.Tx) error {
				if !a.goneSince.IsZero() {
					if _, err := tx.Exec(ctx, `UPDATE accounts SET directory_gone_since = NULL WHERE id = ?`, a.id); err != nil {
						return err
					}
				}
				if a.active || !a.disabledByUs {
					return nil
				}
				// Only while the account is still the job's: an admin may
				// have enabled or disabled it since the list was read
				if ok, err := claim(ctx, tx, `UPDATE accounts SET updated_at = ? WHERE id = ? AND status = ? AND directory_disabled_at IS NOT NULL`,
					store.TimeValue(now), a.id, access.StatusDisabled); err != nil || !ok {
					return err
				}
				if err := lifecycle.Enable(ctx, tx, a.id, now); err != nil {
					return err
				}
				details := map[string]any{"username": a.name, "dn": a.dn, "reason": a.reason}
				// An entry the directory had no object of and has again
				// is a new object, which may be another person's (a
				// directory that reuses a name): the account comes back
				// with nothing of its former holder's, as after a change
				// of entry. An entry Active Directory disabled and enabled
				// again is the same object and keeps its credentials.
				if a.reason == "missing" {
					ended, err := lifecycle.EndCredentials(ctx, tx, a.id, now)
					if err != nil {
						return err
					}
					if err := notePhones(ctx, tx, a.name, "directory", ended, now); err != nil {
						return err
					}
					details = endedDetails(details, ended)
				}
				if err := auditlog.Write(ctx, tx, actor, auditlog.Entry{Action: "account.directory_entry_back", TargetType: "account",
					TargetID: itoa(a.id), Details: details}); err != nil {
					return err
				}
				out.Enabled = append(out.Enabled, a.name)
				return nil
			})
		case !a.active || out.Held || (st != ldap.EntryMissing && st != ldap.EntryDisabled):
			// An unclear answer proves nothing either way
		case a.goneSince.IsZero():
			_, err = db.Exec(ctx, `UPDATE accounts SET directory_gone_since = ? WHERE id = ?`, store.TimeValue(now), a.id)
			out.Waiting = append(out.Waiting, a.name)
		default:
			if now.Sub(a.goneSince) < confirmAfter {
				continue
			}
			reason := "missing"
			if st == ldap.EntryDisabled {
				reason = "disabled"
			}
			disabled := false
			err = db.InTx(ctx, func(tx *store.Tx) error {
				// Only while the account is as the list was read: an
				// admin who disabled it meanwhile keeps it
				if ok, err := claim(ctx, tx, `UPDATE accounts SET directory_gone_since = NULL WHERE id = ? AND status = ? AND directory_gone_since IS NOT NULL`,
					a.id, access.StatusActive); err != nil || !ok {
					return err
				}
				disabled = true
				if err := lifecycle.Disable(ctx, tx, a.id, now); err != nil {
					return err
				}
				if _, err := tx.Exec(ctx, `UPDATE accounts SET directory_disabled_at = ?, directory_disabled_reason = ?, directory_gone_since = NULL WHERE id = ?`,
					store.TimeValue(now), reason, a.id); err != nil {
					return err
				}
				return auditlog.Write(ctx, tx, actor, auditlog.Entry{Action: "account.directory_entry_gone", TargetType: "account",
					TargetID: itoa(a.id), Details: map[string]any{"username": a.name, "dn": a.dn, "reason": reason}})
			})
			if errors.Is(err, lifecycle.ErrLastOwner) {
				err = nil
				continue
			}
			if err == nil && disabled {
				out.Disabled = append(out.Disabled, a.name)
			}
		}
		if err != nil {
			return out, err
		}
	}
	state := CheckState{At: httpx.TimeOf(now), Held: out.Held, Gone: gone, Accounts: out.Accounts}
	raw, _ := json.Marshal(state)
	if err := db.SetConfig(ctx, CheckStateKey, string(raw)); err != nil {
		return out, err
	}
	// The event log, which mails the admins (topic accounts)
	if out.Held && !was.Held {
		if err := eventlog.Write(ctx, db, eventlog.CodeDirectoryCheckHeld, map[string]string{"gone": itoa(int64(gone)),
			"accounts": itoa(int64(out.Accounts))}, now); err != nil {
			return out, err
		}
	}
	for code, names := range map[string][]string{eventlog.CodeDirectoryDisabled: out.Disabled, eventlog.CodeDirectoryEnabled: out.Enabled} {
		if len(names) == 0 {
			continue
		}
		if err := eventlog.Write(ctx, db, code, map[string]string{"count": itoa(int64(len(names))), "names": nameList(names)}, now); err != nil {
			return out, err
		}
	}
	return out, nil
}

// claim runs a conditional UPDATE of one account and says whether it
// matched, so the job acts on an account only while it is as the job read
// it.
func claim(ctx context.Context, tx *store.Tx, query string, args ...any) (bool, error) {
	res, err := tx.Exec(ctx, query, args...)
	if err != nil {
		return false, err
	}
	n, err := res.RowsAffected()
	return n == 1, err
}

// nameList is up to ten names, for an event's sentence.
func nameList(names []string) string {
	if len(names) > 10 {
		return strings.Join(names[:10], ", ") + ", …"
	}
	return strings.Join(names, ", ")
}
