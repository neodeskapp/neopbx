package pbx

import (
	"context"
	"errors"
	"strings"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
)

// ErrOff is returned by the call methods while the server runs without
// Asterisk (NEOPBX_ASTERISK off).
var ErrOff = errors.New("pbx: the server runs without Asterisk")

// Calls lists the live calls of the engine.
func (s *Service) Calls(ctx context.Context) ([]engine.CallSnapshot, error) {
	if s == nil {
		return nil, ErrOff
	}
	return s.eng.Calls(ctx)
}

// MakeCall asks the engine to make a call for an extension.
func (s *Service) MakeCall(ctx context.Context, req engine.CallRequest) (string, error) {
	if s == nil {
		return "", ErrOff
	}
	return s.eng.MakeCall(ctx, req)
}

// HangUp ends a live call.
func (s *Service) HangUp(ctx context.Context, id string) error {
	if s == nil {
		return ErrOff
	}
	return s.eng.HangUp(ctx, id)
}

// TrunkStates returns what the engine knows of each trunk.
func (s *Service) TrunkStates(ctx context.Context) (map[string]engine.TrunkState, error) {
	if s == nil {
		return nil, ErrOff
	}
	return s.eng.TrunkStates(ctx)
}

// Registration is a trunk's state in Asterisk.
type Registration struct {
	// Known is false when Asterisk has no endpoint for the trunk.
	Known bool
	// Reachable is whether Asterisk reaches the provider (qualify), nil
	// when it does not check.
	Reachable *bool
	// Status is the outbound registration's state as Asterisk names it
	// ("Registered", "Unregistered", "Rejected"), "" for a trunk that
	// does not register or when Asterisk could not be asked.
	Status string
}

// TrunkRegistrations asks Asterisk about trunks by their endpoint names
// (trk-<id>): the endpoint over ARI, the registrations over the control
// socket.
func (s *Service) TrunkRegistrations(ctx context.Context, resources []string) (map[string]Registration, error) {
	if s == nil {
		return nil, ErrOff
	}
	out := map[string]Registration{}
	for _, r := range resources {
		var reg Registration
		ep, err := s.o.Link.Endpoint(ctx, "PJSIP", r)
		if err == nil {
			reg.Known = true
			up := ep.State == asterisk.EndpointOnline
			if ep.State != asterisk.EndpointUnknown {
				reg.Reachable = &up
			}
		}
		out[r] = reg
	}
	if s.o.Control != nil {
		if text, err := s.o.Control.Command(ctx, "pjsip show registrations"); err == nil {
			for name, status := range ParseRegistrations(text) {
				if reg, ok := out[name]; ok {
					reg.Status = status
					out[name] = reg
				}
			}
		}
	}
	return out, nil
}

// ParseRegistrations reads the output of "pjsip show registrations": a
// line per registration, "<name>/<server uri>  <auth>  <status> ...".
func ParseRegistrations(text string) map[string]string {
	out := map[string]string{}
	for _, line := range strings.Split(text, "\n") {
		f := strings.Fields(line)
		if len(f) < 3 {
			continue
		}
		name, _, ok := strings.Cut(f[0], "/")
		if !ok || !strings.HasPrefix(name, engine.TrunkEndpointPrefix) {
			continue
		}
		for _, w := range f[1:] {
			switch w {
			case "Registered", "Unregistered", "Rejected":
				out[name] = w
			}
		}
	}
	return out
}
