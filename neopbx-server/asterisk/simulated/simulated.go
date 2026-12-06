// Package simulated is an Asterisk in memory for a server without one:
// the test stack's browser tests, screenshots and demos run the real call
// engine against it (NEOPBX_ASTERISK_SIMULATED). It is the fake of
// asterisk/fake on the real clock, with a phone for every device and
// every trunk that is on. The phones answer after a few seconds and hang
// up after a long while, so calls made through the API (POST /api/calls)
// stay up long enough to look at. Nothing leaves the process: no SIP, no
// audio.
package simulated

import (
	"context"
	"sync"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/ari"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/fake"
	"github.com/neodeskapp/neopbx/neopbx-server/internal/clock"
	"github.com/neodeskapp/neopbx/neopbx-server/logging"
)

// Endpoint is a phone of the simulation: a device (dev-<id>) or a trunk
// (trk-<id>), and whether it is registered.
type Endpoint struct {
	Resource string
	Name     string
	Online   bool
}

// Lister names the endpoints the simulation should have now.
type Lister func(ctx context.Context) ([]Endpoint, error)

// How the simulated phones behave.
const (
	answerAfter = 3 * time.Second
	hangUpAfter = 15 * time.Minute
	// syncEvery is how often the phones follow the store.
	syncEvery = 5 * time.Second
)

// Link is the simulated Asterisk. It is a pbx.Link.
type Link struct {
	*fake.Fake
	list    Lister
	started time.Time

	mu     sync.Mutex
	phones map[string]*fake.Phone
}

// New returns a simulation whose phones follow list.
func New(list Lister) *Link {
	return &Link{
		Fake: fake.New(clock.Real(), fake.Options{}), list: list, started: time.Now().UTC(),
		phones: map[string]*fake.Phone{},
	}
}

// Run adds the phones, connects, and keeps the phones in step with the
// store until ctx ends.
func (l *Link) Run(ctx context.Context) error {
	l.sync(ctx, false)
	// A connect as ARI's client reports it, so the engine and the link
	// ask for what they need.
	l.Disconnect()
	l.Reconnect()
	t := time.NewTicker(syncEvery)
	defer t.Stop()
	for {
		select {
		case <-ctx.Done():
			return ctx.Err()
		case <-t.C:
			l.sync(ctx, true)
		}
	}
}

// Info names the simulation and when it started.
func (l *Link) Info(context.Context) (ari.Info, error) {
	return ari.Info{Version: "simulated", StartedAt: l.started, ReloadedAt: l.started}, nil
}

// sync adds a phone for each new endpoint and registers or unregisters
// each as list says; each change reaches the event stream as Asterisk
// reports it. A phone added after the connect (announce) reports its
// registration too.
func (l *Link) sync(ctx context.Context, announce bool) {
	lctx, cancel := context.WithTimeout(ctx, 10*time.Second)
	defer cancel()
	eps, err := l.list(lctx)
	if err != nil {
		logging.Logf("pbx", "WARN: the simulated phones could not follow the store: %v", err)
		return
	}
	l.mu.Lock()
	defer l.mu.Unlock()
	seen := map[string]bool{}
	for _, ep := range eps {
		seen[ep.Resource] = true
		ph := l.phones[ep.Resource]
		if ph == nil {
			ph = l.AddPhone(ep.Resource, asterisk.Party{Name: ep.Name}, fake.Behaviour{
				RespondAfter: 200 * time.Millisecond, AnswerAfter: answerAfter, HangUpAfter: hangUpAfter,
			})
			l.phones[ep.Resource] = ph
			if announce && ep.Online {
				// A new phone registers: Asterisk reports the endpoint.
				ph.SetOnline(false)
			}
		}
		ph.SetOnline(ep.Online)
	}
	for r, ph := range l.phones {
		if !seen[r] {
			ph.SetOnline(false)
		}
	}
}
