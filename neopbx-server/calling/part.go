package calling

import (
	"context"

	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
)

// Part is the pbx.Part of core calling: it adds the devices, trunks,
// hints, emergency route and inbound fallback to Asterisk's
// configuration, and the extensions and devices to the engine's model.
// It reads the store's current state at every apply.
type Part struct{ s *Store }

var _ pbx.Part = Part{}

// Part returns the store's pbx.Part.
func (s *Store) Part() Part { return Part{s: s} }

// Fill adds core calling's data to the model.
func (p Part) Fill(ctx context.Context, m *pbx.Model) error {
	snap, err := p.s.load(ctx)
	if err != nil {
		return err
	}
	pm := snap.model
	m.Asterisk.Devices = append(m.Asterisk.Devices, pm.devices...)
	m.Asterisk.Trunks = append(m.Asterisk.Trunks, pm.trunks...)
	m.Asterisk.Hints = append(m.Asterisk.Hints, pm.hints...)
	m.Asterisk.Emergency = pm.emergency
	m.Asterisk.InboundFallback = pm.fallback
	m.Users = append(m.Users, pm.users...)
	m.Devices = append(m.Devices, pm.engDevs...)
	return nil
}
