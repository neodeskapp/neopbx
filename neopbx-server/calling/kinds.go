package calling

import (
	"context"
	"slices"
	"sync"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// A later feature adds a destination kind with RegisterKind: its name and
// the table of its records. DIDs, inbound rules, a trunk's default
// destination and every other place that takes a destination then accept
// it, the number space names its records, and the directory resolves
// their numbers to the kind (the engine then asks its resolver).

var (
	kindsMu    sync.RWMutex
	kindTables = map[string]string{}
	removers   []Remover
)

// RegisterKind adds a destination kind whose records are rows of table,
// a table with the columns id, name and department_id. A package calls it
// from init. Registering a kind twice keeps the first table.
func RegisterKind(kind, table string) {
	kindsMu.Lock()
	defer kindsMu.Unlock()
	if _, ok := kindTables[kind]; ok || kind == KindExtension {
		return
	}
	kindTables[kind] = table
	Kinds = append(Kinds, kind)
}

func kindTable(kind string) (string, bool) {
	kindsMu.RLock()
	defer kindsMu.RUnlock()
	t, ok := kindTables[kind]
	return t, ok
}

func knownKind(kind string) bool {
	kindsMu.RLock()
	defer kindsMu.RUnlock()
	return slices.Contains(Kinds, kind)
}

// Remover is told in the transaction that deletes a record which other
// records may point at, so it can drop or clear its references. kind and
// id name the record.
type Remover func(ctx context.Context, tx *store.Tx, kind, id string) error

// OnRemove adds a Remover. A package calls it from init.
func OnRemove(fn Remover) {
	kindsMu.Lock()
	defer kindsMu.Unlock()
	removers = append(removers, fn)
}

// Removed clears the references to a deleted destination: DIDs and
// trunks lose it, inbound rules to it go, and every Remover is told.
func Removed(ctx context.Context, tx *store.Tx, kind, id string) error {
	if _, err := tx.Exec(ctx, `UPDATE dids SET destination_kind = '', destination_id = '' WHERE destination_kind = ? AND destination_id = ?`, kind, id); err != nil {
		return err
	}
	if _, err := tx.Exec(ctx, `UPDATE trunks SET default_destination_kind = '', default_destination_id = '' WHERE default_destination_kind = ? AND default_destination_id = ?`, kind, id); err != nil {
		return err
	}
	if _, err := tx.Exec(ctx, `DELETE FROM inbound_rules WHERE destination_kind = ? AND destination_id = ?`, kind, id); err != nil {
		return err
	}
	kindsMu.RLock()
	list := append([]Remover(nil), removers...)
	kindsMu.RUnlock()
	for _, fn := range list {
		if err := fn(ctx, tx, kind, id); err != nil {
			return err
		}
	}
	return nil
}

// registeredDepartment reads the department of a record of a registered
// kind; found is false when there is no such record.
func registeredDepartment(ctx context.Context, q store.Querier, kind string, id int64) (int64, bool, error) {
	table, ok := kindTable(kind)
	if !ok {
		return 0, false, nil
	}
	var dept int64
	err := q.QueryRow(ctx, `SELECT department_id FROM `+table+` WHERE id = ?`, id).Scan(&dept)
	if isNoRows(err) {
		return 0, false, nil
	}
	return dept, err == nil, err
}

// numberNameSQL is the expression ListNumbers and Lookup use for the name
// of a number's owner.
func numberNameSQL() string {
	kindsMu.RLock()
	defer kindsMu.RUnlock()
	expr := `COALESCE(e.name, '')`
	if len(kindTables) == 0 {
		return expr
	}
	kinds := make([]string, 0, len(kindTables))
	for k := range kindTables {
		kinds = append(kinds, k)
	}
	slices.Sort(kinds)
	expr = `CASE`
	for _, k := range kinds {
		expr += ` WHEN n.kind = '` + k + `' THEN (SELECT x.name FROM ` + kindTables[k] + ` x WHERE x.id = n.owner_id)`
	}
	return `COALESCE(` + expr + ` ELSE e.name END, '')`
}

// CheckDestination checks a destination a later feature stores: its kind
// exists, the record exists, and in multi-company mode it lies in the
// department. A nil destination passes.
func CheckDestination(ctx context.Context, q store.Querier, d *Destination, departmentID int64) error {
	return checkDestinationIn(ctx, q, d, departmentID)
}

// CheckName checks a name people give a record, as every record of core
// calling does.
func CheckName(name string) error { return checkName(name) }
