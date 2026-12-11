package fax

import (
	"context"
	"strings"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/live"
	"github.com/neodeskapp/neopbx/neopbx-server/logging"
)

// Live events of faxes on the console's events socket (live.TypeFax): the
// web caller's Fax tab loads its list and its count again when a fax of a
// box the person reads changes, and tells about a fax that arrived.

// Notify tells the browsers of whoever may read a fax that it changed:
// read, unread or deleted (the routes), or a step of its sending or
// receiving (publish).
func (s *Service) Notify(ctx context.Context, event string, f Fax) {
	if s.o.Bus == nil {
		return
	}
	ctx, cancel := context.WithTimeout(context.WithoutCancel(ctx), 5*time.Second)
	defer cancel()
	b, err := GetBox(ctx, s.o.DB, f.BoxID)
	if err != nil {
		logging.Logf("fax", "WARN: fax %d: live event: %v", f.ID, err)
		return
	}
	readers, err := liveReaders(ctx, s, b)
	if err != nil {
		logging.Logf("fax", "WARN: fax %d: live event: %v", f.ID, err)
		return
	}
	live.PublishFax(s.o.Bus, live.Fax{ID: idText(f.ID), BoxID: idText(f.BoxID), DepartmentID: idText(f.DepartmentID),
		Direction: f.Direction, Status: f.Status, Event: event}, readers)
}

// liveReaders are who read a box without a permission (Reads).
func liveReaders(ctx context.Context, s *Service, b Box) (live.FaxReaders, error) {
	if b.Kind == KindDepartment {
		return live.FaxReaders{Departments: []int64{b.DepartmentID}}, nil
	}
	var query string
	var args []any
	if b.Kind == KindUser {
		query, args = `SELECT e.account_id FROM extensions e WHERE e.id = ? AND e.account_id IS NOT NULL`, []any{b.ExtensionID}
	} else {
		query, args = `SELECT m.account_id FROM fax_box_members m WHERE m.box_id = ? ORDER BY m.account_id`, []any{b.ID}
	}
	rows, err := s.o.DB.Query(ctx, query, args...)
	if err != nil {
		return live.FaxReaders{}, err
	}
	defer rows.Close()
	var out live.FaxReaders
	for rows.Next() {
		var id int64
		if err := rows.Scan(&id); err != nil {
			return out, err
		}
		out.Accounts = append(out.Accounts, id)
	}
	return out, rows.Err()
}

// liveEvent is the event of a bus kind ("fax.received" is "received").
func liveEvent(kind string) string { return strings.TrimPrefix(kind, "fax.") }
