package fax

import (
	"errors"
	"strings"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store/storetest"
)

// boxNames lists the names of the boxes an account reads itself, and with
// scope the ones fax.view reaches.
func (f *fixture) boxNames(account int64, scope access.Scope) string {
	f.t.Helper()
	list, _, err := ListBoxes(f.ctx, f.db, BoxFilter{Scope: scope, AccountID: account}, 100, 0)
	if err != nil {
		f.t.Fatal(err)
	}
	var out []string
	for _, b := range list {
		out = append(out, b.Name)
	}
	return strings.Join(out, ", ")
}

func (f *fixture) ensure() bool {
	f.t.Helper()
	made, err := EnsureBoxes(f.ctx, f.db, f.now)
	if err != nil {
		f.t.Fatal(err)
	}
	return made
}

func (f *fixture) count(query string, args ...any) int {
	f.t.Helper()
	var n int
	if err := f.db.QueryRow(f.ctx, query, args...).Scan(&n); err != nil {
		f.t.Fatal(err)
	}
	return n
}

// ownBox is the automatic box of an extension.
func (f *fixture) ownBox(ext int64) Box {
	f.t.Helper()
	var id int64
	if err := f.db.QueryRow(f.ctx, `SELECT id FROM fax_boxes WHERE automatic = 1 AND kind = 'user' AND extension_id = ?`, ext).Scan(&id); err != nil {
		f.t.Fatalf("the box of extension %d: %v", ext, err)
	}
	b, err := GetBox(f.ctx, f.db, id)
	if err != nil {
		f.t.Fatal(err)
	}
	return b
}

