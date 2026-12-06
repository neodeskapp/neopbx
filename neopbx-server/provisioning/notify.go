package provisioning

import (
	"context"
	"errors"
	"fmt"
)

// Notifier sends a SIP NOTIFY to a device's endpoint through Asterisk.
// notifyType is a section of Asterisk's pjsip_notify.conf, which NeoPBX
// writes (asterisk/astconf): NotifyCheckSync or NotifyReboot.
type Notifier interface {
	Notify(ctx context.Context, notifyType, endpoint string) error
}

// The NOTIFY types in pjsip_notify.conf. Their Event headers are the
// vendors' check-sync events: "check-sync;reboot=false" makes Yealink and
// Snom phones fetch their files (Yealink with sip.notify_reboot_enable = 0,
// which NeoPBX sets), "check-sync;reboot=true" reboots them.
const (
	NotifyCheckSync = "neopbx-check-sync"
	NotifyReboot    = "neopbx-reboot"
)

// notifyTypes maps a vendor's event (vendor.json, check_sync) to the type
// that sends it. A vendor with another event needs a section of its own in
// astconf's pjsip_notify.conf and a line here.
var notifyTypes = map[string]string{
	"check-sync;reboot=false": NotifyCheckSync,
	"check-sync;reboot=true":  NotifyReboot,
}

// ErrNoNotifier is the error of a resync or reboot while the server runs
// without Asterisk.
var ErrNoNotifier = errors.New("provisioning: the server runs without Asterisk")

// Resync makes a phone fetch its files again, or reboot when reboot is
// set. The route opens the phone's window first, so a phone that moved to
// another address gets its files.
func (s *Service) Resync(ctx context.Context, ph Phone, reboot bool) error {
	if s.Notifier == nil {
		return ErrNoNotifier
	}
	m := s.Catalog.Model(ph.Model)
	if m == nil {
		return ErrUnknownModel
	}
	if ph.DeviceID == "" {
		return ErrNoDevice
	}
	dev, err := s.Store.Device(ctx, ph.DeviceID)
	if err != nil {
		if errors.Is(err, ErrNotFound) {
			return ErrNoDevice
		}
		return err
	}
	v := s.Catalog.Vendor(m.VendorID)
	event := v.CheckSync.Resync
	if reboot {
		event = v.CheckSync.Reboot
	}
	if event == "" {
		return fmt.Errorf("provisioning: %s has no documented resync or reboot event", v.Name)
	}
	typ, ok := notifyTypes[event]
	if !ok {
		return fmt.Errorf("provisioning: no NOTIFY type sends %q", event)
	}
	return s.Notifier.Notify(ctx, typ, dev.Username)
}
