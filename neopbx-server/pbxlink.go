package main

import (
	"context"
	"log"
	"os"
	"path/filepath"
	"strconv"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/ari"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/astconf"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/simulated"
	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/config"
	"github.com/neodeskapp/neopbx/neopbx-server/console/jobs"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/events"
	"github.com/neodeskapp/neopbx/neopbx-server/live"
	"github.com/neodeskapp/neopbx/neopbx-server/metrics"
	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
)

// startPBX starts the link to Asterisk (package pbx) in the background:
// the first apply of Asterisk's configuration, the ARI connection and the
// call engine. It returns nil with NEOPBX_ASTERISK off. Only a password
// file that cannot be read or made stops the start; everything else is
// reported in GET /api/pbx/status while the console serves.
func startPBX(ctx context.Context, cfg *config.Config, db *store.DB, bus *events.Bus, mc *metrics.Collector,
	tlsSource pbx.TLSSource, calls *calling.Store, registry *jobs.Registry, hub *live.Hub) (*pbx.Service, error) {
	if !cfg.Asterisk {
		log.Printf("NEOPBX_ASTERISK is off: no link to Asterisk")
		return nil, nil
	}
	password, err := pbx.LoadARIPassword(cfg.DataDir)
	if err != nil {
		return nil, err
	}
	var link pbx.Link
	var control pbx.Controller = pbx.Control{Path: cfg.AsteriskControl}
	configDir := cfg.AsteriskConfigDir
	if cfg.AsteriskSimulated {
		link, control = simulated.New(simulatedPhones(db)), nil
		configDir = filepath.Join(cfg.DataDir, "asterisk-simulated")
		if err := os.MkdirAll(configDir, 0o750); err != nil {
			return nil, err
		}
		log.Printf("WARN: NEOPBX_ASTERISK_SIMULATED is on: calls run against an Asterisk simulated in memory, nothing reaches a phone")
	} else {
		client, err := ari.New(ari.Config{URL: cfg.AsteriskARIURL + "/ari", Username: astconf.ARIUser, Password: password})
		if err != nil {
			return nil, err
		}
		link = client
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
	// Core calling writes its devices, trunks and failsafe into the
	// configuration and gives the engine its directory and journal.
	source.Add(calls.Part())
	journal := calling.NewJournal(db)
	registry.Add("call journal", journal.Run)
	svc, err := pbx.New(pbx.Options{
		Directory: calls.Directory(),
		Routing:   calls.Directory(),
		Journal:   journal,
		Sink:      hub,
		Live:      hub,
		ConfigDir: configDir,
		Source:    source,
		Link:      link,
		Control:   control,
		Bus:       bus,
		Metrics:   mc.Asterisk(),
	})
	if err != nil {
		return nil, err
	}
	calls.OnChange(svc.Changed)
	svc.Start(ctx)
	if !cfg.AsteriskSimulated {
		log.Printf("Asterisk: configuration in %s, ARI at %s, control socket %s", cfg.AsteriskConfigDir, cfg.AsteriskARIURL, cfg.AsteriskControl)
	}
	return svc, nil
}

// simulatedPhones lists the phones of the simulated Asterisk: every
// device that is on (registered, except web callers, which register only
// while a browser has them open) and every trunk that is on.
func simulatedPhones(db *store.DB) simulated.Lister {
	return func(ctx context.Context) ([]simulated.Endpoint, error) {
		var out []simulated.Endpoint
		devices, _, err := calling.ListDevices(ctx, db, access.Scope{All: true}, 0, 10000, 0)
		if err != nil {
			return nil, err
		}
		for _, d := range devices {
			if d.Enabled {
				out = append(out, simulated.Endpoint{Resource: engine.EndpointPrefix + idString(d.ID), Name: d.Name,
					Online: d.Kind != calling.DeviceWeb})
			}
		}
		trunks, _, err := calling.ListTrunks(ctx, db, access.Scope{All: true}, 1000, 0)
		if err != nil {
			return nil, err
		}
		for _, t := range trunks {
			if t.Enabled {
				out = append(out, simulated.Endpoint{Resource: engine.TrunkEndpointPrefix + idString(t.ID), Name: t.Name, Online: true})
			}
		}
		return out, nil
	}
}

func idString(id int64) string { return strconv.FormatInt(id, 10) }
