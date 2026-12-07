package console

import (
	"context"
	"errors"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/appsession"
	"github.com/neodeskapp/neopbx/neopbx-server/console/sipws"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// webDevices gives the web caller the store's web devices: the
// sipws.Devices of core calling's store (docs/web-caller.md, #214).
type webDevices struct{ s *calling.Store }

var _ sipws.Devices = webDevices{}

// webDeviceErr turns the store's errors into the web caller's.
func webDeviceErr(err error) error {
	switch {
	case errors.Is(err, calling.ErrNoExtension):
		return sipws.ErrNoExtension
	case errors.Is(err, calling.ErrNotYourWebDevice):
		return sipws.ErrNotYours
	case errors.Is(err, calling.ErrWebDeviceDisabled):
		return sipws.ErrDisabled
	case errors.Is(err, calling.ErrCredentialExpired):
		return sipws.ErrExpired
	}
	return err
}

// Issue implements sipws.Devices. The credentials route writes the audit
// entry of a new password itself.
func (w webDevices) Issue(ctx context.Context, accountID int64) (sipws.Credential, error) {
	c, err := w.s.IssueWebCredential(ctx, accountID, nil)
	if err != nil {
		return sipws.Credential{}, webDeviceErr(err)
	}
	return sipCredential(c), nil
}

// Device implements sipws.Devices.
func (w webDevices) Device(ctx context.Context, accountID int64, deviceID string) (sipws.Device, error) {
	d, err := w.s.WebDevice(ctx, accountID, deviceID)
	if err != nil {
		return sipws.Device{}, webDeviceErr(err)
	}
	return sipws.Device{ID: d.ID, AccountID: d.AccountID, Username: d.Username, ExpiresAt: d.ExpiresAt}, nil
}

// IssueApp issues the SIP credential of this install's calling device.
func (w webDevices) IssueApp(ctx context.Context, sess appsession.Session, audit func(*store.Tx, sipws.Credential) error) (sipws.Credential, error) {
	c, err := w.s.IssueAppCredential(ctx, sess, func(tx *store.Tx, c calling.WebCredential) error {
		return audit(tx, sipCredential(c))
	})
	return sipCredential(c), webDeviceErr(err)
}

func sipCredential(c calling.WebCredential) sipws.Credential {
	return sipws.Credential{DeviceID: c.DeviceID, Username: c.Username, Password: c.Password, Extension: c.Extension,
		DisplayName: c.DisplayName, ExpiresAt: c.ExpiresAt, Issued: c.Issued}
}

// AppDevice checks the association of the socket and the calling device.
func (w webDevices) AppDevice(ctx context.Context, sess appsession.Session, deviceID string) (sipws.Device, error) {
	d, err := w.s.AppDevice(ctx, sess, deviceID)
	return sipws.Device{ID: d.ID, AccountID: d.AccountID, Username: d.Username, ExpiresAt: d.ExpiresAt}, webDeviceErr(err)
}
