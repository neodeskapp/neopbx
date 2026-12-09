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

// Ended counts what EndCredentials ended.
type Ended struct {
	Sessions     int64
	AppSessions  int64
	Tokens       int64
	Passkeys     int64
	SecondFactor bool
}

// EndCredentials ends every way to sign in to the account or act as it
// that existed before: console and app sessions with their step-ups,
// sign-in challenges, impersonations that speak for it, API tokens,
// passkeys, the second factor and recovery codes, the password and the
// links that set one, app invitations, an address change that waits,
// web push subscriptions, the secret of faxes sent by mail and click to
// call pairings that were approved but have no token yet. An
// identity provider's person who takes over a local account
// (console/identity) gets it with nothing of its former holder's left.
func EndCredentials(ctx context.Context, tx *store.Tx, id int64, now time.Time) (Ended, error) {
	var e Ended
	count := func(query string) (int64, error) {
		res, err := tx.Exec(ctx, query, id)
		if err != nil {
			return 0, err
		}
		n, _ := res.RowsAffected()
		return n, nil
	}
	var err error
	if e.AppSessions, err = appsession.EndAccount(ctx, tx, id); err != nil {
		return e, err
	}
	if e.Sessions, err = count(`DELETE FROM sessions WHERE account_id = ?`); err != nil {
		return e, err
	}
	if err := endAccess(ctx, tx, id); err != nil {
		return e, err
	}
	res, err := tx.Exec(ctx, `UPDATE api_tokens SET revoked_at = ? WHERE account_id = ? AND revoked_at IS NULL`, store.TimeValue(now), id)
	if err != nil {
		return e, err
	}
	e.Tokens, _ = res.RowsAffected()
	if e.Passkeys, err = count(`DELETE FROM passkeys WHERE account_id = ?`); err != nil {
		return e, err
	}
	var factor string
	if err := tx.QueryRow(ctx, `SELECT second_factor FROM accounts WHERE id = ?`, id).Scan(&factor); err != nil {
		return e, err
	}
	e.SecondFactor = factor != ""
	if _, err := tx.Exec(ctx, `UPDATE accounts SET password_hash = '', second_factor = '', totp_secret = '', totp_pending_secret = '',
		recovery_codes = '', updated_at = ? WHERE id = ?`, store.TimeValue(now), id); err != nil {
		return e, err
	}
	if _, err := tx.Exec(ctx, `UPDATE app_invitations SET state = 'withdrawn', ended_at = ? WHERE account_id = ? AND state = 'open'`,
		store.TimeValue(now), id); err != nil {
		return e, err
	}
	for _, query := range []string{
		`DELETE FROM password_links WHERE account_id = ?`,
		`DELETE FROM email_confirmations WHERE account_id = ?`,
		`DELETE FROM push_subscriptions WHERE account_id = ?`,
		`DELETE FROM fax_mail_secrets WHERE account_id = ?`,
		// A pairing approved but not yet polled would make a token
		`DELETE FROM click_to_call_pairings WHERE account_id = ?`,
	} {
		if _, err := tx.Exec(ctx, query, id); err != nil {
			return e, err
		}
	}
	return e, nil
}
