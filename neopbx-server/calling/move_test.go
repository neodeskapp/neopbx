package calling

import (
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store/storetest"
)

// An extension that a DID of its company sends calls to does not move to
// another company in multi-company mode; once nothing of the old company
// points at it, it may (#384).
func TestARecordInUseDoesNotMoveToAnotherCompany(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		f := newFixture(t, db)
		f.tx(func(tx *store.Tx) error {
			d, _, _ := access.GetDepartment(f.ctx, tx, f.main)
			d.NumberRangeStart, d.NumberRangeEnd = "200", "299"
			return access.UpdateDepartment(f.ctx, tx, d)
		})
		x := f.extension("201", f.main)
		_, did, _ := f.pointAtExtension(x)
		move := func() error {
			return f.try(func(tx *store.Tx) error {
				e, err := GetExtension(f.ctx, tx, x)
				if err != nil {
					return err
				}
				e.Number, e.DepartmentID = "301", f.sales
				return f.s.UpdateExtension(f.ctx, tx, e)
			})
		}
		// Single-company mode: departments are no companies.
		f.tx(func(tx *store.Tx) error { return access.SetMultiCompany(f.ctx, tx, false) })
		if err := move(); err != nil {
			t.Fatalf("single-company move: %v", err)
		}
		f.tx(func(tx *store.Tx) error {
			e, _ := GetExtension(f.ctx, tx, x)
			e.Number, e.DepartmentID = "201", f.main
			return f.s.UpdateExtension(f.ctx, tx, e)
		})
		f.tx(func(tx *store.Tx) error { return access.SetMultiCompany(f.ctx, tx, true) })
		wantProblem(t, move(), ErrUsedByAnotherCompany)
		// A number change inside the company is no move.
		f.tx(func(tx *store.Tx) error {
			e, _ := GetExtension(f.ctx, tx, x)
			e.Number = "202"
			return f.s.UpdateExtension(f.ctx, tx, e)
		})
		// The DID and its rule let go of the extension: the move goes through.
		f.tx(func(tx *store.Tx) error {
			if _, err := tx.Exec(f.ctx, `DELETE FROM inbound_rules WHERE did_id = ?`, did); err != nil {
				return err
			}
			d, err := GetDID(f.ctx, tx, did)
			if err != nil {
				return err
			}
			d.Destination = nil
			return f.s.UpdateDID(f.ctx, tx, d)
		})
		if err := move(); err != nil {
			t.Fatalf("move without uses: %v", err)
		}
	})
}
