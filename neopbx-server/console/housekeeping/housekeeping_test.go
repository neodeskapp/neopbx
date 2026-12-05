package housekeeping

import (
	"context"
	"fmt"
	"strings"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/jobs"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store/storetest"
)

func TestRunOnceDeletesWhatIsOlderThanTheRule(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		ctx := context.Background()
		ddl := db.Pick(`CREATE TABLE notes (id INTEGER PRIMARY KEY, created_at TEXT NOT NULL)`,
			`CREATE TABLE notes (id INTEGER PRIMARY KEY, created_at TIMESTAMPTZ NOT NULL)`)
		if _, err := db.Exec(ctx, ddl); err != nil {
			t.Fatal(err)
		}
		now := time.Date(2026, 12, 5, 12, 0, 0, 0, time.UTC)
		for id, age := range map[int]time.Duration{1: 31 * 24 * time.Hour, 2: 29 * 24 * time.Hour, 3: time.Minute} {
			if _, err := db.Exec(ctx, `INSERT INTO notes (id, created_at) VALUES (?, ?)`, id, store.TimeValue(now.Add(-age))); err != nil {
				t.Fatal(err)
			}
		}
		s := New(db)
		s.now = func() time.Time { return now }
		days := 30
		s.Add(Rule{Name: "notes", Table: "notes", Column: "created_at", Keep: func(context.Context) time.Duration {
			return time.Duration(days) * 24 * time.Hour
		}})
		res, err := s.RunOnce(ctx)
		if err != nil || len(res) != 1 || res[0].Deleted != 1 {
			t.Fatalf("RunOnce = %+v, %v; want one row deleted", res, err)
		}
		var left int
		if err := db.QueryRow(ctx, `SELECT COUNT(*) FROM notes`).Scan(&left); err != nil || left != 2 {
			t.Errorf("%d rows left (%v), want 2", left, err)
		}
		// Keep is read at every run, and zero keeps everything
		days = 0
		if res, err := s.RunOnce(ctx); err != nil || len(res) != 0 {
			t.Errorf("with zero days: %+v, %v", res, err)
		}
	})
}

func TestAFailingRuleDoesNotStopTheOthers(t *testing.T) {
	db := storetest.SQLite(t)
	ctx := context.Background()
	if _, err := db.Exec(ctx, `CREATE TABLE kept (id INTEGER PRIMARY KEY, created_at TEXT NOT NULL)`); err != nil {
		t.Fatal(err)
	}
	if _, err := db.Exec(ctx, `INSERT INTO kept (created_at) VALUES ('2020-01-01T00:00:00.000Z')`); err != nil {
		t.Fatal(err)
	}
	s := New(db)
	day := func(context.Context) time.Duration { return 24 * time.Hour }
	s.Add(Rule{Name: "missing", Table: "no_such_table", Column: "created_at", Keep: day})
	s.Add(Rule{Name: "kept", Table: "kept", Column: "created_at", Keep: day})
	res, err := s.RunOnce(ctx)
	if err == nil || !strings.Contains(err.Error(), "missing") {
		t.Errorf("error %v, want one naming the failed rule", err)
	}
	if len(res) != 1 || res[0].Name != "kept" || res[0].Deleted != 1 {
		t.Errorf("results %+v", res)
	}
}

// TestRunOnceDeletesInBatches checks #24: a rule with more old rows than
// one batch deletes them all, one batch per statement, and keeps the new
// ones.
func TestRunOnceDeletesInBatches(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		ctx := context.Background()
		ddl := db.Pick(`CREATE TABLE logs (key TEXT PRIMARY KEY, at TEXT NOT NULL)`,
			`CREATE TABLE logs (key TEXT PRIMARY KEY, at TIMESTAMPTZ NOT NULL)`)
		if _, err := db.Exec(ctx, ddl); err != nil {
			t.Fatal(err)
		}
		now := time.Date(2026, 12, 5, 12, 0, 0, 0, time.UTC)
		for i := 0; i < 25; i++ {
			at := now.Add(-48 * time.Hour)
			if i >= 23 {
				at = now
			}
			if _, err := db.Exec(ctx, `INSERT INTO logs (key, at) VALUES (?, ?)`, fmt.Sprintf("k%02d", i), store.TimeValue(at)); err != nil {
				t.Fatal(err)
			}
		}
		old := BatchSize
		BatchSize = 4
		t.Cleanup(func() { BatchSize = old })
		s := New(db)
		s.now = func() time.Time { return now }
		s.Add(Rule{Name: "logs", Table: "logs", Column: "at", Key: "key", Keep: func(context.Context) time.Duration { return 24 * time.Hour }})
		res, err := s.RunOnce(ctx)
		if err != nil || len(res) != 1 || res[0].Deleted != 23 {
			t.Fatalf("RunOnce = %+v, %v; want 23 rows deleted", res, err)
		}
		var left int
		if err := db.QueryRow(ctx, `SELECT COUNT(*) FROM logs`).Scan(&left); err != nil || left != 2 {
			t.Errorf("%d rows left (%v), want 2", left, err)
		}
	})
}

func TestAddRefusesNamesThatAreNotPlain(t *testing.T) {
	defer func() {
		if recover() == nil {
			t.Error("a table name with SQL in it was taken")
		}
	}()
	New(nil).Add(Rule{Name: "x", Table: "t; DROP TABLE users", Column: "c", Keep: func(context.Context) time.Duration { return time.Hour }})
}

func TestRegisterAddsTheJob(t *testing.T) {
	reg := jobs.New()
	New(nil).Register(reg)
	if names := reg.Names(); len(names) != 1 || names[0] != "housekeeping" {
		t.Errorf("jobs %v", names)
	}
}
