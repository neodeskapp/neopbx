package calling

import (
	"context"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/astconf"
	"github.com/neodeskapp/neopbx/neopbx-server/logging"
	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
)

// Part is the pbx.Part of core calling: it adds the devices, trunks,
// hints, emergency route and inbound fallback to Asterisk's
// configuration, and the extensions and devices to the engine's model.
// It writes the directory's reading that includes every change made
// before the apply (Directory.Fresh), so Asterisk and the engine know the
// same devices.
type Part struct{ s *Store }

var _ pbx.Part = Part{}

// Part returns the store's pbx.Part.
func (s *Store) Part() Part { return Part{s: s} }

// Fill adds core calling's data to the model.
func (p Part) Fill(ctx context.Context, m *pbx.Model) error {
	view, err := p.s.Directory().Fresh(ctx)
	if err != nil {
		return err
	}
	pm := view.snap.model
	sys := m.Asterisk.System
	offered := func(t astconf.Transport) bool {
		switch t {
		case astconf.TransportUDP:
			return sys.UDP.Enabled
		case astconf.TransportTCP:
			return sys.TCP.Enabled
		case astconf.TransportTLS:
			return sys.TLS.Enabled
		case astconf.TransportWS:
			return sys.WebSocket
		}
		return false
	}
	// A device or trunk on a transport the server does not offer (TLS
	// before a certificate is there) stays out, so the rest still
	// applies.
	trunks := map[string]astconf.Trunk{}
	for _, t := range pm.trunks {
		if !offered(t.Transport) {
			logging.Logf("calling", "WARN: trunk %s is left out of Asterisk: the server does not offer %s", t.ID, t.Transport)
			continue
		}
		trunks[t.ID] = t
		m.Asterisk.Trunks = append(m.Asterisk.Trunks, t)
	}
	devices := map[string]bool{}
	for _, d := range pm.devices {
		if !offered(d.Transport) {
			logging.Logf("calling", "WARN: device %s is left out of Asterisk: the server does not offer %s", d.ID, d.Transport)
			continue
		}
		d.EmergencyRoute = offeredHops(d.EmergencyRoute, trunks)
		devices[d.ID] = true
		m.Asterisk.Devices = append(m.Asterisk.Devices, d)
	}
	for _, h := range pm.hints {
		var ids []string
		for _, id := range h.DeviceIDs {
			if devices[id] {
				ids = append(ids, id)
			}
		}
		if len(ids) > 0 {
			h.DeviceIDs = ids
			m.Asterisk.Hints = append(m.Asterisk.Hints, h)
		}
	}
	m.Asterisk.Emergency = pm.emergency
	m.Asterisk.Emergency.Route = offeredHops(pm.emergency.Route, trunks)
	m.Asterisk.InboundFallback = pm.fallback
	var fb []string
	for _, id := range pm.fallback.DeviceIDs {
		if devices[id] {
			fb = append(fb, id)
		}
	}
	m.Asterisk.InboundFallback.DeviceIDs = fb
	m.Extensions = append(m.Extensions, pm.extensions...)
	m.Devices = append(m.Devices, pm.engDevs...)
	return nil
}

// offeredHops keeps the hops of an emergency route whose trunk went into
// the configuration and puts them in the order the failsafe tries them
// (decision P42): the trunks an admin chose first, as they come, then the
// trunks that can carry the caller ID, then those that cannot (from_user
// without send_pai), which are still tried because a call with the
// trunk's own number beats none. At most astconf.MaxEmergencyHops stay.
func offeredHops(route []astconf.EmergencyHop, trunks map[string]astconf.Trunk) []astconf.EmergencyHop {
	var chosen, carrying, rest []astconf.EmergencyHop
	for _, hop := range route {
		t, ok := trunks[hop.TrunkID]
		switch {
		case !ok:
		case hop.Chosen:
			chosen = append(chosen, hop)
		case t.CarriesCallerID():
			carrying = append(carrying, hop)
		default:
			rest = append(rest, hop)
		}
	}
	out := append(append(chosen, carrying...), rest...)
	if len(out) > astconf.MaxEmergencyHops {
		out = out[:astconf.MaxEmergencyHops]
	}
	return out
}
