package calling

import (
	"context"
	"errors"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store/storetest"
)

// Web devices get credentials that expire, are handed out again while
// they have more than half their time left, and stop working once they
// ran out (#214).
func TestWebCredentialsExpireAndAreRenewed(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		f := newFixture(t, db)
		now := time.Date(2026, 12, 5, 9, 0, 0, 0, time.UTC)
		f.s.now = func() time.Time { return now }
		applies := 0
		f.s.SetApply(func(context.Context) error { applies++; return nil })
		ben := f.account("ben", f.main)
		nobody := f.account("nobody", f.main)
		issue := func(account int64) (WebCredential, int, error) {
			audits := 0
			c, err := f.s.IssueWebCredential(f.ctx, account, func(tx *store.Tx, c WebCredential) error {
				audits++
				return nil
			})
			return c, audits, err
		}
		if _, _, err := issue(nobody); !errors.Is(err, ErrNoExtension) {
			t.Fatalf("an account without an extension: %v", err)
		}
		x := Extension{Number: "201", DepartmentID: f.main, AccountID: &ben, Name: "Ben", Enabled: true}
		var ext int64
		f.tx(func(tx *store.Tx) error { var err error; ext, err = f.s.CreateExtension(f.ctx, tx, x); return err })
		desk := f.extension("202", f.main)
		var deskDev int64
		f.tx(func(tx *store.Tx) error {
			var err error
			deskDev, _, err = f.s.CreateDevice(f.ctx, tx, Device{ExtensionID: desk, Name: "Desk", Kind: DeviceDeskPhone, Enabled: true})
			return err
		})

		// The first issue makes the web device.
		c1, audits, err := issue(ben)
		if err != nil || !c1.Issued || audits != 1 || applies != 1 || len(c1.Password) != 40 || c1.Extension != "201" ||
			!c1.ExpiresAt.Equal(now.Add(CredentialTTL)) {
			t.Fatalf("first issue %+v audits %d applies %d %v", c1, audits, applies, err)
		}
		id, _ := parseID(c1.DeviceID)
		d, err := GetDevice(f.ctx, db, id)
		if err != nil || d.Kind != DeviceWeb || d.Transport != "ws" || d.Name != WebCallerName || d.ExtensionID != ext {
			t.Fatalf("web device %+v %v", d, err)
		}
		if got, _ := f.s.RevealPassword(d); got != c1.Password {
			t.Fatal("the stored password is not the issued one")
		}
		// An hour later the same credentials, nothing applied.
		now = now.Add(time.Hour)
		c2, audits, err := issue(ben)
		if err != nil || c2.Issued || c2.Password != c1.Password || audits != 0 || applies != 1 || c2.DeviceID != c1.DeviceID {
			t.Fatalf("reuse %+v audits %d applies %d %v", c2, audits, applies, err)
		}
		// With less than half the time left, new ones.
		now = now.Add(6 * time.Hour)
		c3, audits, err := issue(ben)
		if err != nil || !c3.Issued || c3.Password == c1.Password || audits != 1 || applies != 2 || !c3.ExpiresAt.Equal(now.Add(CredentialTTL)) {
			t.Fatalf("renewal %+v audits %d applies %d %v", c3, audits, applies, err)
		}

		// The socket's check.
		if dev, err := f.s.WebDevice(f.ctx, ben, c3.DeviceID); err != nil || dev.Username != "dev-"+c3.DeviceID || !dev.ExpiresAt.Equal(c3.ExpiresAt) {
			t.Fatalf("web device %+v %v", dev, err)
		}
		for _, c := range []struct {
			account int64
			device  string
		}{{nobody, c3.DeviceID}, {ben, idText(deskDev)}, {ben, "999"}, {ben, "x"}} {
			if _, err := f.s.WebDevice(f.ctx, c.account, c.device); !errors.Is(err, ErrNotYourWebDevice) {
				t.Errorf("account %d, device %s: %v", c.account, c.device, err)
			}
		}
		f.tx(func(tx *store.Tx) error {
			d, _ := GetDevice(f.ctx, tx, id)
			d.Enabled = false
			return f.s.UpdateDevice(f.ctx, tx, d)
		})
		if _, err := f.s.WebDevice(f.ctx, ben, c3.DeviceID); !errors.Is(err, ErrWebDeviceDisabled) {
			t.Fatalf("disabled device: %v", err)
		}
		if _, _, err := issue(ben); !errors.Is(err, ErrWebDeviceDisabled) {
			t.Fatalf("issue for a disabled device: %v", err)
		}
		f.tx(func(tx *store.Tx) error {
			d, _ := GetDevice(f.ctx, tx, id)
			d.Enabled = true
			return f.s.UpdateDevice(f.ctx, tx, d)
		})

		// Once they ran out the socket refuses them, and the job replaces
		// the password with one nobody has.
		now = c3.ExpiresAt
		if _, err := f.s.WebDevice(f.ctx, ben, c3.DeviceID); !errors.Is(err, ErrCredentialExpired) {
			t.Fatalf("expired credentials: %v", err)
		}
		n, err := f.s.ExpireCredentials(f.ctx)
		if err != nil || n != 1 {
			t.Fatalf("expired %d %v", n, err)
		}
		d, _ = GetDevice(f.ctx, db, id)
		if got, _ := f.s.RevealPassword(d); got == c3.Password || d.CredentialExpiresAt != nil {
			t.Fatalf("after the job: expires %v, password kept %v", d.CredentialExpiresAt, got == c3.Password)
		}
		if n, _ := count(f.ctx, db, `SELECT COUNT(*) FROM audit_log WHERE action = 'device.credentials_expired' AND target_id = ?`, c3.DeviceID); n != 1 {
			t.Fatalf("%d audit entries for the expiry", n)
		}
		if n, err := f.s.ExpireCredentials(f.ctx); err != nil || n != 0 {
			t.Fatalf("a second run changed %d devices: %v", n, err)
		}
		// The desk phone keeps its password and has no expiry.
		desk1, _ := GetDevice(f.ctx, db, deskDev)
		if desk1.CredentialExpiresAt != nil {
			t.Fatalf("a desk phone got an expiry: %v", desk1.CredentialExpiresAt)
		}
		// The next issue starts again.
		if c, _, err := issue(ben); err != nil || !c.Issued || c.DeviceID != c3.DeviceID {
			t.Fatalf("issue after the expiry %+v %v", c, err)
		}
	})
}

