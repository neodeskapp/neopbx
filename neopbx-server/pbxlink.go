package main

import (
	"context"
	"log"
	"os"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/ari"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/astconf"
	"github.com/neodeskapp/neopbx/neopbx-server/console/config"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/events"
	"github.com/neodeskapp/neopbx/neopbx-server/metrics"
	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
)

// startPBX starts the link to Asterisk (package pbx) in the background:
// the first apply of Asterisk's configuration, the ARI connection and the
// call engine. It returns nil with NEOPBX_ASTERISK off. Only a password
// file that cannot be read or made stops the start; everything else is
// reported in GET /api/pbx/status while the console serves.
func startPBX(ctx context.Context, cfg *config.Config, db *store.DB, bus *events.Bus, mc *metrics.Collector, tlsSource pbx.TLSSource) (*pbx.Service, error) {
	if !cfg.Asterisk {
		log.Printf("NEOPBX_ASTERISK is off: no link to Asterisk")
		return nil, nil
	}
	password, err := pbx.LoadARIPassword(cfg.DataDir)
	if err != nil {
		return nil, err
	}
	client, err := ari.New(ari.Config{URL: cfg.AsteriskARIURL + "/ari", Username: astconf.ARIUser, Password: password})
	if err != nil {
		return nil, err
	}
	source := pbx.NewSettingsSource(func(ctx context.Context) (*config.Config, error) {
		saved, err := db.AllConfig(ctx)
		if err != nil {
			return nil, err
		}
		return config.Load(os.Getenv, saved)
	}, password)
	if tlsSource != nil {
		source.Add(pbx.TLSPart{Source: tlsSource})
	}
	svc, err := pbx.New(pbx.Options{
		ConfigDir: cfg.AsteriskConfigDir,
		Source:    source,
		Link:      client,
		Control:   pbx.Control{Path: cfg.AsteriskControl},
		Bus:       bus,
		Metrics:   mc.Asterisk(),
	})
	if err != nil {
		return nil, err
	}
	svc.Start(ctx)
	log.Printf("Asterisk: configuration in %s, ARI at %s, control socket %s", cfg.AsteriskConfigDir, cfg.AsteriskARIURL, cfg.AsteriskControl)
	return svc, nil
}
