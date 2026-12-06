package main

import (
	"context"
	"log"
	"net"
	"strconv"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/ami"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/astconf"
	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/config"
	"github.com/neodeskapp/neopbx/neopbx-server/console/jobs"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/events"
	"github.com/neodeskapp/neopbx/neopbx-server/security"
)

// newSecurity makes the attack protection and the limits of outside
// calls and reads them from the store (docs/security.md). Core calling
// asks the limits on every outside call. A list that cannot be read is
// logged; the server starts with an empty one and reads it again every
// 15 seconds.
func newSecurity(ctx context.Context, cfg *config.Config, db *store.DB, bus *events.Bus, calls *calling.Store) (*security.Service, *security.CallLimits) {
	sec := security.New(security.Options{DB: db, Bus: bus})
	if err := sec.Load(ctx); err != nil {
		log.Printf("WARN: the address list: %v", err)
	}
	limits := security.NewCallLimits(db, nil, func() *time.Location { return cfg.TimeZone })
	if err := limits.Refresh(ctx); err != nil {
		log.Printf("WARN: the call limits: %v", err)
	}
	calls.SetGuard(limits)
	return sec, limits
}

// securityPart adds the address list and the manager interface to
// Asterisk's configuration and starts the job that reads Asterisk's
// security events, with NEOPBX_ASTERISK_AMI_PORT not 0.
func securityPart(cfg *config.Config, sec *security.Service, ariPassword string, registry *jobs.Registry) security.Part {
	part := security.Part{S: sec, AMIPort: cfg.AsteriskAMIPort, AMISecret: security.AMISecretFrom(ariPassword)}
	// A simulated Asterisk (NEOPBX_ASTERISK_SIMULATED) has no manager
	// interface to report attacks; the ACL is still written.
	if cfg.AsteriskAMIPort == 0 || sec == nil || cfg.AsteriskSimulated {
		return part
	}
	client := ami.New(ami.Config{
		Addr:     net.JoinHostPort(cfg.ARIHost, strconv.Itoa(cfg.AsteriskAMIPort)),
		Username: astconf.AMIUser,
		Secret:   part.AMISecret,
		OnState: func(err error) {
			if err != nil {
				log.Printf("WARN: Asterisk's security events: %v", err)
			}
		},
	})
	sec.SetSIPWatcher(client.Connected)
	registry.Add("sip attack detection", func(ctx context.Context) {
		client.Run(ctx, func(e ami.Event) {
			sec.HandleSecurityEvent(ctx, security.SecurityEvent{Name: e.Name(), Service: e["Service"],
				AccountID: e["AccountID"], RemoteAddress: e["RemoteAddress"]})
		})
	})
	return part
}
