package main

import (
	"context"
	"strconv"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/eventlog"
	"github.com/neodeskapp/neopbx/neopbx-server/live"
	"github.com/neodeskapp/neopbx/neopbx-server/logging"
)

// seedLiveTrunks tells the live hub the lines that exist at the start with
// their last change in the event log, so a line's since survives a
// restart where the log knows when its state began, and says "at least"
// where it does not (#876). It runs before the hub and the event log's
// watcher start.
func seedLiveTrunks(ctx context.Context, db *store.DB, hub *live.Hub) {
	ctx, cancel := context.WithTimeout(ctx, 10*time.Second)
	defer cancel()
	trunks, _, err := calling.ListTrunks(ctx, db, access.Scope{All: true}, 100000, 0)
	if err != nil {
		logging.Logf("live", "WARN: could not read the lines for their since: %v", err)
		return
	}
	marks, err := eventlog.LastTrunkStates(ctx, db)
	if err != nil {
		logging.Logf("live", "WARN: could not read the lines' last states: %v", err)
		marks = nil
	}
	seeds := make(map[string]live.TrunkMark, len(trunks))
	for _, t := range trunks {
		id := strconv.FormatInt(t.ID, 10)
		seeds[id] = marks[id]
	}
	hub.SeedTrunks(seeds)
}
