// Package lifecycle changes an account's state: disable, enable, delete
// and the system role, with the rules that keep the server usable.
//
// A disabled account cannot sign in, its sessions end at once and its
// API tokens are refused at their next use. The last active owner can be
// neither disabled, deleted nor lose the owner role, so there is always
// someone who can do everything.
package lifecycle

import (
	"context"
	"errors"
	"strconv"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/auth"
	"github.com/neodeskapp/neopbx/neopbx-server/console/appsession"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// ErrLastOwner is the error for a change that leaves no active owner.
var ErrLastOwner = errors.New("lifecycle: the last owner must stay an active owner")

// otherOwners counts the active owners besides the account.
func otherOwners(ctx context.Context, q store.Querier, id int64) (int, error) {
	var n int
	err := q.QueryRow(ctx, `SELECT COUNT(*) FROM accounts WHERE system_role = ? AND status = 'active' AND id <> ?`, auth.RoleOwner, id).Scan(&n)
	return n, err
}

func isActiveOwner(ctx context.Context, q store.Querier, id int64) (bool, error) {
	var n int
	err := q.QueryRow(ctx, `SELECT COUNT(*) FROM accounts WHERE id = ? AND system_role = ? AND status = 'active'`, id, auth.RoleOwner).Scan(&n)
	return n == 1, err
}

// guardOwner refuses a change that would take the last active owner away.
func guardOwner(ctx context.Context, q store.Querier, id int64) error {
	owner, err := isActiveOwner(ctx, q, id)
	if err != nil || !owner {
		return err
	}
	n, err := otherOwners(ctx, q, id)
	if err != nil {
		return err
	}
	if n == 0 {
		return ErrLastOwner
	}
	return nil
}

// Disable disables the account and ends its sessions and sign-in
// challenges.
func Disable(ctx context.Context, tx *store.Tx, id int64, now time.Time) error {
	if err := guardOwner(ctx, tx, id); err != nil {
		return err
	}
	if _, err := tx.Exec(ctx, `UPDATE accounts SET status = 'disabled', disabled_at = ?, updated_at = ? WHERE id = ?`,
		store.TimeValue(now), store.TimeValue(now), id); err != nil {
		return err
	}
	return endAccess(ctx, tx, id)
}

// Enable makes a disabled account active again.
func Enable(ctx context.Context, tx *store.Tx, id int64, now time.Time) error {
	_, err := tx.Exec(ctx, `UPDATE accounts SET status = 'active', disabled_at = NULL, updated_at = ? WHERE id = ?`, store.TimeValue(now), id)
	return err
}

// Delete removes the account with its sessions, tokens, memberships and
// panel access rows.
func Delete(ctx context.Context, tx *store.Tx, id int64) error {
	if err := guardOwner(ctx, tx, id); err != nil {
		return err
	}
	if _, err := tx.Exec(ctx, `UPDATE sessions SET impersonating_id = NULL WHERE impersonating_id = ?`, id); err != nil {
		return err
	}
	if _, err := tx.Exec(ctx, `DELETE FROM panel_access WHERE subject = ?`, "account:"+strconv.FormatInt(id, 10)); err != nil {
		return err
	}
	_, err := tx.Exec(ctx, `DELETE FROM accounts WHERE id = ?`, id)
	return err
}

// SetSystemRole gives the account a system role ("" takes it away).
func SetSystemRole(ctx context.Context, tx *store.Tx, id int64, role string, now time.Time) error {
	if role != auth.RoleOwner {
		if err := guardOwner(ctx, tx, id); err != nil {
			return err
		}
	}
	_, err := tx.Exec(ctx, `UPDATE accounts SET system_role = ?, updated_at = ? WHERE id = ?`, role, store.TimeValue(now), id)
	return err
}

// endAccess ends the account's sessions, challenges and the impersonations
// that speak for it.
func endAccess(ctx context.Context, tx *store.Tx, id int64) error {
	if _, err := appsession.EndAccount(ctx, tx, id); err != nil {
		return err
	}
	for _, stmt := range []string{
		`DELETE FROM sessions WHERE account_id = ?`,
		`DELETE FROM sign_in_challenges WHERE account_id = ?`,
		`UPDATE sessions SET impersonating_id = NULL, impersonation_reason = '', impersonation_started_at = NULL,
			impersonation_expires_at = NULL, impersonation_extended = 0 WHERE impersonating_id = ?`,
	} {
		if _, err := tx.Exec(ctx, stmt, id); err != nil {
			return err
		}
	}
	return nil
}

// EndAccess ends every session and challenge of the account, for a
// password change by someone else and for "sign out everywhere".
func EndAccess(ctx context.Context, tx *store.Tx, id int64) error { return endAccess(ctx, tx, id) }
