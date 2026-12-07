package calling

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/astconf"
	"github.com/neodeskapp/neopbx/neopbx-server/console/appsession"
	"github.com/neodeskapp/neopbx/neopbx-server/console/auditlog"
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/logging"
)

// The web caller works with short-lived SIP credentials: a password that
// stops working at credential_expires_at. It asks for new ones before
// they run out (IssueWebCredential); a device whose credentials ran out
// gets a random password nobody receives (ExpireCredentials). A password
// an admin made (CreateDevice, RegeneratePassword) has no end, also on a
// web or app device, until the apps can renew theirs (decision P42).
// This is the store's side of the web caller's sipws.Devices
// (docs/web-caller.md).

// CredentialTTL is how long the credentials the web caller issues work.
const CredentialTTL = 12 * time.Hour

// ReuseAbove is how much time a credential must have left to be handed out
// again instead of a new one. A new password means an apply of Asterisk's
// configuration, so a page that loads often does not cause one each time.
const ReuseAbove = CredentialTTL / 2

// WebCallerName is the name of the web device IssueWebCredential makes for
// an extension that has none.
const WebCallerName = "Web caller"

// The errors of the web credentials. They are not Problems: the web
// caller's routes answer each with their own code.
var (
	// ErrNoExtension: the account has no extension.
	ErrNoExtension = errors.New("calling: the account has no extension")
	// ErrNotYourWebDevice: no web device of the account's own extension
	// has this id. One error for all cases, so ids cannot be probed.
	ErrNotYourWebDevice = errors.New("calling: no such web device for this account")
	// ErrWebDeviceDisabled: the device or its extension is switched off.
	ErrWebDeviceDisabled = errors.New("calling: the web device is disabled")
	// ErrCredentialExpired: the device's credentials ran out.
	ErrCredentialExpired = errors.New("calling: the web device's credentials have expired")
)

// WebCredential is what the web caller registers with.
type WebCredential struct {
	DeviceID    string
	Username    string
	Password    string
	Extension   string
	DisplayName string
	ExpiresAt   time.Time
	// Issued is true when this call made a new password, false when it
	// handed out the current one again.
	Issued bool
}

// WebDevice is an account's web device as the web caller's socket checks
// it.
type WebDevice struct {
	ID        string
	AccountID int64
	// Username is the device's SIP user, "dev-<ID>".
	Username  string
	ExpiresAt time.Time
}

// SetApply gives the store the function that brings a change into
// Asterisk and waits for it (pbx.Service.Apply). IssueWebCredential
// returns only after it, so the browser's REGISTER right after the answer
// works. Without it (no Asterisk) Issue does not wait.
func (s *Store) SetApply(apply func(ctx context.Context) error) { s.apply = apply }

// IssueWebCredential gives the account's web device credentials. It
// finds the account's extension and its first web device, and makes one
// named WebCallerName when there is none. With more than ReuseAbove left
// on the current password it returns that one with Issued false;
// otherwise it stores a new random password (sealed) that expires after
// CredentialTTL. audit, when not nil, runs in the same transaction when a
// new password was made, for the caller's audit entry. A new password is
// applied to Asterisk before the call returns.
func (s *Store) IssueWebCredential(ctx context.Context, accountID int64, audit func(tx *store.Tx, c WebCredential) error) (WebCredential, error) {
	var c WebCredential
	err := s.db.InTx(ctx, func(tx *store.Tx) error {
		x, found, err := ExtensionOfAccount(ctx, tx, accountID)
		if err != nil {
			return err
		}
		if !found {
			return ErrNoExtension
		}
		if !x.Enabled {
			return ErrWebDeviceDisabled
		}
		var devID int64
		err = tx.QueryRow(ctx, `SELECT id FROM devices WHERE extension_id = ? AND kind = ? ORDER BY id LIMIT 1`, x.ID, DeviceWeb).Scan(&devID)
		created := false
		if isNoRows(err) {
			if devID, _, err = s.CreateDevice(ctx, tx, Device{ExtensionID: x.ID, Name: WebCallerName, Kind: DeviceWeb,
				Transport: string(astconf.TransportWS), Enabled: true}); err != nil {
				return err
			}
			created = true
		} else if err != nil {
			return err
		}
		d, err := GetDevice(ctx, tx, devID)
		if err != nil {
			return err
		}
		if !d.Enabled {
			return ErrWebDeviceDisabled
		}
		c, err = s.issueCredential(ctx, tx, x, d, created, audit)
		return err
	})
	return s.applyCredential(ctx, c, err)
}

