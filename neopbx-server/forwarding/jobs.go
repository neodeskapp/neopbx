package forwarding

import (
	"context"
	"slices"
	"strconv"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/auditlog"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/logging"
)

// Run ends temporary statuses and applies the status schedule, every
// interval, until ctx ends. Each change writes an audit entry by the
// system and sends the bus event.
func (s *Store) Run(ctx context.Context, interval time.Duration) {
	if interval <= 0 {
		interval = 20 * time.Second
	}
	t := time.NewTicker(interval)
	defer t.Stop()
	done := map[int64]string{}
	for {
		if err := s.Tick(ctx, done); err != nil && ctx.Err() == nil {
			logging.Logf("forwarding", "WARN: the status schedule: %v", err)
		}
		select {
		case <-ctx.Done():
			return
		case <-t.C:
		}
	}
}

// Tick does one round of Run. done remembers the minute each schedule
// entry last ran, so an entry runs once per minute it names.
func (s *Store) Tick(ctx context.Context, done map[int64]string) error {
	now := s.now()
	type change struct {
		ext    int64
		ch     StatusChange
		action string
		entry  int64
	}
	var changes []change
	// Temporary statuses that ended.
	rows, err := s.db.Query(ctx, `SELECT extension_id, revert_to FROM extension_status WHERE until_at IS NOT NULL AND until_at <= ?`,
		store.TimeValue(now))
	if err != nil {
		return err
	}
	for rows.Next() {
		var id int64
		var revert string
		if err := rows.Scan(&id, &revert); err != nil {
			rows.Close()
			return err
		}
		if !Status(revert).Valid() {
			revert = string(Available)
		}
		changes = append(changes, change{ext: id, ch: StatusChange{Status: Status(revert), By: "expiry"}, action: "expiry"})
	}
	rows.Close()
	if err := rows.Err(); err != nil {
		return err
	}
	// Schedule entries due this minute, in each department's zone.
	s.mu.Lock()
	scheduleOff := s.scheduleOff
	s.mu.Unlock()
	var entries []ScheduleEntry
	if !scheduleOff {
		if entries, err = ListSchedule(ctx, s.db, 0); err != nil {
			return err
		}
	}
	if len(entries) > 0 {
		zones := map[int64]*time.Location{}
		zr, err := s.db.Query(ctx, `SELECT e.id, d.time_zone FROM extensions e JOIN departments d ON d.id = e.department_id`)
		if err != nil {
			return err
		}
		for zr.Next() {
			var id int64
			var tz string
			if err := zr.Scan(&id, &tz); err != nil {
				zr.Close()
				return err
			}
			zones[id] = zone(tz)
		}
		zr.Close()
		for _, e := range entries {
			loc, ok := zones[e.ExtensionID]
			if !ok {
				continue
			}
			local := now.In(loc)
			day := int(local.Weekday())
			if day == 0 {
				day = 7
			}
			minute := local.Format("2006-01-02 15:04")
			if local.Format("15:04") != e.Time || (len(e.Days) > 0 && !slices.Contains(e.Days, day)) || done[e.ID] == minute {
				continue
			}
			done[e.ID] = minute
			changes = append(changes, change{ext: e.ExtensionID, ch: StatusChange{Status: e.Status, By: "schedule"}, action: "schedule", entry: e.ID})
		}
	}
	changed := false
	for _, c := range changes {
		var info StatusInfo
		err := s.db.InTx(ctx, func(tx *store.Tx) error {
			before, err := s.SetStatus(ctx, tx, c.ext, c.ch)
			if err != nil {
				return err
			}
			details := map[string]any{"status": string(c.ch.Status), "previous": string(before.Status), "by": c.action}
			if c.entry != 0 {
				details["schedule_entry_id"] = idText(c.entry)
			}
			if err := auditlog.Write(ctx, tx, auditlog.Actor{Via: auditlog.ViaSystem}, auditlog.Entry{Action: "extension.status_changed",
				TargetType: "extension", TargetID: idText(c.ext), DepartmentID: before.DepartmentID, Details: details}); err != nil {
				return err
			}
			info, err = s.GetStatus(ctx, tx, c.ext)
			return err
		})
		if err != nil {
			logging.Logf("forwarding", "WARN: status of extension %d: %v", c.ext, err)
			continue
		}
		changed = true
		s.Publish(info, c.ch.By)
	}
	if changed {
		s.Changed()
	}
	return nil
}

// SetStatusByCode changes a status for a dial code, in the background: the
// engine's loop must not wait for the database. It writes the audit entry
// as the system on behalf of the extension.
func (s *Store) SetStatusByCode(extensionID string, st Status, code string) {
	id, err := parseExt(extensionID)
	if err != nil {
		return
	}
	// The engine reads the new status from the cache at once.
	s.mu.Lock()
	if s.states != nil {
		cur, ok := s.states[extensionID]
		if !ok {
			cur = DefaultState(extensionID)
		}
		cur.Status, cur.Until, cur.RevertTo = st, time.Time{}, ""
		s.states[extensionID] = cur
	}
	s.mu.Unlock()
	go func() {
		ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
		defer cancel()
		var info StatusInfo
		err := s.db.InTx(ctx, func(tx *store.Tx) error {
			before, err := s.SetStatus(ctx, tx, id, StatusChange{Status: st, By: "dial_code"})
			if err != nil {
				return err
			}
			if err := auditlog.Write(ctx, tx, auditlog.Actor{Via: auditlog.ViaSystem}, auditlog.Entry{Action: "extension.status_changed",
				TargetType: "extension", TargetID: extensionID, DepartmentID: before.DepartmentID,
				Details: map[string]any{"status": string(st), "previous": string(before.Status), "by": "dial_code", "dial_code": code}}); err != nil {
				return err
			}
			info, err = s.GetStatus(ctx, tx, id)
			return err
		})
		if err != nil {
			logging.Logf("forwarding", "WARN: status of extension %s by dial code: %v", extensionID, err)
			s.Changed()
			return
		}
		s.Changed()
		s.Publish(info, "dial_code")
	}()
}

func parseExt(s string) (int64, error) { return strconv.ParseInt(s, 10, 64) }
