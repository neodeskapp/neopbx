package main

import (
	"bytes"
	"context"
	"path/filepath"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store/storetest"
	"github.com/neodeskapp/neopbx/neopbx-server/eventlog"
	"github.com/neodeskapp/neopbx/neopbx-server/reports"
)

// The seed gives the reports pages something to show: the support queue
// over the last week, the ring group, the menu, the agents' states, the
// server's events and the scheduled reports.
func TestTheReportsSampleWeekFillsTheReports(t *testing.T) {
	db := storetest.SQLite(t)
	migrated(t, db)
	ctx := context.Background()
	if err := mark(ctx, db); err != nil {
		t.Fatal(err)
	}
	if err := seed(ctx, db, testSecret, filepath.Join(t.TempDir(), "secrets"), &bytes.Buffer{}); err != nil {
		t.Fatal(err)
	}
	run := func(id string) *reports.Result {
		def, _ := reports.Get(id)
		p, err := reports.Parse(def, func(string) string { return "" }, time.Now(), time.UTC)
		if err != nil {
			t.Fatal(err)
		}
		res, err := reports.Run(ctx, db, def, p, access.Scope{All: true}, 100, 0, time.Now())
		if err != nil {
			t.Fatalf("%s: %v", id, err)
		}
		return res
	}
	byKey := func(res *reports.Result, key, value string) reports.Row {
		for _, r := range res.Rows {
			if r[key] == value {
				return r
			}
		}
		t.Fatalf("%s has no %s %s: %v", res.Def.ID, key, value, res.Rows)
		return nil
	}
	// Six days of eight queue calls: five answered, two abandoned, one callback.
	q := byKey(run("queue_performance"), "queue", "700")
	if q["received"] != int64(48) || q["handled"] != int64(30) || q["abandoned"] != int64(12) || q["callbacks_booked"] != int64(6) {
		t.Errorf("the support queue: %v", q)
	}
	cb := byKey(run("queue_callbacks"), "queue", "700")
	if cb["callbacks_answered"] != int64(3) || cb["callbacks_failed"] != int64(3) {
		t.Errorf("callbacks: %v", cb)
	}
	g := byKey(run("ring_groups"), "ring_group", "600")
	if g["calls"] != int64(18) || g["answered"] != int64(6) || g["abandoned"] != int64(6) {
		t.Errorf("ring group 600: %v", g)
	}
	if res := run("ivr_paths"); res.Total < 4 {
		t.Errorf("menu paths: %v", res.Rows)
	}
	states := byKey(run("agent_states"), "extension", "202")
	if states["on_break_ms"] != int64(6*30*60*1000) {
		t.Errorf("agent 202: %v", states)
	}
	if res := run("agent_logins"); res.Total != 4 {
		t.Errorf("%d login entries", res.Total)
	}
	events, total, err := eventlog.List(ctx, db, eventlog.Filter{}, 50, 0)
	if err != nil || total < 9 || events[len(events)-1].Code != eventlog.CodeServerStarted {
		t.Errorf("%d events: %v", total, err)
	}
	list, n, err := reports.ListSchedules(ctx, db, "1=1", nil, 10, 0)
	if err != nil || n != 2 || len(list[0].Recipients) == 0 {
		t.Errorf("schedules %d %+v: %v", n, list, err)
	}
}
