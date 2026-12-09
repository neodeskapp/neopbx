package identity

import (
	"context"
	"errors"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/auth"
	"github.com/neodeskapp/neopbx/neopbx-server/auth/ldap"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/auditlog"
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/lifecycle"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// A directory account signs in with its directory password only while the
// directory has its entry. What signs in without the password (a passkey,
// a session, an app session, an API token) follows the entry too: a
// passkey sign-in asks the directory each time (directory.Holds), and
// the job "directory entries" disables an account whose entry the
// directory no longer has (CheckEntries), which ends its sessions and
// stops its API tokens. An admin enables it again.

// EntryInterval is how often the job asks the directory for the entries
// of the directory accounts.
const EntryInterval = 15 * time.Minute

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
	gone, err := ldap.Gone(ctx, cfg, Dialer(set), []string{a.ExternalID})
	if err != nil {
		d.s.log("directory entry of %s: %v", a.Username, err)
		return authn.ErrDirectoryDown
	}
	if gone[0] {
		return authn.ErrEntryGone
	}
	return nil
}

// Checked is what CheckEntries did.
type Checked struct {
	// Accounts is how many active directory accounts it asked for.
	Accounts int
	// Disabled names the accounts it disabled.
	Disabled []string
	// Held is set when every entry was gone and nothing changed.
	Held bool
}

// CheckEntries asks the directory for the entry of every active directory
// account and disables the accounts whose entry it no longer has (ldap.Gone),
// with the audit entry account.directory_entry_gone. When the directory
// cannot be asked nothing changes. When it has none of several entries,
// that is taken for a directory or settings fault (a wrong base DN or
// user filter) and nothing changes either. The last active owner stays
// (lifecycle.ErrLastOwner).
func CheckEntries(ctx context.Context, db *store.DB, sealer *auth.Sealer, now time.Time) (Checked, error) {
	var out Checked
	set, err := LoadDirectory(ctx, db)
	if err != nil || !set.Enabled || set.Host == "" {
		return out, err
	}
	type acct struct {
		id       int64
		name, dn string
	}
	var list []acct
	rows, err := db.Query(ctx, `SELECT id, username, external_id FROM accounts WHERE identity_source = 'ldap' AND status = ? ORDER BY id`,
		access.StatusActive)
	if err != nil {
		return out, err
	}
	for rows.Next() {
		var a acct
		if err := rows.Scan(&a.id, &a.name, &a.dn); err != nil {
			rows.Close()
			return out, err
		}
		list = append(list, a)
	}
	rows.Close()
	if err := rows.Err(); err != nil {
		return out, err
	}
	out.Accounts = len(list)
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
	gone, err := ldap.Gone(ctx, cfg, Dialer(set), dns)
	if err != nil {
		return out, err
	}
	n := 0
	for _, g := range gone {
		if g {
			n++
		}
	}
	if n > 1 && n == len(list) {
		out.Held = true
		return out, nil
	}
	actor := auditlog.Actor{Via: auditlog.ViaSystem}
	for i, a := range list {
		if !gone[i] {
			continue
		}
		err := db.InTx(ctx, func(tx *store.Tx) error {
			if err := lifecycle.Disable(ctx, tx, a.id, now); err != nil {
				return err
			}
			return auditlog.Write(ctx, tx, actor, auditlog.Entry{Action: "account.directory_entry_gone", TargetType: "account",
				TargetID: itoa(a.id), Details: map[string]any{"username": a.name, "dn": a.dn}})
		})
		if errors.Is(err, lifecycle.ErrLastOwner) {
			continue
		}
		if err != nil {
			return out, err
		}
		out.Disabled = append(out.Disabled, a.name)
	}
	return out, nil
}
