package main

import (
	"context"
	"log"
	"os"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/ari"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/astconf"
	"github.com/neodeskapp/neopbx/neopbx-server/bridges"
	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/config"
	"github.com/neodeskapp/neopbx/neopbx-server/console/jobs"
	"github.com/neodeskapp/neopbx/neopbx-server/console/media"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/ivrmenus"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/events"
	"github.com/neodeskapp/neopbx/neopbx-server/forwarding"
	"github.com/neodeskapp/neopbx/neopbx-server/ivr"
	"github.com/neodeskapp/neopbx/neopbx-server/mediaconf"
	"github.com/neodeskapp/neopbx/neopbx-server/metrics"
	"github.com/neodeskapp/neopbx/neopbx-server/music"
	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
	"github.com/neodeskapp/neopbx/neopbx-server/presence"
	"github.com/neodeskapp/neopbx/neopbx-server/prompts"
	"github.com/neodeskapp/neopbx/neopbx-server/queues/queuestore"
	"github.com/neodeskapp/neopbx/neopbx-server/ringgroups"
	"github.com/neodeskapp/neopbx/neopbx-server/schedules"
)

// startPBX starts the link to Asterisk (package pbx) in the background:
// the first apply of Asterisk's configuration, the ARI connection and the
// call engine. It returns nil with NEOPBX_ASTERISK off. Only a password
// file that cannot be read or made stops the start; everything else is
// reported in GET /api/pbx/status while the console serves.
func startPBX(ctx context.Context, cfg *config.Config, db *store.DB, bus *events.Bus, mc *metrics.Collector,
	tlsSource pbx.TLSSource, calls *calling.Store, statuses *forwarding.Store, pres *presence.Service, registry *jobs.Registry,
	voice *prompts.Library, qs *queuestore.Service, folder *media.Service) (*pbx.Service, error) {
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
	// An extension rings by its status and forwarding rules, forwards may
	// reach outside numbers and "my mobile", and devices change their
	// status with dial codes. The pickup code is a dial code too. Ring
	// groups, paging groups and intercom are destination kinds of their
	// own; the intercom code reaches the engine through the directory. An
	// extension without a ring time of its own rings 30 seconds.
	dests := engine.NewDestinations(30 * time.Second)
	forwarding.Register(dests, forwarding.Options{Source: statuses})
	groups := &ringgroups.Runtime{Source: ringgroups.For(calls), Bus: bus}
	groups.Register(dests)
	dialCodes := engine.NewDialCodes(statuses)
	forwarding.RegisterFeatures(dialCodes, statuses, statuses.SetStatusByCode)
	// IVR menus are a destination kind of their own. Their prompts play
	// from the sound packs and prompt sets; without a library a menu plays
	// its uploaded greeting and takes keys.
	menus := ivr.New(db)
	calls.OnChange(menus.Invalidate)
	var speaker ivr.Speaker = ivr.RecordingsOnly
	if voice != nil {
		speaker = ivr.PromptSpeaker{Library: voice}
	}
	dests.Register(ivr.Kind, &ivr.Resolver{
		Menus: menus, Speaker: speaker,
		Recordings:      &ivr.Recordings{Dir: ivrmenus.GreetingsDir(cfg.AsteriskSpoolDir)},
		Extensions:      calls.Directory().Extensions,
		DefaultLanguage: menus.DepartmentLanguage,
	})
	dests.Register(schedules.KindOverride, &schedules.OverrideResolver{DB: db, Store: calls.Schedules(), Changed: calls.Changed})
	// Queues add their destination kinds and numbers, and run inside the
	// engine.
	qs.Manager.Register(dests)
	// Devices and trunks that cannot meet a required media setting take
	// emergency calls only. The engine routes with the directory's data,
	// those restrictions and the bridges.
	held := mediaconf.NewRestrictions(ctx, db, calls)
	calls.OnChange(held.Reload)
	routing := bridges.NewRouting(ctx, held.Routing(calls.Directory()), db)
	calls.OnChange(routing.Reload)
	svc, err := pbx.New(pbx.Options{
		Destinations: dests,
		DialCodes:    dialCodes,
		Directory:    qs.Manager.Directory(groups.Directory(held.Directory(calls.Directory()))),
		Routing:      routing,
		Features:     calls.Features(),
		Journal:      journal,
		ConfigDir:    cfg.AsteriskConfigDir,
		Source:       source,
		Link:         client,
		Control:      pbx.Control{Path: cfg.AsteriskControl},
		Bus:          bus,
		Metrics:      mc.Asterisk(),
		Sink:         pres,
		Observe:      pres.Observe,
		Pickup:       engine.Pickup{Code: presence.PickupCode, Allowed: pres.MayPickUp},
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
	if err := qs.Manager.Attach(ctx, svc.Engine()); err != nil {
		log.Printf("WARN: the queues could not start in the call engine: %v", err)
	}
	log.Printf("Asterisk: configuration in %s, ARI at %s, control socket %s", cfg.AsteriskConfigDir, cfg.AsteriskARIURL, cfg.AsteriskControl)
	return svc, nil
}
