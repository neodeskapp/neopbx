package calling

import (
	"context"
	"fmt"
	"strconv"
	"strings"

	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// The number space: every internal number someone can dial is a row of
// numbers with the kind and id of what owns it. Extensions now, ring
// groups, queues, IVR menus, parking and conference rooms later take their
// numbers through Reserve, so no two things ever share a number.

// CheckInternalNumber checks that number can be an internal number in the
// department: 2 to 8 digits, not starting with 0, not an emergency number
// of the server's country, and in multi-company mode within the
// department's number range.
func CheckInternalNumber(ctx context.Context, q store.Querier, number string, departmentID int64) error {
	if !reInternal.MatchString(number) {
		return ErrNumberInvalid
	}
	plan, err := Plan(ctx, q)
	if err != nil {
		return err
	}
	if _, emergency := plan.Emergency(number); emergency {
		return ErrNumberInvalid
	}
	multi, err := access.MultiCompany(ctx, q)
	if err != nil {
		return err
	}
	if !multi {
		return nil
	}
	d, found, err := access.GetDepartment(ctx, q, departmentID)
	if err != nil {
		return err
	}
	if !found {
		return ErrDepartmentInvalid
	}
	if !InRange(number, d.NumberRangeStart, d.NumberRangeEnd) {
		return ErrNumberOutsideRange
	}
	return nil
}

// InRange reports whether number lies in a department's range. An empty
// range takes every number.
func InRange(number, start, end string) bool {
	if start == "" || end == "" {
		return true
	}
	return len(number) == len(start) && len(number) == len(end) && number >= start && number <= end
}

// NumberCheck refuses an internal number for a reason a later part owns,
// such as a number that starts with a bridge's prefix (package bridges).
// It answers nil for a number it has nothing against.
type NumberCheck func(ctx context.Context, q store.Querier, number string) error

var numberChecks []NumberCheck

// RegisterNumberCheck adds a check that Reserve and Move ask before they
// take a number. Register in an init function.
func RegisterNumberCheck(c NumberCheck) { numberChecks = append(numberChecks, c) }

func checkNumber(ctx context.Context, q store.Querier, number string) error {
	for _, c := range numberChecks {
		if err := c(ctx, q, number); err != nil {
			return err
		}
	}
	return nil
}

// Reserve takes a number for an owner. A number that is taken answers
// ErrNumberTaken.
func Reserve(ctx context.Context, tx *store.Tx, number, kind string, ownerID, departmentID int64, now timeNow) error {
	if err := checkNumber(ctx, tx, number); err != nil {
		return err
	}
	n, err := count(ctx, tx, `SELECT COUNT(*) FROM numbers WHERE number = ?`, number)
	if err != nil {
		return err
	}
	if n > 0 {
		return ErrNumberTaken
	}
	_, err = tx.Exec(ctx, `INSERT INTO numbers (number, kind, owner_id, department_id, created_at) VALUES (?, ?, ?, ?, ?)`,
		number, kind, ownerID, departmentID, store.TimeValue(now()))
	return err
}

// Release frees the numbers of an owner.
func Release(ctx context.Context, tx *store.Tx, kind string, ownerID int64) error {
	_, err := tx.Exec(ctx, `DELETE FROM numbers WHERE kind = ? AND owner_id = ?`, kind, ownerID)
	return err
}

// Move gives an owner's number a new number or department.
func Move(ctx context.Context, tx *store.Tx, kind string, ownerID int64, number string, departmentID int64) error {
	if err := checkNumber(ctx, tx, number); err != nil {
		return err
	}
	n, err := count(ctx, tx, `SELECT COUNT(*) FROM numbers WHERE number = ? AND NOT (kind = ? AND owner_id = ?)`, number, kind, ownerID)
	if err != nil {
		return err
	}
	if n > 0 {
		return ErrNumberTaken
	}
	_, err = tx.Exec(ctx, `UPDATE numbers SET number = ?, department_id = ? WHERE kind = ? AND owner_id = ?`, number, departmentID, kind, ownerID)
	return err
}

// ListNumbers lists the numbers in scope by number, with the name of what
// owns them.
func ListNumbers(ctx context.Context, q store.Querier, scope access.Scope, limit, offset int) ([]NumberEntry, int, error) {
	cond, args := scope.SQL("n.department_id")
	total, err := count(ctx, q, `SELECT COUNT(*) FROM numbers n WHERE `+cond, args...)
	if err != nil {
		return nil, 0, fmt.Errorf("count numbers: %w", err)
	}
	rows, err := q.Query(ctx, `SELECT n.number, n.kind, n.owner_id, n.department_id, COALESCE(e.name, ''), n.created_at
		FROM numbers n LEFT JOIN extensions e ON n.kind = 'extension' AND e.id = n.owner_id
		WHERE `+cond+` ORDER BY length(n.number), n.number LIMIT ? OFFSET ?`, append(args, limit, offset)...)
	if err != nil {
		return nil, 0, fmt.Errorf("list numbers: %w", err)
	}
	defer rows.Close()
	out := []NumberEntry{}
	for rows.Next() {
		var e NumberEntry
		var owner int64
		if err := rows.Scan(&e.Number, &e.Kind, &owner, &e.DepartmentID, &e.Name, &e.CreatedAt); err != nil {
			return nil, 0, err
		}
		e.OwnerID = idText(owner)
		out = append(out, e)
	}
	return out, total, rows.Err()
}

// Lookup says what owns a number; found is false for a free one.
func Lookup(ctx context.Context, q store.Querier, number string) (NumberEntry, bool, error) {
	var e NumberEntry
	var owner int64
	err := q.QueryRow(ctx, `SELECT n.number, n.kind, n.owner_id, n.department_id, COALESCE(e.name, ''), n.created_at
		FROM numbers n LEFT JOIN extensions e ON n.kind = 'extension' AND e.id = n.owner_id WHERE n.number = ?`, number).
		Scan(&e.Number, &e.Kind, &owner, &e.DepartmentID, &e.Name, &e.CreatedAt)
	if err != nil {
		if isNoRows(err) {
			return e, false, nil
		}
		return e, false, err
	}
	e.OwnerID = idText(owner)
	return e, true, nil
}

// DefaultSpaceStart and DefaultSpaceEnd bound the numbers FreeNumbers
// suggests in a department without a range of its own.
const (
	DefaultSpaceStart = "100"
	DefaultSpaceEnd   = "999"
)

// FreeNumbers suggests up to n free numbers for the department, lowest
// first: in its number range when it has one, else from 100 to 999.
func FreeNumbers(ctx context.Context, q store.Querier, departmentID int64, n int) ([]string, error) {
	d, found, err := access.GetDepartment(ctx, q, departmentID)
	if err != nil {
		return nil, err
	}
	if !found {
		return nil, ErrDepartmentInvalid
	}
	start, end := d.NumberRangeStart, d.NumberRangeEnd
	if start == "" || end == "" {
		start, end = DefaultSpaceStart, DefaultSpaceEnd
	}
	lo, err1 := strconv.Atoi(start)
	hi, err2 := strconv.Atoi(end)
	if err1 != nil || err2 != nil || len(start) != len(end) {
		return nil, ErrNumberInvalid
	}
	rows, err := q.Query(ctx, `SELECT number FROM numbers WHERE length(number) = ? AND number >= ? AND number <= ?`, len(start), start, end)
	if err != nil {
		return nil, err
	}
	taken := map[string]bool{}
	for rows.Next() {
		var s string
		if err := rows.Scan(&s); err != nil {
			rows.Close()
			return nil, err
		}
		taken[s] = true
	}
	rows.Close()
	if err := rows.Err(); err != nil {
		return nil, err
	}
	plan, err := Plan(ctx, q)
	if err != nil {
		return nil, err
	}
	out := []string{}
	for i := lo; i <= hi && len(out) < n; i++ {
		s := fmt.Sprintf("%0*d", len(start), i)
		if _, emergency := plan.Emergency(s); taken[s] || emergency || strings.HasPrefix(s, "0") {
			continue
		}
		out = append(out, s)
	}
	return out, nil
}
