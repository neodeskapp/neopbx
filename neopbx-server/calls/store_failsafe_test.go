//go:build calls

package calls_test

import (
	"context"
	"strconv"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/astconf"
	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/calls"
	"github.com/neodeskapp/neopbx/neopbx-server/carriersim"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store/storetest"
	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
)

// storeFailsafe is a store filled like the seed: two departments, an
// extension with a device in each, and, once the simulator runs, its two
// trunks. Sales has its own emergency trunk; the server has none at first.
type storeFailsafe struct {
	t                 *testing.T
	ctx               context.Context
	db                *store.DB
	s                 *calling.Store
	main, sales       int64
	mainDev, salesDev string
	addr, reg         int64
	base              astconf.Config
}

const (
	storeServerCallerID = "+493023125000"
	storeSalesCallerID  = "+493023125300"
)

func newStoreFailsafe(t *testing.T) (*storeFailsafe, []calls.Extension) {
	t.Helper()
	f := &storeFailsafe{t: t, ctx: context.Background(), db: storetest.SQLite(t)}
	if _, err := f.db.Migrate(f.ctx); err != nil {
		t.Fatal(err)
	}
	var err error
	if f.s, err = calling.New(f.db, "test-only-server-secret-of-some-length"); err != nil {
		t.Fatal(err)
	}
	if f.main, err = access.DefaultDepartment(f.ctx, f.db); err != nil {
		t.Fatal(err)
	}
	var exts []calls.Extension
	f.tx(func(tx *store.Tx) error {
		if f.sales, err = access.CreateDepartment(f.ctx, tx, access.Department{Name: "Sales", NumberRangeStart: "300", NumberRangeEnd: "399"}); err != nil {
			return err
		}
		for _, x := range []struct {
			number, name string
			dept         int64
			dev          *string
		}{{"201", "Anna Main", f.main, &f.mainDev}, {"301", "Ben Sales", f.sales, &f.salesDev}} {
			ext, err := f.s.CreateExtension(f.ctx, tx, calling.Extension{Number: x.number, DepartmentID: x.dept, Name: x.name, Enabled: true})
			if err != nil {
				return err
			}
			dev, password, err := f.s.CreateDevice(f.ctx, tx, calling.Device{ExtensionID: ext, Name: "Desk", Kind: calling.DeviceDeskPhone, Enabled: true})
			if err != nil {
				return err
			}
			*x.dev = strconv.FormatInt(dev, 10)
			exts = append(exts, calls.Extension{ID: strconv.FormatInt(ext, 10), Number: x.number, Name: x.name,
				Devices: []calls.Device{{ID: *x.dev, Password: password}}})
		}
		return nil
	})
	return f, exts
}

func (f *storeFailsafe) tx(fn func(tx *store.Tx) error) {
	f.t.Helper()
	if err := f.db.InTx(f.ctx, fn); err != nil {
		f.t.Fatal(err)
	}
}

// configure adds the simulator's trunks to the store and replaces the
// harness's devices, trunks and emergency routes with what calling.Part
// makes from the store.
func (f *storeFailsafe) configure(p *calls.PBX, cfg *astconf.Config) error {
	f.tx(func(tx *store.Tx) error {
		var err error
		host := p.Carrier.IP()
		if f.addr, err = f.s.CreateTrunk(f.ctx, tx, calling.Trunk{Name: "Simulator address", TemplateID: calling.GenericTemplate,
			Transport: "udp", Enabled: true, Inbound: true, Outbound: true, MainNumber: carriersim.AddressDID(1),
			Settings: calling.GenericSettings{Mode: "address", Host: host, Port: 5060, CallerIDMode: "pai", NumberFormat: "e164"}}, ""); err != nil {
			return err
		}
		if f.reg, err = f.s.CreateTrunk(f.ctx, tx, calling.Trunk{Name: "Simulator registration", TemplateID: calling.GenericTemplate,
			Transport: "udp", Enabled: true, Inbound: true, Outbound: true, MainNumber: carriersim.RegistrationDID(1),
			Settings: calling.GenericSettings{Mode: "register", Host: host, Port: 5060, Username: carriersim.RegistrationUser,
				FromUser: carriersim.RegistrationUser, CallerIDMode: "pai", NumberFormat: "e164"}}, p.Carrier.RegistrationPassword()); err != nil {
			return err
		}
		if err := f.s.SetServerEmergency(f.ctx, tx, "DE", "30", "", storeServerCallerID); err != nil {
			return err
		}
		return f.s.SetDepartmentEmergency(f.ctx, tx, calling.DepartmentEmergency{DepartmentID: f.sales,
			TrunkID: strconv.FormatInt(f.reg, 10), CallerID: storeSalesCallerID})
	})
	f.base = *cfg
	next, err := f.model()
	if err != nil {
		return err
	}
	*cfg = next
	return nil
}

