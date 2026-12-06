// Package sysadmin holds the routes of the server's own administration
// that are not settings of a calling feature (docs/system.md): updates,
// storage and retention, system notifications, the texts of the mails, the
// advanced settings and the standby server.
package sysadmin

import (
	"context"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/kit"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/updater"
)

type handlers struct {
	d       *kit.Deps
	updates *updater.Service
}

// Register adds the routes and the background jobs.
func Register(d *kit.Deps, a *authn.Service) {
	h := &handlers{d: d, updates: newUpdater(d)}
	view := d.RequirePermission("server.config")
	step := a.StepUpForSessions

	d.Router.Get("/api/system/updates", h.getUpdates, view)
	d.Router.Post("/api/system/updates/check", h.checkUpdates, view)
	d.Router.Post("/api/system/updates/install", h.installUpdate, view, step)
	d.Router.Delete("/api/system/updates/request", h.cancelUpdate, view, step)
	d.Router.Get("/api/settings/updates", h.getUpdateSettings, view)
	d.Router.Put("/api/settings/updates", h.saveUpdateSettings, view, step)

	if d.Store == nil {
		return
	}
	d.Job("update check", h.runUpdateChecks)
}

// setConfig saves a setting inside a transaction, like store.SetConfig.
func setConfig(ctx context.Context, q store.Querier, key, value string) error {
	_, err := q.Exec(ctx, `INSERT INTO server_config (key, value, updated_at) VALUES (?, ?, ?)
		ON CONFLICT (key) DO UPDATE SET value = excluded.value, updated_at = excluded.updated_at`,
		key, value, store.TimeValue(time.Now()))
	return err
}

// getConfig reads a setting, "" when it was never saved or does not read.
func getConfig(ctx context.Context, db *store.DB, key string) string {
	v, _, err := db.GetConfig(ctx, key)
	if err != nil {
		return ""
	}
	return v
}
