package callflows

import (
	"context"
	"database/sql"
	"errors"
	"strconv"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/schedules"
)

// In multi-company mode a published flow stays inside its company when
// records move (#585), through calling.CheckMove: a flow moves to another
// department only when everything its published version points at lies
// there, and a destination moves only while no published flow of another
// department points at it.
func init() { calling.RegisterMoveCheck(publishedOutside) }

// Reference is a record a document points at: a destination (the
// fallback, a transfer), an extension (make_call, extension status) or
// office hours.
type Reference struct {
	Destination calling.Destination
	Schedule    string
}

// References lists the records a document points at, in the order the
// check meets them.
func References(doc Document) []Reference {
	var out []Reference
	Check(doc, Env{
		Destination: func(d calling.Destination) error {
			out = append(out, Reference{Destination: d})
			return nil
		},
		Extension: func(id string) bool {
			out = append(out, Reference{Destination: calling.Destination{Kind: calling.KindExtension, ID: id}})
			return true
		},
		Schedule: func(id string) bool {
			out = append(out, Reference{Schedule: id})
			return true
		},
	})
	return out
}

// referenceDepartment is the department of a referenced record; ok is
// false for one that is gone or is no record of the phone system.
func referenceDepartment(ctx context.Context, q store.Querier, r Reference) (int64, bool, error) {
	if r.Schedule != "" {
		s, err := schedules.GetText(ctx, q, r.Schedule)
		if errors.Is(err, schedules.ErrNotFound) {
			return 0, false, nil
		}
		return s.DepartmentID, err == nil, err
	}
	dept, err := calling.DestinationDepartment(ctx, q, r.Destination)
	if errors.Is(err, calling.ErrDestinationInvalid) {
		return 0, false, nil
	}
	return dept, err == nil, err
}

// publishedOutside is the MoveCheck of call flows. For a flow that moves
// to dept it counts what its published version points at outside dept;
// for any destination it counts the published flows outside dept that
// point at it.
func publishedOutside(ctx context.Context, q store.Querier, d calling.Destination, dept int64) (int, error) {
	n := 0
	if id, err := strconv.ParseInt(d.ID, 10, 64); d.Kind == Kind && err == nil {
		doc, err := published(ctx, q, id)
		if err != nil {
			return 0, err
		}
		for _, r := range References(doc) {
			at, known, err := referenceDepartment(ctx, q, r)
			if err != nil {
				return 0, err
			}
			if known && at != dept {
				n++
			}
		}
	}
	rows, err := q.Query(ctx, `SELECT f.id, v.document FROM call_flows f
		JOIN call_flow_versions v ON v.flow_id = f.id AND v.version = f.published_version
		WHERE f.department_id <> ?`, dept)
	if err != nil {
		return 0, err
	}
	type version struct {
		id  int64
		raw string
	}
	var list []version
	for rows.Next() {
		var v version
		if err := rows.Scan(&v.id, &v.raw); err != nil {
			rows.Close()
			return 0, err
		}
		list = append(list, v)
	}
	rows.Close()
	if err := rows.Err(); err != nil {
		return 0, err
	}
	for _, v := range list {
		if d.Kind == Kind && d.ID == strconv.FormatInt(v.id, 10) {
			// The flow itself, counted above.
			continue
		}
		doc, err := readStored(v.raw)
		if err != nil {
			continue
		}
		for _, r := range References(doc) {
			if r.Schedule == "" && r.Destination == d {
				n++
				break
			}
		}
	}
	return n, nil
}

// published is a flow's published version, an empty document while it
// has none.
func published(ctx context.Context, q store.Querier, id int64) (Document, error) {
	var raw string
	err := q.QueryRow(ctx, `SELECT v.document FROM call_flows f
		JOIN call_flow_versions v ON v.flow_id = f.id AND v.version = f.published_version WHERE f.id = ?`, id).Scan(&raw)
	if errors.Is(err, sql.ErrNoRows) {
		return Document{}, nil
	}
	if err != nil {
		return Document{}, err
	}
	doc, err := readStored(raw)
	if err != nil {
		return Document{}, nil
	}
	return doc, nil
}
