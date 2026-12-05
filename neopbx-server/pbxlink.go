package main

import (
	"context"
	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/jobs"
	"log"
	"os"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/ari"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/astconf"
	"github.com/neodeskapp/neopbx/neopbx-server/bridges"
	"github.com/neodeskapp/neopbx/neopbx-server/console/config"
	"github.com/neodeskapp/neopbx/neopbx-server/console/media"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/events"
	"github.com/neodeskapp/neopbx/neopbx-server/mediaconf"
	"github.com/neodeskapp/neopbx/neopbx-server/metrics"
	"github.com/neodeskapp/neopbx/neopbx-server/music"
	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
	"github.com/neodeskapp/neopbx/neopbx-server/presence"
)

// startPBX starts the link to Asterisk (package pbx) in the background:
// the first apply of Asterisk's configuration, the ARI connection and the
// call engine. It returns nil with NEOPBX_ASTERISK off. Only a password
// file that cannot be read or made stops the start; everything else is
// reported in GET /api/pbx/status while the console serves.
func startPBX(ctx context.Context, cfg *config.Config, db *store.DB, bus *events.Bus, mc *metrics.Collector,
	tlsSource pbx.TLSSource, calls *calling.Store, pres *presence.Service, folder *media.Service, registry *jobs.Registry) (*pbx.Service, error) {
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
	// Bridges to other phone systems are trunks of their own.
	source.Add(bridges.Part{DB: db, Sealer: calls})
	// Presence puts the hints into departments, adds the server's own
	// extension state and gives each device its subscribe scope.
	source.Add(pres.Part())
	// The media settings: codecs, SRTP, TLS, DTMF and NAT of each device
	// and trunk, STUN, TURN and the tone zone.
	source.Add(mediaconf.Part{DB: db, Sealer: calls})
	// The music on hold classes, and the class of each department's
	// devices.
	if folder != nil {
		source.Add(music.Part{S: music.New(db, folder)})
	}
	// The other devices suggest the music on hold class of the call
	// handling settings.
	source.Add(calls.MusicPart())
	journal := calling.NewJournal(db)
	registry.Add("call journal", journal.Run)
	// The directory reads the store again after each change in the
	// background, so the engine never waits for the database.
	registry.Add("call directory", calls.Directory().Run)
	// Devices and trunks that cannot meet a required media setting take
	// emergency calls only. The engine routes with the directory's data,
	// those restrictions and the bridges.
	held := mediaconf.NewRestrictions(ctx, db, calls)
	calls.OnChange(held.Reload)
	routing := bridges.NewRouting(ctx, held.Routing(calls.Directory()), db)
	calls.OnChange(routing.Reload)
	svc, err := pbx.New(pbx.Options{
		Directory: held.Directory(calls.Directory()),
		Routing:   routing,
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
	// New web caller credentials work once Asterisk has them.
	calls.SetApply(func(ctx context.Context) error {
		_, err := svc.Apply(ctx)
		return err
	})
	svc.Start(ctx)
	log.Printf("Asterisk: configuration in %s, ARI at %s, control socket %s", cfg.AsteriskConfigDir, cfg.AsteriskARIURL, cfg.AsteriskControl)
	return svc, nil
}
