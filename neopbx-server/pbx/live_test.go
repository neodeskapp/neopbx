package pbx

import (
	"context"
	"sync"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/fake"
	"github.com/neodeskapp/neopbx/neopbx-server/console/config"
	"github.com/neodeskapp/neopbx/neopbx-server/live"
)

// liveRecorder is a LiveListener that keeps what it heard.
type liveRecorder struct {
	mu      sync.Mutex
	devices map[string]bool
	connect []map[string]bool
	trunks  map[string]live.Registration
	testing map[string][]bool
}

func (r *liveRecorder) DeviceRegistered(resource string, online bool) {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.devices[resource] = online
}

func (r *liveRecorder) DevicesRegistered(online map[string]bool) {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.connect = append(r.connect, online)
}

func (r *liveRecorder) TrunksRegistered(regs map[string]live.Registration) {
	r.mu.Lock()
	defer r.mu.Unlock()
	for k, v := range regs {
		r.trunks[k] = v
	}
}

func (r *liveRecorder) device(resource string) (online, heard bool) {
	r.mu.Lock()
	defer r.mu.Unlock()
	online, heard = r.devices[resource]
	return online, heard
}

func (r *liveRecorder) trunk(resource string) (live.Registration, bool) {
	r.mu.Lock()
	defer r.mu.Unlock()
	reg, ok := r.trunks[resource]
	return reg, ok
}

func TestTheLinkTellsTheLiveStateAboutRegistrations(t *testing.T) {
	h := newHarness(t)
	rec := &liveRecorder{devices: map[string]bool{}, trunks: map[string]live.Registration{}}
	h.svc.o.Live = rec
	src := NewSettingsSource(func(context.Context) (*config.Config, error) {
		cfg := defaultSettings(t)
		cfg.AsteriskConfigDir = h.dir
		return cfg, nil
	}, testPassword)
	src.Add(part{})
	h.svc.o.Source = src
	h.link.AddPhone("dev-alice1", asterisk.Party{Name: "Alice", Number: "201"}, fake.Behaviour{})
	bob := h.link.AddPhone("dev-bob1", asterisk.Party{Name: "Bob", Number: "202"}, fake.Behaviour{})
	trunk := h.link.AddPhone("trk-7", asterisk.Party{Name: "Provider"}, fake.Behaviour{})
	h.start()
	h.connect(time.Now())
	h.eventually("the registrations after the connect", func() bool {
		rec.mu.Lock()
		defer rec.mu.Unlock()
		return len(rec.connect) == 1 && rec.connect[0]["dev-alice1"] && rec.connect[0]["dev-bob1"]
	})
	bob.SetOnline(false)
	h.eventually("bob's phone offline", func() bool {
		online, heard := rec.device("dev-bob1")
		return heard && !online
	})
	if got := h.svc.RegisteredEndpoints(); got["dev-bob1"] || !got["dev-alice1"] {
		t.Errorf("registered now: %v", got)
	}
	trunk.SetOnline(false)
	h.eventually("the trunk unreachable", func() bool {
		reg, ok := rec.trunk("trk-7")
		return ok && reg.Reachable != nil && !*reg.Reachable
	})
	if _, heard := rec.device("trk-7"); heard {
		t.Error("a trunk was reported as a device")
	}
}

func (r *liveRecorder) TrunkTesting(resource string, testing bool) {
	r.mu.Lock()
	defer r.mu.Unlock()
	if r.testing == nil {
		r.testing = map[string][]bool{}
	}
	r.testing[resource] = append(r.testing[resource], testing)
}