// A web or app device an admin makes gets an expiring password too.
func TestAppDevicesGetShortLivedPasswords(t *testing.T) {
	f := newFixture(t, storetest.SQLite(t))
	now := time.Date(2026, 12, 5, 9, 0, 0, 0, time.UTC)
	f.s.now = func() time.Time { return now }
	x := f.extension("201", f.main)
	var app int64
	f.tx(func(tx *store.Tx) error {
		var err error
		app, _, err = f.s.CreateDevice(f.ctx, tx, Device{ExtensionID: x, Name: "Phone app", Kind: DeviceApp, Enabled: true})
		return err
	})
	d, _ := GetDevice(f.ctx, f.db, app)
	if d.CredentialExpiresAt == nil || !d.CredentialExpiresAt.Equal(now.Add(CredentialTTL)) {
		t.Fatalf("app device expires %v", d.CredentialExpiresAt)
	}
	now = now.Add(time.Hour)
	f.tx(func(tx *store.Tx) error { _, err := f.s.RegeneratePassword(f.ctx, tx, app); return err })
	d, _ = GetDevice(f.ctx, f.db, app)
	if !d.CredentialExpiresAt.Equal(now.Add(CredentialTTL)) {
		t.Fatalf("after a new password the app device expires %v", d.CredentialExpiresAt)
	}
}