func (s *Store) issueCredential(ctx context.Context, tx *store.Tx, x Extension, d Device, created bool,
	audit func(*store.Tx, WebCredential) error) (WebCredential, error) {
	c := WebCredential{DeviceID: idText(d.ID), Username: d.Username, Extension: x.Number, DisplayName: x.Name}
	now := s.now()
	if !created && d.CredentialExpiresAt != nil && d.CredentialExpiresAt.Sub(now) > ReuseAbove {
		password, err := s.RevealPassword(d)
		c.Password, c.ExpiresAt = password, d.CredentialExpiresAt.Time
		return c, err
	}
	password := newPassword()
	sealed, err := s.sealer.Seal(password)
	if err != nil {
		return WebCredential{}, err
	}
	c.Password, c.ExpiresAt, c.Issued = password, now.Add(CredentialTTL).UTC(), true
	if _, err := tx.Exec(ctx, `UPDATE devices SET sip_password = ?, credential_expires_at = ?, updated_at = ? WHERE id = ?`,
		sealed, store.TimeValue(c.ExpiresAt), store.TimeValue(now), d.ID); err != nil {
		return WebCredential{}, err
	}
	if audit != nil {
		err = audit(tx, c)
	}
	return c, err
}

func (s *Store) applyCredential(ctx context.Context, c WebCredential, err error) (WebCredential, error) {
	if err != nil {
		return WebCredential{}, err
	}
	if c.Issued {
		s.Changed()
		if s.apply != nil {
			if err := s.apply(ctx); err != nil {
				return WebCredential{}, fmt.Errorf("apply the new credentials: %w", err)
			}
		}
	}
	return c, nil
}

// IssueAppCredential uses a calling device linked to the app install.
// It creates the device on the first request from an account that has an extension.
func (s *Store) IssueAppCredential(ctx context.Context, sess appsession.Session, audit func(*store.Tx, WebCredential) error) (WebCredential, error) {
	var c WebCredential
	err := s.db.InTx(ctx, func(tx *store.Tx) error {
		var name string
		err := tx.QueryRow(ctx, `SELECT name FROM app_sessions WHERE id = ? AND account_id = ? AND created_at = ? AND expires_at > ?`+
			tx.Pick("", " FOR UPDATE"), sess.ID, sess.AccountID, store.TimeValue(sess.CreatedAt.Time), store.TimeValue(s.now())).Scan(&name)
		if errors.Is(err, sql.ErrNoRows) {
			return ErrNotYourWebDevice
		}
		if err != nil {
			return err
		}
		x, found, err := ExtensionOfAccount(ctx, tx, sess.AccountID)
		if err != nil {
			return err
		}
		if !found {
			return ErrNoExtension
		}
		if !x.Enabled {
			return ErrWebDeviceDisabled
		}
		var id, extensionID int64
		err = tx.QueryRow(ctx, `SELECT id, extension_id FROM devices WHERE app_session_id = ?`, sess.ID).Scan(&id, &extensionID)
		created := errors.Is(err, sql.ErrNoRows)
		if created {
			id, _, err = s.CreateDevice(ctx, tx, Device{ExtensionID: x.ID, Name: name, Kind: DeviceApp,
				Transport: string(astconf.TransportWS), Enabled: true})
			if err != nil {
				return err
			}
			if _, err := tx.Exec(ctx, `UPDATE devices SET app_session_id = ? WHERE id = ?`, sess.ID, id); err != nil {
				return err
			}
		} else if err != nil {
			return err
		} else if extensionID != x.ID {
			return ErrNotYourWebDevice
		}
		d, err := GetDevice(ctx, tx, id)
		if err != nil {
			return err
		}
		if !d.Enabled || d.Kind != DeviceApp {
			return ErrWebDeviceDisabled
		}
		c, err = s.issueCredential(ctx, tx, x, d, created, audit)
		return err
	})
	return s.applyCredential(ctx, c, err)
}

// AppDevice checks that this device belongs to the install that opens SIP.
func (s *Store) AppDevice(ctx context.Context, sess appsession.Session, deviceID string) (WebDevice, error) {
	id, ok := parseID(deviceID)
	if !ok {
		return WebDevice{}, ErrNotYourWebDevice
	}
	var d WebDevice
	var deviceEnabled, extensionEnabled int
	var expires httpx.Time
	err := s.db.QueryRow(ctx, `SELECT d.enabled, e.enabled, d.credential_expires_at FROM devices d
		JOIN extensions e ON e.id = d.extension_id JOIN app_sessions s ON s.id = d.app_session_id
		WHERE d.id = ? AND s.id = ? AND e.account_id = ? AND s.account_id = ? AND d.kind = ?`,
		id, sess.ID, sess.AccountID, sess.AccountID, DeviceApp).Scan(&deviceEnabled, &extensionEnabled, &expires)
	if errors.Is(err, sql.ErrNoRows) {
		return d, ErrNotYourWebDevice
	}
	if err != nil {
		return d, err
	}
	if deviceEnabled == 0 || extensionEnabled == 0 {
		return d, ErrWebDeviceDisabled
	}
	if !s.now().Before(expires.Time) {
		return d, ErrCredentialExpired
	}
	return WebDevice{ID: deviceID, AccountID: sess.AccountID, Username: "dev-" + deviceID, ExpiresAt: expires.Time}, nil
}

