package dbstore

import (
	"errors"
	"strconv"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store/storetest"
	prov "github.com/neodeskapp/neopbx/neopbx-server/provisioning"
)

// TestHandsetsAreStoredAndADeviceIsOnOnePhoneOrHandset: a DECT base keeps
// its handsets with their devices' names, a device on a handset cannot
// be another phone's or another handset's, a deleted device takes its
// handset with it, and the list reads the handsets too.
func TestHandsetsAreStoredAndADeviceIsOnOnePhoneOrHandset(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		f := newFixture(t, db)
		base, _ := f.device("201", f.main, "")
		h2, _ := f.device("202", f.main, "")
		h3, _ := f.device("203", f.main, "")
		now := time.Now().UTC().Truncate(time.Millisecond)
		p, err := f.s.CreatePhone(f.ctx, prov.Phone{MAC: "00005e005302", Model: "grandstream-dp752", DeviceID: base,
			Handsets:  []prov.Handset{{Slot: 3, DeviceID: h3}, {Slot: 2, DeviceID: h2}},
			CreatedAt: now, UpdatedAt: now})
		if err != nil {
			t.Fatal(err)
		}
		if len(p.Handsets) != 2 || p.Handsets[0].Slot != 2 || p.Handsets[0].DeviceID != h2 || p.Handsets[0].ExtensionNumber != "202" ||
			p.Handsets[0].DepartmentID != f.main || p.Handsets[0].DeviceName != "Desk" || p.Handsets[1].Slot != 3 {
			t.Fatalf("handsets read back: %+v", p.Handsets)
		}
		if _, err := f.s.CreatePhone(f.ctx, prov.Phone{MAC: "000413000009", Model: "snom-d385", DeviceID: h2, CreatedAt: now, UpdatedAt: now}); !errors.Is(err, prov.ErrDeviceTaken) {
			t.Errorf("a phone on a handset's device: %v", err)
		}
		other, _ := f.device("204", f.main, "")
		if _, err := f.s.CreatePhone(f.ctx, prov.Phone{MAC: "00005e005303", Model: "grandstream-dp750", DeviceID: other,
			Handsets: []prov.Handset{{Slot: 2, DeviceID: h3}}, CreatedAt: now, UpdatedAt: now}); !errors.Is(err, prov.ErrDeviceTaken) {
			t.Errorf("another base's handset on a handset's device: %v", err)
		}
		mine := p
		mine.Handsets = []prov.Handset{{Slot: 2, DeviceID: base}}
		if err := f.s.UpdatePhone(f.ctx, mine); !errors.Is(err, prov.ErrDeviceTaken) {
			t.Errorf("the base's device on its own handset: %v", err)
		}
		gone := p
		gone.Handsets = []prov.Handset{{Slot: 2, DeviceID: "999999"}}
		if err := f.s.UpdatePhone(f.ctx, gone); !errors.Is(err, prov.ErrNotFound) {
			t.Errorf("a handset on a device that does not exist: %v", err)
		}
		// A refused update changed nothing
		if got, _ := f.s.Phone(f.ctx, p.ID); len(got.Handsets) != 2 {
			t.Fatalf("a refused update changed the handsets: %+v", got.Handsets)
		}
		n, _ := strconv.ParseInt(h3, 10, 64)
		f.tx(func(tx *store.Tx) error { return f.calls.DeleteDevice(f.ctx, tx, n) })
		got, err := f.s.Phone(f.ctx, p.ID)
		if err != nil || len(got.Handsets) != 1 || got.Handsets[0].DeviceID != h2 {
			t.Fatalf("after its device was deleted: %v %+v", err, got.Handsets)
		}
		list, _, err := f.s.Phones(f.ctx, prov.PhoneFilter{AllDepartments: true}, 10, 0)
		if err != nil || len(list) != 1 || len(list[0].Handsets) != 1 {
			t.Fatalf("the list: %v %+v", err, list)
		}
		got.Handsets = nil
		if err := f.s.UpdatePhone(f.ctx, got); err != nil {
			t.Fatal(err)
		}
		if got, _ := f.s.Phone(f.ctx, p.ID); len(got.Handsets) != 0 {
			t.Fatalf("handsets after they were all removed: %+v", got.Handsets)
		}
	})
}
