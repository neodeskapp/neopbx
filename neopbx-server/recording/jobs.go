package recording

import (
	"context"
	"os"
	"path/filepath"
	"strconv"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// Audit writes one audit entry of the system for a job's work: the
// action and its details. The routes give the service the audit log.
type Audit func(ctx context.Context, action string, details map[string]any)

// batch is how many recordings one run of a job handles.
const batch = 200

// RunRetention deletes the recordings whose keep_until has passed: their
// files on the server and in the archive, and their rows. It returns how
// many went.
func (s *Service) RunRetention(ctx context.Context, audit Audit) (int, error) {
	rows, err := s.o.Store.Query(ctx, `SELECT `+rowColumns+` FROM recordings r WHERE r.keep_until IS NOT NULL
		AND r.keep_until < ? AND r.state IN (?, ?) ORDER BY r.keep_until LIMIT ?`,
		store.TimeValue(s.o.Now()), StateReady, StateFailed, batch)
	if err != nil {
		return 0, err
	}
	var list []Row
	for rows.Next() {
		r, err := scanRow(rows)
		if err != nil {
			rows.Close()
			return 0, err
		}
		list = append(list, r)
	}
	rows.Close()
	var ids []string
	for _, r := range list {
		if err := s.Remove(ctx, r); err != nil {
			s.log.Warn("could not delete an expired recording", "recording", r.ID, "err", err)
			continue
		}
		ids = append(ids, r.ID)
	}
	if len(ids) > 0 && audit != nil {
		shown := ids
		if len(shown) > 50 {
			shown = shown[:50]
		}
		audit(ctx, "recording.expired", map[string]any{"count": len(ids), "recording_ids": shown})
	}
	return len(ids), nil
}

// RunArchive copies or moves the recordings older than the setting's days
// to the archive target. It returns how many it archived.
func (s *Service) RunArchive(ctx context.Context, audit Audit) (int, error) {
	set := s.settings()
	if set.ArchiveTargetID == "" || set.ArchiveAfterDays <= 0 {
		return 0, nil
	}
	cutoff := s.o.Now().AddDate(0, 0, -set.ArchiveAfterDays)
	rows, err := s.o.Store.Query(ctx, `SELECT `+rowColumns+` FROM recordings r WHERE r.state = ? AND r.location = ?
		AND r.started_at < ? ORDER BY r.started_at LIMIT ?`, StateReady, LocationLocal, store.TimeValue(cutoff), batch)
	if err != nil {
		return 0, err
	}
	var list []Row
	for rows.Next() {
		r, err := scanRow(rows)
		if err != nil {
			rows.Close()
			return 0, err
		}
		list = append(list, r)
	}
	rows.Close()
	if len(list) == 0 {
		return 0, nil
	}
	t, err := s.openArchive(ctx, set.ArchiveTargetID)
	if err != nil {
		return 0, err
	}
	defer t.Close()
	targetID, _ := strconv.ParseInt(set.ArchiveTargetID, 10, 64)
	var ids []string
	for _, r := range list {
		local := filepath.Join(s.o.MediaDir, filepath.Clean("/"+r.File))
		name := filepath.Base(r.File)
		if err := t.Put(ctx, name, local); err != nil {
			s.log.Warn("could not archive a recording", "recording", r.ID, "err", err)
			continue
		}
		loc, file := LocationBoth, r.File
		if set.ArchiveMode == ArchiveMove {
			loc = LocationArchive
		}
		if _, err := s.o.Store.Exec(ctx, `UPDATE recordings SET location = ?, file = ?, archive_target_id = ?, archive_name = ?,
			archived_at = ? WHERE id = ?`, loc, file, targetID, name, store.TimeValue(s.o.Now()), r.ID); err != nil {
			return len(ids), err
		}
		if loc == LocationArchive {
			if err := os.Remove(local); err != nil && !os.IsNotExist(err) {
				s.log.Warn("could not remove an archived recording from the server", "recording", r.ID, "err", err)
			}
		}
		ids = append(ids, r.ID)
	}
	if len(ids) > 0 && audit != nil {
		shown := ids
		if len(shown) > 50 {
			shown = shown[:50]
		}
		audit(ctx, "recording.archived", map[string]any{"count": len(ids), "mode": set.ArchiveMode, "target_id": set.ArchiveTargetID, "recording_ids": shown})
	}
	if len(ids) > 0 {
		s.CheckStorage(ctx)
	}
	return len(ids), nil
}

// RunJobs runs retention and archive every hour until ctx ends.
func (s *Service) RunJobs(ctx context.Context, audit Audit) {
	t := time.NewTimer(time.Minute)
	defer t.Stop()
	for {
		select {
		case <-ctx.Done():
			return
		case <-t.C:
		}
		if _, err := s.RunRetention(ctx, audit); err != nil && ctx.Err() == nil {
			s.log.Warn("recording retention", "err", err)
		}
		if _, err := s.RunArchive(ctx, audit); err != nil && ctx.Err() == nil {
			s.log.Warn("recording archive", "err", err)
		}
		t.Reset(time.Hour)
	}
}