// WebDevice checks a web device for the web caller's socket: it must be a
// web device of the account's own extension (ErrNotYourWebDevice), on
// with its extension (ErrWebDeviceDisabled), with credentials that have
// not run out (ErrCredentialExpired).
func (s *Store) WebDevice(ctx context.Context, accountID int64, deviceID string) (WebDevice, error) {
	id, ok := parseID(deviceID)
	if !ok {
		return WebDevice{}, ErrNotYourWebDevice
	}
	d, err := GetDevice(ctx, s.db, id)
	if errors.Is(err, ErrDeviceNotFound) || err == nil && d.Kind != DeviceWeb {
		return WebDevice{}, ErrNotYourWebDevice
	}
	if err != nil {
		return WebDevice{}, err
	}
	x, err := GetExtension(ctx, s.db, d.ExtensionID)
	if err != nil {
		return WebDevice{}, err
	}
	if x.AccountID == nil || *x.AccountID != accountID {
		return WebDevice{}, ErrNotYourWebDevice
	}
	if !d.Enabled || !x.Enabled {
		return WebDevice{}, ErrWebDeviceDisabled
	}
	if d.CredentialExpiresAt == nil || !s.now().Before(d.CredentialExpiresAt.Time) {
		return WebDevice{}, ErrCredentialExpired
	}
	return WebDevice{ID: idText(d.ID), AccountID: accountID, Username: d.Username, ExpiresAt: d.CredentialExpiresAt.Time}, nil
}

// ExpireCredentials gives every web and app device whose credentials ran
// out a new random password that nobody receives, so the old one stops
// working in Asterisk at the next apply, and marks it as having no
// credentials (credential_expires_at empty). Each device gets the audit
// entry device.credentials_expired. It returns how many devices it
// changed; the caller applies the change (Changed).
func (s *Store) ExpireCredentials(ctx context.Context) (int, error) {
	now := s.now()
	n := 0
	err := s.db.InTx(ctx, func(tx *store.Tx) error {
		rows, err := tx.Query(ctx, `SELECT d.id, e.department_id FROM devices d JOIN extensions e ON e.id = d.extension_id
			WHERE d.kind IN (?, ?) AND d.credential_expires_at IS NOT NULL AND d.credential_expires_at <= ?`,
			DeviceWeb, DeviceApp, store.TimeValue(now))
		if err != nil {
			return err
		}
		type expired struct{ id, dept int64 }
		var list []expired
		for rows.Next() {
			var e expired
			if err := rows.Scan(&e.id, &e.dept); err != nil {
				rows.Close()
				return err
			}
			list = append(list, e)
		}
		rows.Close()
		if err := rows.Err(); err != nil {
			return err
		}
		for _, e := range list {
			sealed, err := s.sealer.Seal(newPassword())
			if err != nil {
				return err
			}
			if _, err := tx.Exec(ctx, `UPDATE devices SET sip_password = ?, credential_expires_at = NULL, updated_at = ? WHERE id = ?`,
				sealed, store.TimeValue(now), e.id); err != nil {
				return err
			}
			if err := auditlog.Write(ctx, tx, auditlog.Actor{Via: auditlog.ViaSystem}, auditlog.Entry{Action: "device.credentials_expired",
				TargetType: "device", TargetID: idText(e.id), DepartmentID: e.dept}); err != nil {
				return err
			}
		}
		n = len(list)
		return nil
	})
	return n, err
}

// RunCredentialExpiry runs ExpireCredentials every minute until ctx ends
// and applies what it changed. The server runs it as a job.
func (s *Store) RunCredentialExpiry(ctx context.Context) {
	tick := time.NewTicker(time.Minute)
	defer tick.Stop()
	for {
		n, err := s.ExpireCredentials(ctx)
		if err != nil && ctx.Err() == nil {
			logging.Logf("calling", "WARN: expired device credentials not replaced yet: %v", err)
		}
		if n > 0 {
			s.Changed()
		}
		select {
		case <-ctx.Done():
			return
		case <-tick.C:
		}
	}
}
