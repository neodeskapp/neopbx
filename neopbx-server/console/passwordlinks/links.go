// Package passwordlinks keeps the one-time links that set an account's
// password: an admin makes one for a new account or a forgotten password,
// and the person opens it and chooses a password. Until mail
// is set up the admin gets the link and passes it on; with mail the link
// can also go to the account's address (console/securitymail). A person
// can ask for a link on the sign-in page (CreateReset): it lives
// ResetLifetime, and it is mailed only, never shown.
//
// A link is the console address /set-password#<token>; the token is in
// the fragment, so it reaches no server log and no Referer. The store
// keeps the SHA-256 of the token. A link works once and ends after
// Lifetime; a new link for the same account ends the older ones.
package passwordlinks

import (
	"context"
	"database/sql"
	"errors"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/auth"
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// Lifetime is how long a link an admin makes works, ResetLifetime one the
// person asked for on the sign-in page.
const (
	Lifetime      = 72 * time.Hour
	ResetLifetime = time.Hour
)

// Path is the console page that takes the token in its fragment.
const Path = "/set-password"

// ErrInvalid is the error for a link that is unknown, used or expired.
var ErrInvalid = errors.New("passwordlinks: the link is unknown, used or expired")

// Create makes a link for the account and ends its older ones. It returns
// the token and the link's end.
func Create(ctx context.Context, tx *store.Tx, accountID, createdBy int64, now time.Time) (string, time.Time, error) {
	return create(ctx, tx, accountID, createdBy, now, Lifetime)
}

// CreateReset makes the link a person asked for on the sign-in page.
func CreateReset(ctx context.Context, tx *store.Tx, accountID int64, now time.Time) (string, time.Time, error) {
	return create(ctx, tx, accountID, 0, now, ResetLifetime)
}

// RecentReset reports whether the account got a link it asked for since
// the given time, so a flood of requests sends one mail.
func RecentReset(ctx context.Context, q store.Querier, accountID int64, since time.Time) (bool, error) {
	var n int
	err := q.QueryRow(ctx, `SELECT COUNT(*) FROM password_links WHERE account_id = ? AND created_by IS NULL AND created_at > ?`,
		accountID, store.TimeValue(since)).Scan(&n)
	return n > 0, err
}

func create(ctx context.Context, tx *store.Tx, accountID, createdBy int64, now time.Time, lifetime time.Duration) (string, time.Time, error) {
	token, err := auth.NewToken()
	if err != nil {
		return "", time.Time{}, err
	}
	if _, err := tx.Exec(ctx, `DELETE FROM password_links WHERE account_id = ? AND used_at IS NULL`, accountID); err != nil {
		return "", time.Time{}, err
	}
	var by any
	if createdBy != 0 {
		by = createdBy
	}
	end := now.Add(lifetime)
	_, err = tx.Exec(ctx, `INSERT INTO password_links (token_hash, account_id, created_by, created_at, expires_at) VALUES (?, ?, ?, ?, ?)`,
		auth.HashToken(token), accountID, by, store.TimeValue(now), store.TimeValue(end))
	return token, end, err
}

// Peek reads the account of a live link without using it.
func Peek(ctx context.Context, q store.Querier, token string, now time.Time) (int64, error) {
	id, _, err := PeekEnd(ctx, q, token, now)
	return id, err
}

// PeekEnd is Peek with the link's end.
func PeekEnd(ctx context.Context, q store.Querier, token string, now time.Time) (int64, time.Time, error) {
	if len(token) != 64 {
		return 0, time.Time{}, ErrInvalid
	}
	var id int64
	var end httpx.Time
	err := q.QueryRow(ctx, `SELECT account_id, expires_at FROM password_links WHERE token_hash = ? AND used_at IS NULL AND expires_at > ?`,
		auth.HashToken(token), store.TimeValue(now)).Scan(&id, &end)
	if errors.Is(err, sql.ErrNoRows) {
		return 0, time.Time{}, ErrInvalid
	}
	return id, end.Time, err
}

// Use marks a live link used and returns its account. Of two requests
// with the same link only one gets it.
func Use(ctx context.Context, tx *store.Tx, token string, now time.Time) (int64, error) {
	id, err := Peek(ctx, tx, token, now)
	if err != nil {
		return 0, err
	}
	res, err := tx.Exec(ctx, `UPDATE password_links SET used_at = ? WHERE token_hash = ? AND used_at IS NULL`,
		store.TimeValue(now), auth.HashToken(token))
	if err != nil {
		return 0, err
	}
	if n, _ := res.RowsAffected(); n != 1 {
		return 0, ErrInvalid
	}
	return id, nil
}
