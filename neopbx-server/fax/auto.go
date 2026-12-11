package fax

import (
	"context"
	"errors"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/auditlog"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// Fax works without setup (docs/fax.md#fax-boxes): every person with an
// extension and every department has a box of their own, made by the
// server the first time it needs it, and a number can take faxes with
// one switch that picks the box itself.

func init() {
	// A department that is deleted takes its automatic box with it, and
	// the boxes of people whose extension went before it.
	access.RegisterDepartmentCleanup(func(ctx context.Context, tx *store.Tx, department int64) error {
		ids, err := boxIDs(ctx, tx, `SELECT id FROM fax_boxes WHERE department_id = ? AND automatic = 1
			AND (kind = 'department' OR extension_id IS NULL) ORDER BY id`, department)
		if err != nil {
			return err
		}
		for _, id := range ids {
			if _, _, err := DeleteBox(ctx, tx, id); err != nil {
				return err
			}
		}
		return nil
	})
}

func boxIDs(ctx context.Context, q store.Querier, query string, args ...any) ([]int64, error) {
	rows, err := q.Query(ctx, query, args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []int64
	for rows.Next() {
		var id int64
		if err := rows.Scan(&id); err != nil {
			return nil, err
		}
		out = append(out, id)
	}
	return out, rows.Err()
}

// missingBoxes finds whether EnsureBoxes has anything to do, with reads
// only, so the routes that call it on every request write nothing while
// every box is there.
const missingBoxes = `SELECT 1 FROM extensions e WHERE e.account_id IS NOT NULL
		AND NOT EXISTS (SELECT 1 FROM fax_boxes b WHERE b.kind = 'user' AND b.extension_id = e.id)
	UNION ALL SELECT 1 FROM departments d
		WHERE NOT EXISTS (SELECT 1 FROM fax_boxes b WHERE b.kind = 'department' AND b.department_id = d.id)
	UNION ALL SELECT 1 FROM fax_boxes b JOIN extensions e ON e.id = b.extension_id
		WHERE b.automatic = 1 AND b.kind = 'user' AND b.department_id <> e.department_id`

// EnsureBoxes makes the box of every person with an extension who has no
// box of the kind user, and of every department without a box of the
// kind department, and keeps a person's automatic box in their
// extension's department (with its faxes). It never changes another box.
// It reports whether it changed anything.
func EnsureBoxes(ctx context.Context, q store.Querier, now time.Time) (bool, error) {
	var one int
	err := q.QueryRow(ctx, `SELECT COUNT(*) FROM (`+missingBoxes+` LIMIT 1) m`).Scan(&one)
	if err != nil || one == 0 {
		return false, err
	}
	ts := store.TimeValue(now)
	changed := int64(0)
	for _, stmt := range []string{
		`INSERT INTO fax_boxes (department_id, name, kind, extension_id, automatic, mail_members, created_at, updated_at)
			SELECT e.department_id, '', 'user', e.id, 1, 1, ?, ? FROM extensions e
			WHERE e.account_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM fax_boxes b WHERE b.kind = 'user' AND b.extension_id = e.id)
			ORDER BY e.id ON CONFLICT DO NOTHING`,
		`INSERT INTO fax_boxes (department_id, name, kind, automatic, mail_members, created_at, updated_at)
			SELECT d.id, '', 'department', 1, 1, ?, ? FROM departments d
			WHERE NOT EXISTS (SELECT 1 FROM fax_boxes b WHERE b.kind = 'department' AND b.department_id = d.id)
			ORDER BY d.id ON CONFLICT DO NOTHING`,
	} {
		res, err := q.Exec(ctx, stmt, ts, ts)
		if err != nil {
			return false, err
		}
		n, _ := res.RowsAffected()
		changed += n
	}
	// A person who moved to another department takes their box along;
	// the faxes follow it, so the department scope stays right.
	moved, err := boxIDs(ctx, q, `SELECT b.id FROM fax_boxes b JOIN extensions e ON e.id = b.extension_id
		WHERE b.automatic = 1 AND b.kind = 'user' AND b.department_id <> e.department_id ORDER BY b.id`)
	if err != nil {
		return false, err
	}
	for _, id := range moved {
		if _, err := q.Exec(ctx, `UPDATE fax_boxes SET department_id = (SELECT e.department_id FROM extensions e WHERE e.id = fax_boxes.extension_id),
			updated_at = ? WHERE id = ?`, ts, id); err != nil {
			return false, err
		}
		if _, err := q.Exec(ctx, `UPDATE faxes SET department_id = (SELECT b.department_id FROM fax_boxes b WHERE b.id = faxes.box_id)
			WHERE box_id = ?`, id); err != nil {
			return false, err
		}
		changed++
	}
	return changed > 0, nil
}

// OwnBox is the person's own box: the box of the kind user of their
// extension, the automatic one first. Call EnsureBoxes before it.
func OwnBox(ctx context.Context, q store.Querier, accountID int64) (Box, error) {
	var id int64
	err := q.QueryRow(ctx, `SELECT b.id FROM fax_boxes b JOIN extensions e ON e.id = b.extension_id
		WHERE b.kind = 'user' AND e.account_id = ? ORDER BY e.id, b.automatic DESC, b.id LIMIT 1`, accountID).Scan(&id)
	if isNoRows(err) {
		if _, err := senderExtension(ctx, q, accountID); err != nil {
			return Box{}, err
		}
		return Box{}, ErrBoxNotFound
	}
	if err != nil {
		return Box{}, err
	}
	return GetBox(ctx, q, id)
}

// extensionBox is the box of the kind user of an extension with a
// person, the automatic one first; found is false for an extension
// without a person or a box.
func extensionBox(ctx context.Context, q store.Querier, extensionID int64) (Box, bool, error) {
	var id int64
	err := q.QueryRow(ctx, `SELECT b.id FROM fax_boxes b JOIN extensions e ON e.id = b.extension_id
		WHERE b.kind = 'user' AND e.id = ? AND e.account_id IS NOT NULL ORDER BY b.automatic DESC, b.id LIMIT 1`, extensionID).Scan(&id)
	if isNoRows(err) {
		return Box{}, false, nil
	}
	if err != nil {
		return Box{}, false, err
	}
	b, err := GetBox(ctx, q, id)
	return b, err == nil, err
}

// departmentBox is a department's box of the kind department, the
// automatic one first.
func departmentBox(ctx context.Context, q store.Querier, department int64) (Box, error) {
	var id int64
	err := q.QueryRow(ctx, `SELECT id FROM fax_boxes WHERE kind = 'department' AND department_id = ?
		ORDER BY automatic DESC, id LIMIT 1`, department).Scan(&id)
	if isNoRows(err) {
		return Box{}, ErrBoxNotFound
	}
	if err != nil {
		return Box{}, err
	}
	return GetBox(ctx, q, id)
}

// DirectExtension is the extension a number leads straight to: its
// destination is an extension with a person. found is false otherwise.
func DirectExtension(ctx context.Context, q store.Querier, d calling.DID) (int64, bool, error) {
	if d.Destination == nil || d.Destination.Kind != calling.KindExtension {
		return 0, false, nil
	}
	id, ok := parseID(d.Destination.ID)
	if !ok {
		return 0, false, nil
	}
	var n int
	if err := q.QueryRow(ctx, `SELECT COUNT(*) FROM extensions WHERE id = ? AND account_id IS NOT NULL`, id).Scan(&n); err != nil {
		return 0, false, err
	}
	return id, n > 0, nil
}

// DetectionBox is the box a number's fax machines go to when nobody chose
// one: the person's own box when the number leads straight to a person,
// else the box of the number's department. Call EnsureBoxes before it.
func DetectionBox(ctx context.Context, q store.Querier, d calling.DID) (Box, error) {
	ext, direct, err := DirectExtension(ctx, q, d)
	if err != nil {
		return Box{}, err
	}
	if direct {
		b, found, err := extensionBox(ctx, q, ext)
		if err != nil || found {
			return b, err
		}
	}
	return departmentBox(ctx, q, d.DepartmentID)
}

// NewNumber is calling.Store's hook for a number just entered
// (Store.OnDIDCreated): with the setting detect_new_numbers it listens
// for fax machines from the start, into the box DetectionBox picks. The
// audit log names the server as who switched it on.
func NewNumber(ctx context.Context, tx *store.Tx, d calling.DID, now time.Time) error {
	set, err := LoadSettings(ctx, tx)
	if err != nil {
		return err
	}
	switch set.DetectNewNumbers {
	case DetectAll:
	case DetectDirect:
		if _, direct, err := DirectExtension(ctx, tx, d); err != nil || !direct {
			return err
		}
	default:
		return nil
	}
	if _, err := EnsureBoxes(ctx, tx, now); err != nil {
		return err
	}
	b, err := DetectionBox(ctx, tx, d)
	if errors.Is(err, ErrBoxNotFound) {
		return nil
	}
	if err != nil {
		return err
	}
	if err := SetDetection(ctx, tx, d, b, now); err != nil {
		// A box another company's: the number does not listen rather
		// than fail.
		if errors.Is(err, calling.ErrDestinationInvalid) {
			return nil
		}
		return err
	}
	return auditlog.Write(ctx, tx, systemActor, auditlog.Entry{Action: "fax_detection.set", TargetType: "did", TargetID: idText(d.ID),
		DepartmentID: d.DepartmentID, Details: map[string]any{"did": d.Number, "box": b.Name, "new_number": true}})
}

// WatchNumbers lets numbers entered through cs listen for fax machines
// as the setting detect_new_numbers says (NewNumber).
func WatchNumbers(cs *calling.Store) { cs.OnDIDCreated(NewNumber) }

// removeOrphans deletes the automatic boxes of people whose extension was
// deleted, with their faxes, like voicemail deletes the box of a deleted
// extension. It returns the folders to remove.
func (s *Service) removeOrphanBoxes(ctx context.Context) ([]string, int, error) {
	ids, err := boxIDs(ctx, s.o.DB, `SELECT id FROM fax_boxes WHERE automatic = 1 AND kind = 'user' AND extension_id IS NULL ORDER BY id`)
	if err != nil {
		return nil, 0, err
	}
	var files []string
	n := 0
	for _, id := range ids {
		err := s.o.DB.InTx(ctx, func(tx *store.Tx) error {
			b, err := GetBox(ctx, tx, id)
			if err != nil {
				return err
			}
			f, _, err := DeleteBox(ctx, tx, id)
			if err != nil {
				return err
			}
			files = append(files, f...)
			return auditlog.Write(ctx, tx, systemActor, auditlog.Entry{Action: "fax_box.deleted", TargetType: "fax_box", TargetID: idText(id),
				DepartmentID: b.DepartmentID, Details: map[string]any{"faxes": len(f), "reason": "extension_deleted"}})
		})
		switch {
		case errors.Is(err, ErrBoxNotFound), errors.Is(err, ErrBoxInUse):
			continue
		case err != nil:
			return files, n, err
		}
		n++
	}
	return files, n, nil
}
