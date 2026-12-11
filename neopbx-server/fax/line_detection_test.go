package fax

import (
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store/storetest"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
)

// TestLineDetectionReachesTheEngine (#1308): a line's detection, stored and
// reloaded, gives the engine's trunk its fax destination; in multi-company
// mode only while the box is of a department the line is assigned to.
func TestLineDetectionReachesTheEngine(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		f := newFixture(t, db)
		b := f.box(Box{DepartmentID: f.sales, Name: "Sales fax", Kind: KindDepartment})
		var trunk calling.Trunk
		f.tx(func(tx *store.Tx) error {
			id, err := f.calls.CreateTrunk(f.ctx, tx, calling.Trunk{Name: "Carrier", TemplateID: calling.GenericTemplate, Transport: "udp", Enabled: true, Inbound: true,
				Settings: calling.GenericSettings{Mode: "address", Host: "198.51.100.7"}}, "")
			if err != nil {
				return err
			}
			if trunk, err = calling.GetTrunk(f.ctx, tx, id); err != nil {
				return err
			}
			return SetLineDetection(f.ctx, tx, trunk, b, f.now)
		})
		if err := f.s.Reload(f.ctx); err != nil {
			t.Fatal(err)
		}
		tid := idText(trunk.ID)
		inner := &engine.Routing{Trunks: map[string]engine.Trunk{
			tid: {ID: tid, Departments: map[string]int{idText(f.sales): 0}}, "99": {ID: "99"},
		}}
		route := func() *engine.Routing {
			t.Helper()
			r, err := f.s.Routing(engine.StaticRouting{R: inner}).Routing(f.ctx)
			if err != nil {
				t.Fatal(err)
			}
			return r
		}
		want := engine.Ref{Kind: engine.DestinationFax, ID: idText(b.ID)}
		r := route()
		if r.Trunks[tid].FaxDetect != want || r.Trunks[tid].FaxDetectSeconds != 5 || !r.Trunks["99"].FaxDetect.IsZero() {
			t.Fatalf("trunks %+v", r.Trunks)
		}
		if !inner.Trunks[tid].FaxDetect.IsZero() {
			t.Fatal("the inner routing data was changed")
		}

		// Several companies: Sales leaves the line, its box no longer
		// takes the line's calls.
		inner = &engine.Routing{MultiCompany: true, Trunks: map[string]engine.Trunk{
			tid: {ID: tid, Departments: map[string]int{idText(f.main): 0}},
		}}
		if got := route().Trunks[tid].FaxDetect; !got.IsZero() {
			t.Fatalf("a box of a department off the line listens: %+v", got)
		}
		inner = &engine.Routing{MultiCompany: true, Trunks: map[string]engine.Trunk{
			tid: {ID: tid, Departments: map[string]int{idText(f.sales): 0}},
		}}
		if got := route().Trunks[tid].FaxDetect; got != want {
			t.Fatalf("the line's own department's box: %+v", got)
		}

		f.tx(func(tx *store.Tx) error {
			removed, err := DeleteLineDetection(f.ctx, tx, trunk.ID)
			if err != nil || !removed {
				t.Fatalf("removed %v %v", removed, err)
			}
			return nil
		})
		if err := f.s.Reload(f.ctx); err != nil {
			t.Fatal(err)
		}
		if got := route().Trunks[tid].FaxDetect; !got.IsZero() {
			t.Fatalf("after removing: %+v", got)
		}
	})
}