// Every person with an extension and every department has a box of their
// own without anyone making it: once, whatever else they have, with the
// name of the person or department while it has none of its own, and a
// person's box in their extension's department. Who reads the boxes does
// not widen: a person's box only the person, a department's its members.
func TestEveryPersonAndDepartmentHasABoxOfTheirOwn(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		f := newFixture(t, db)
		jana := f.account("jana", "jana@fernhill.example", f.main)
		tom := f.account("tom", "tom@fernhill.example", f.main) // no extension
		kim := f.account("kim", "kim@fernhill.example", f.sales)
		janaExt := f.extension("201", f.main, jana)
		kimExt := f.extension("301", f.sales, kim)
		lobby := f.extension("202", f.main, 0) // a phone without a person
		// Kim and Sales have boxes of their kind already.
		kimsOwn := f.box(Box{DepartmentID: f.sales, Name: "Kim's fax", Kind: KindUser, ExtensionID: &kimExt})
		f.box(Box{DepartmentID: f.sales, Name: "Sales orders", Kind: KindDepartment})

		if !f.ensure() {
			t.Fatal("nothing was made")
		}
		if f.ensure() {
			t.Error("a second run made more")
		}
		if n := f.count(`SELECT COUNT(*) FROM fax_boxes WHERE kind = 'user' AND extension_id = ?`, kimExt); n != 1 {
			t.Errorf("kim has %d boxes of her own", n)
		}
		if n := f.count(`SELECT COUNT(*) FROM fax_boxes WHERE kind = 'department' AND department_id = ?`, f.sales); n != 1 {
			t.Errorf("Sales has %d department boxes", n)
		}
		if n := f.count(`SELECT COUNT(*) FROM fax_boxes WHERE extension_id = ?`, lobby); n != 0 {
			t.Errorf("a phone without a person got %d boxes", n)
		}
		own := f.ownBox(janaExt)
		if own.Name != "jana" || own.DepartmentID != f.main || own.Number != "" || !own.MailMembers {
			t.Errorf("jana's box %+v", own)
		}
		if b, err := OwnBox(f.ctx, db, kim); err != nil || b.ID != kimsOwn.ID {
			t.Errorf("kim's own box is %+v (%v), want the one she had", b, err)
		}
		if _, err := OwnBox(f.ctx, db, tom); !errors.Is(err, ErrNoExtension) {
			t.Errorf("tom without an extension: %v", err)
		}
		if got := f.boxNames(jana, access.Scope{}); got != "Main, jana" {
			t.Errorf("jana reads %q", got)
		}
		if got := f.boxNames(tom, access.Scope{}); got != "Main" {
			t.Errorf("tom reads %q", got)
		}
		if got := f.boxNames(kim, access.Scope{}); got != "Kim's fax, Sales orders" {
			t.Errorf("kim reads %q", got)
		}
		if got := f.boxNames(0, access.Scope{IDs: []int64{f.sales}}); got != "Kim's fax, Sales orders" {
			t.Errorf("fax.view in Sales sees %q", got)
		}

		// The name follows the person and the department.
		f.tx(func(tx *store.Tx) error {
			_, err := tx.Exec(f.ctx, `UPDATE accounts SET first_name = 'Jana', last_name = 'Becker' WHERE id = ?`, jana)
			return err
		})
		d, _, _ := access.GetDepartment(f.ctx, db, f.main)
		d.Name = "Fernhill IT"
		f.tx(func(tx *store.Tx) error { return access.UpdateDepartment(f.ctx, tx, d) })
		if got := f.boxNames(jana, access.Scope{}); got != "Fernhill IT, Jana Becker" {
			t.Errorf("after the renames jana reads %q", got)
		}
		// A name of its own stays; an empty one follows again.
		own = f.ownBox(janaExt)
		own.Rename("Jana's fax")
		f.tx(func(tx *store.Tx) error { return UpdateBox(f.ctx, tx, own, f.now) })
		if got := f.ownBox(janaExt).Name; got != "Jana's fax" {
			t.Errorf("a name of its own: %q", got)
		}
		own = f.ownBox(janaExt)
		own.Header = "Fernhill IT"
		f.tx(func(tx *store.Tx) error { return UpdateBox(f.ctx, tx, own, f.now) })
		if got := f.ownBox(janaExt).Name; got != "Jana's fax" {
			t.Errorf("a change of the header renamed the box to %q", got)
		}
		own = f.ownBox(janaExt)
		own.Rename("")
		f.tx(func(tx *store.Tx) error { return UpdateBox(f.ctx, tx, own, f.now) })
		if got := f.ownBox(janaExt).Name; got != "Jana Becker" {
			t.Errorf("an empty name: %q", got)
		}
		// A box made by hand needs a name.
		err := db.InTx(f.ctx, func(tx *store.Tx) error {
			_, err := CreateBox(f.ctx, tx, Box{DepartmentID: f.main, Kind: KindShared}, f.now)
			return err
		})
		if !errors.Is(err, ErrBoxInvalid) {
			t.Errorf("a box without a name: %v", err)
		}

		// An automatic box is not given to anyone else.
		for name, change := range map[string]func(b *Box){
			"kind":       func(b *Box) { b.Kind = KindShared },
			"department": func(b *Box) { b.DepartmentID = f.sales },
			"extension":  func(b *Box) { b.ExtensionID = &lobby },
		} {
			b := f.ownBox(janaExt)
			change(&b)
			err := db.InTx(f.ctx, func(tx *store.Tx) error { return UpdateBox(f.ctx, tx, b, f.now) })
			if !errors.Is(err, ErrBoxAutomatic) {
				t.Errorf("changing the %s of jana's box: %v", name, err)
			}
		}

		// Jana moves to Sales: her box and its faxes go along.
		f.tx(func(tx *store.Tx) error {
			_, err := tx.Exec(f.ctx, `INSERT INTO faxes (box_id, department_id, direction, status, created_at) VALUES (?, ?, 'in', 'received', ?)`,
				own.ID, f.main, store.TimeValue(f.now))
			return err
		})
		x, err := calling.GetExtension(f.ctx, db, janaExt)
		if err != nil {
			t.Fatal(err)
		}
		x.DepartmentID = f.sales
		f.tx(func(tx *store.Tx) error {
			if _, err := tx.Exec(f.ctx, `INSERT INTO memberships (account_id, department_id, role, created_at) VALUES (?, ?, 'user', ?)`, jana, f.sales, store.TimeValue(f.now)); err != nil {
				return err
			}
			_, err := f.calls.UpdateExtension(f.ctx, tx, x)
			return err
		})
		if !f.ensure() {
			t.Fatal("the move was not followed")
		}
		if b := f.ownBox(janaExt); b.DepartmentID != f.sales {
			t.Errorf("jana's box stayed in %d", b.DepartmentID)
		}
		if n := f.count(`SELECT COUNT(*) FROM faxes WHERE box_id = ? AND department_id = ?`, own.ID, f.sales); n != 1 {
			t.Errorf("%d faxes followed the box", n)
		}
	})
}

