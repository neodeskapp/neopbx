package pbx

import (
	"context"
	"errors"
	"strings"

	"github.com/neodeskapp/neopbx/neopbx-server/engine"
)

// ErrNoRegistration is what RefreshRegistration returns for a trunk
// Asterisk has no outbound registration of: it is off, does not
// register, or its configuration is not applied yet.
var ErrNoRegistration = errors.New("pbx: the trunk has no registration in Asterisk")

// RefreshRegistration has Asterisk send the trunk's REGISTER again now,
// over the control socket, and forget the last state it polled, so the
// next status shows the new answer. resource is the trunk's endpoint
// name, trk-<id>.
func (s *Service) RefreshRegistration(ctx context.Context, resource string) error {
	if s == nil {
		return ErrOff
	}
	if s.o.Control == nil {
		return ErrNotRunning
	}
	if !strings.HasPrefix(resource, engine.TrunkEndpointPrefix) || strings.ContainsAny(resource, " \t\r\n\x00") {
		return ErrNoRegistration
	}
	out, err := s.o.Control.Command(ctx, "pjsip send register "+resource)
	if err != nil {
		return err
	}
	// Asterisk 24 answers "Unable to retrieve registration <name>" for a
	// name it has no registration of.
	if strings.Contains(out, "Unable to retrieve registration") {
		return ErrNoRegistration
	}
	return nil
}