// model is the harness's system settings with core calling's part of the
// store's current state.
func (f *storeFailsafe) model() (astconf.Config, error) {
	m := pbx.Model{Asterisk: f.base}
	m.Asterisk.Devices, m.Asterisk.Trunks, m.Asterisk.Hints = nil, nil, nil
	m.Asterisk.Emergency, m.Asterisk.InboundFallback = astconf.Emergency{}, astconf.InboundFallback{}
	if err := f.s.Part().Fill(f.ctx, &m); err != nil {
		return astconf.Config{}, err
	}
	return m.Asterisk, nil
}

// emergencyCall dials an emergency number from a device with the engine
// stopped and waits for the sink to answer.
func emergencyCall(t *testing.T, pbx *calls.PBX, device, dialled string) {
	t.Helper()
	ctx := pbx.Context()
	out, err := pbx.Phone(device).Dial(ctx, dialled)
	must(t, err)
	must(t, out.WaitAnswered(ctx))
	must(t, out.HearsOnly(ctx, carriersim.EmergencyTone))
	must(t, out.Hangup(ctx))
}

// The failsafe that calling.Part writes from the store places emergency
// calls with the engine stopped: through a department's own trunk on a
// server without an emergency trunk, through the server's trunk once it
// has one, and on to the next trunk when one refuses (#210, #238).
func TestFailsafeFromTheStorePlacesEmergencyCalls(t *testing.T) {
	t.Parallel()
	f, exts := newStoreFailsafe(t)
	pbx := calls.Start(t, calls.Setup{
		Extensions: exts,
		// The address-based trunk refuses every emergency call with 503.
		Carrier:   &carriersim.Options{RefuseEmergency: carriersim.Address, RefuseEmergencyCode: 503},
		NoEngine:  true,
		Configure: f.configure,
	})
	ctx := pbx.Context()
	must(t, pbx.Carrier.WaitRegistered(ctx, carriersim.RegistrationUser))
	records := func() []carriersim.Record {
		t.Helper()
		var out []carriersim.Record
		recs, err := pbx.Carrier.Records(ctx)
		must(t, err)
		for _, r := range recs {
			if r.Emergency() {
				out = append(out, r)
			}
		}
		return out
	}
	ended := func(n int) []carriersim.Record {
		t.Helper()
		_, err := pbx.Carrier.WaitRecord(ctx, func(carriersim.Record) bool {
			done := 0
			for _, r := range records() {
				if r.Ended() {
					done++
				}
			}
			return done >= n
		})
		must(t, err)
		return records()
	}

	// Sales: its own trunk (registration) first, with its caller ID, in
	// the 0112 form an outside-line habit gives.
	emergencyCall(t, pbx, f.salesDev, "0112")
	recs := ended(1)
	if len(recs) != 1 || recs[0].Trunk != carriersim.Registration || recs[0].Number != "112" ||
		recs[0].CallerNumber != storeSalesCallerID || !recs[0].Answered() {
		t.Fatalf("sales' emergency call: %+v", recs)
	}

	// Main: no server trunk, so every trunk in id order. The address-based
	// trunk refuses with 503, and the failsafe goes on to the next.
	emergencyCall(t, pbx, f.mainDev, "110")
	recs = ended(3)
	if len(recs) != 3 {
		t.Fatalf("records %+v", recs)
	}
	refused, answered := recs[1], recs[2]
	if refused.Trunk != carriersim.Address || refused.Answered() || refused.Number != "110" {
		t.Errorf("the first try of main's call: %+v", refused)
	}
	if answered.Trunk != carriersim.Registration || !answered.Answered() || answered.CallerNumber != storeServerCallerID {
		t.Errorf("the second try of main's call: %+v", answered)
	}

	// With the registration trunk as the server's emergency trunk, main's
	// call takes it first and the refusing trunk is never tried.
	f.tx(func(tx *store.Tx) error {
		return f.s.SetServerEmergency(f.ctx, tx, "DE", "30", strconv.FormatInt(f.reg, 10), storeServerCallerID)
	})
	f.s.Changed()
	next, err := f.model()
	must(t, err)
	if _, err := pbx.Reconfigure(ctx, func(c *astconf.Config) { *c = next }); err != nil {
		t.Fatal(err)
	}
	emergencyCall(t, pbx, f.mainDev, "112")
	recs = ended(4)
	if len(recs) != 4 || recs[3].Trunk != carriersim.Registration || !recs[3].Answered() || recs[3].Number != "112" {
		t.Fatalf("main's call through the server's trunk: %+v", recs)
	}
	pbx.AssertIdle(ctx)
}