// A person's box goes with their extension, like their voicemail box, in
// the hourly sweep, with its faxes; a box made by hand stays. A
// department's box goes with the department, which an automatic box does
// not keep from being deleted. Neither can be deleted on its own.
func TestABoxGoesWithItsPersonOrDepartment(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		f := newFixture(t, db)
		jana := f.account("jana", "jana@fernhill.example", f.main)
		kim := f.account("kim", "kim@fernhill.example", f.main)
		janaExt := f.extension("201", f.main, jana)
		kimExt := f.extension("202", f.main, kim)
		kimsOwn := f.box(Box{DepartmentID: f.main, Name: "Kim's fax", Kind: KindUser, ExtensionID: &kimExt})
		f.ensure()
		own := f.ownBox(janaExt)
		f.tx(func(tx *store.Tx) error {
			_, err := tx.Exec(f.ctx, `INSERT INTO faxes (box_id, department_id, direction, status, created_at) VALUES (?, ?, 'in', 'received', ?)`,
				own.ID, f.main, store.TimeValue(f.now))
			return err
		})
		for _, x := range []int64{janaExt, kimExt} {
			f.tx(func(tx *store.Tx) error { _, err := f.calls.DeleteExtension(f.ctx, tx, x); return err })
		}
		f.s.sweep(f.ctx)
		if n := f.count(`SELECT COUNT(*) FROM fax_boxes WHERE id = ?`, own.ID); n != 0 {
			t.Error("the box of a deleted extension stayed")
		}
		if n := f.count(`SELECT COUNT(*) FROM faxes WHERE box_id = ?`, own.ID); n != 0 {
			t.Error("its faxes stayed")
		}
		if n := f.count(`SELECT COUNT(*) FROM fax_boxes WHERE id = ?`, kimsOwn.ID); n != 1 {
			t.Error("a box made by hand went with its extension")
		}
		if f.audits("fax_box.deleted") != 1 {
			t.Error("no audit entry for the deleted box")
		}

		var dept int64
		f.tx(func(tx *store.Tx) error {
			var err error
			dept, err = access.CreateDepartment(f.ctx, tx, access.Department{Name: "Projects"})
			return err
		})
		f.ensure()
		var box int64
		if err := db.QueryRow(f.ctx, `SELECT id FROM fax_boxes WHERE automatic = 1 AND department_id = ?`, dept).Scan(&box); err != nil {
			t.Fatalf("the department's box: %v", err)
		}
		f.tx(func(tx *store.Tx) error { return access.DeleteDepartment(f.ctx, tx, dept) })
		if n := f.count(`SELECT COUNT(*) FROM fax_boxes WHERE id = ?`, box); n != 0 {
			t.Error("the department's box stayed")
		}
	})
}

