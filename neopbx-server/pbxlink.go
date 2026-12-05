package main

import (
	"context"
	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/jobs"
	"github.com/neodeskapp/neopbx/neopbx-server/fax"
	"log"
	"os"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/ari"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/astconf"
	"github.com/neodeskapp/neopbx/neopbx-server/console/config"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/events"
	"github.com/neodeskapp/neopbx/neopbx-server/metrics"
	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
	"github.com/neodeskapp/neopbx/neopbx-server/presence"
)

// startPBX starts the link to Asterisk (package pbx) in the background:
// the first apply of Asterisk's configuration, the ARI connection and the
// call engine. It returns nil with NEOPBX_ASTERISK off. Only a password
// file that cannot be read or made stops the start; everything else is
// reported in GET /api/pbx/status while the console serves.
func startPBX(ctx context.Context, cfg *config.Config, db *store.DB, bus *events.Bus, mc *metrics.Collector,
	tlsSource pbx.TLSSource, calls *calling.Store, pres *presence.Service, faxes *fax.Service, registry *jobs.Registry) (*pbx.Service, error) {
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
	// Core calling writes its devices, trunks and failsafe into the
	// configuration and gives the engine its directory and journal.
	source.Add(calls.Part())
	// Presence puts the hints into departments, adds the server's own
	// extension state and gives each device its subscribe scope.
	source.Add(pres.Part())
	// Devices suggest the music on hold class of the call handling
	// settings.
	source.Add(calls.MusicPart())
	// Fax writes its dialplan helpers and T.38 on analogue adapters.
	source.Add(faxes.Part())
	journal := calling.NewJournal(db)
	registry.Add("call journal", journal.Run)
	// The directory reads the store again after each change in the
	// background, so the engine never waits for the database.
	registry.Add("call directory", calls.Directory().Run)
	svc, err := pbx.New(pbx.Options{
		Directory: calls.Directory(),
		// Fax detection marks the DIDs that listen for fax machines.
		Routing:   faxes.Routing(calls.Directory()),
		Resolvers: map[engine.DestinationKind]engine.Resolver{engine.DestinationFax: faxes.Resolver()},
		Features:  calls.Features(),
		Journal:   journal,
		ConfigDir: cfg.AsteriskConfigDir,
		Source:    source,
		Link:      client,
		Control:   pbx.Control{Path: cfg.AsteriskControl},
		Bus:       bus,
		Metrics:   mc.Asterisk(),
		Sink:      pres,
		Observe:   pres.Observe,
		Pickup:    engine.Pickup{Code: presence.PickupCode, Allowed: pres.MayPickUp},
	})
	if err != nil {
		return nil, err
	}
	calls.OnChange(svc.Changed)
	pres.Attach(svc)
	faxes.Attach(svc)
	faxes.OnChange(svc.Changed)
	faxes.OnChange(calls.Changed)
	// New web caller credentials work once Asterisk has them.
	calls.SetApply(func(ctx context.Context) error {
		_, err := svc.Apply(ctx)
		return err
	})
	svc.Start(ctx)
	log.Printf("Asterisk: configuration in %s, ARI at %s, control socket %s", cfg.AsteriskConfigDir, cfg.AsteriskARIURL, cfg.AsteriskControl)
	return svc, nil
}