// The setting detect_new_numbers decides whether a number entered from
// now on listens for fax machines, and into which box: a number that
// leads straight to a person into their own box, any other into its
// department's. Numbers entered before are never touched.
func TestNewNumbersListenAsTheSettingSays(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		f := newFixture(t, db)
		WatchNumbers(f.calls)
		jana := f.account("jana", "jana@fernhill.example", f.main)
		janaExt := f.extension("201", f.main, jana)
		lobby := f.extension("202", f.main, 0)
		var trunk int64
		f.tx(func(tx *store.Tx) error {
			var err error
			trunk, err = f.calls.CreateTrunk(f.ctx, tx, calling.Trunk{Name: "Carrier", TemplateID: calling.GenericTemplate, Transport: "udp", Enabled: true, Inbound: true,
				Settings: calling.GenericSettings{Mode: "address", Host: "198.51.100.7"}}, "")
			return err
		})
		number := 100
		enter := func(dest *calling.Destination, dept int64) calling.DID {
			t.Helper()
			number++
			var id int64
			f.tx(func(tx *store.Tx) error {
				var err error
				id, err = f.calls.CreateDID(f.ctx, tx, calling.DID{Number: "+4930231255" + idText(int64(number))[1:], TrunkID: trunk, DepartmentID: dept, Destination: dest})
				return err
			})
			d, err := calling.GetDID(f.ctx, db, id)
			if err != nil {
				t.Fatal(err)
			}
			return d
		}
		listensInto := func(d calling.DID) string {
			t.Helper()
			x, found, err := GetDetection(f.ctx, db, d.ID)
			if err != nil {
				t.Fatal(err)
			}
			if !found {
				return ""
			}
			return x.BoxName
		}
		toJana := &calling.Destination{Kind: calling.KindExtension, ID: idText(janaExt)}
		toLobby := &calling.Destination{Kind: calling.KindExtension, ID: idText(lobby)}
		setTo := func(v string) {
			t.Helper()
			set, err := LoadSettings(f.ctx, db)
			if err != nil {
				t.Fatal(err)
			}
			set.DetectNewNumbers = v
			if err := SaveSettings(f.ctx, db, set, f.now); err != nil {
				t.Fatal(err)
			}
		}
		if set, _ := LoadSettings(f.ctx, db); set.DetectNewNumbers != DetectAll {
			t.Fatalf("a new server's setting is %q", set.DetectNewNumbers)
		}
		direct, main, sales := enter(toJana, f.main), enter(nil, f.main), enter(nil, f.sales)
		if got := listensInto(direct); got != "jana" {
			t.Errorf("a number to jana listens into %q", got)
		}
		if got := listensInto(main); got != "Main" {
			t.Errorf("a number without a destination listens into %q", got)
		}
		if got := listensInto(sales); got != "Sales" {
			t.Errorf("a number of Sales listens into %q", got)
		}
		if f.audits("fax_detection.set") != 3 {
			t.Errorf("%d audit entries", f.audits("fax_detection.set"))
		}

		setTo(DetectDirect)
		if got := listensInto(enter(toJana, f.main)); got != "jana" {
			t.Errorf("direct: a number to jana listens into %q", got)
		}
		if got := listensInto(enter(nil, f.main)); got != "" {
			t.Errorf("direct: a number to nobody listens into %q", got)
		}
		if got := listensInto(enter(toLobby, f.main)); got != "" {
			t.Errorf("direct: a number to a phone without a person listens into %q", got)
		}

		setTo(DetectOff)
		if got := listensInto(enter(toJana, f.main)); got != "" {
			t.Errorf("off: a number to jana listens into %q", got)
		}
		// The numbers entered before keep what they had, and one turned
		// off stays off.
		f.tx(func(tx *store.Tx) error { _, err := DeleteDetection(f.ctx, tx, main.ID); return err })
		setTo(DetectAll)
		for _, d := range []calling.DID{direct, sales} {
			if listensInto(d) == "" {
				t.Errorf("%s stopped listening", d.Number)
			}
		}
		if got := listensInto(main); got != "" {
			t.Errorf("a number turned off listens again into %q", got)
		}
		if b, err := DetectionBox(f.ctx, db, direct); err != nil || b.Name != "jana" {
			t.Errorf("the box picked for jana's number: %+v %v", b, err)
		}
	})
}
