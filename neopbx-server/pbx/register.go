package pbx

import (
	"context"
	"errors"
	"strconv"
	"strings"
	"sync"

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

// HoldTrunk marks a trunk (its endpoint name, trk-<id>) as under a
// connection test until release is called: the engine keeps using it
// (trunkDown is false), and the live listener hears that the test runs
// and nothing else of the trunk, so the test's own sign-in shows neither
// as an outage nor in the trunk's history. Holds of the same trunk nest.
func (s *Service) HoldTrunk(resource string) (release func()) {
	if s == nil {
		return func() {}
	}
	s.testMu.Lock()
	if s.testing == nil {
		s.testing = map[string]int{}
	}
	s.testing[resource]++
	first := s.testing[resource] == 1
	s.testMu.Unlock()
	if first && s.o.Live != nil {
		s.o.Live.TrunkTesting(resource, true)
	}
	var once sync.Once
	return func() {
		once.Do(func() {
			s.testMu.Lock()
			s.testing[resource]--
			last := s.testing[resource] <= 0
			if last {
				delete(s.testing, resource)
			}
			s.testMu.Unlock()
			if !last {
				return
			}
			if s.o.Live != nil {
				s.o.Live.TrunkTesting(resource, false)
			}
			// What Asterisk says now, the test's answer, goes out as usual.
			s.liveTrunks()
		})
	}
}

// underTest reports whether a connection test holds the trunk.
func (s *Service) underTest(resource string) bool {
	s.testMu.Lock()
	defer s.testMu.Unlock()
	return s.testing[resource] > 0
}

// RegistrationLine is one outbound registration as "pjsip show
// registrations" prints it.
type RegistrationLine struct {
	// Known is false when Asterisk has no registration of the name.
	Known bool
	// Status is Registered, Unregistered or Rejected.
	Status string
	// Next is how many seconds remain until Asterisk sends the
	// registration again (negative when it is overdue). Asterisk sets it
	// anew each time it schedules a registration: on an answer, and when
	// it is told to register again.
	Next int
}

// ParseRegistrationLines reads "pjsip show registrations" with the time
// to the next registration: "<name>/<server uri>  <auth>  <status>
// (exp. 3585s)" or "(exp. 5s ago)".
func ParseRegistrationLines(text string) map[string]RegistrationLine {
	out := map[string]RegistrationLine{}
	for _, line := range strings.Split(text, "\n") {
		f := strings.Fields(line)
		if len(f) < 3 {
			continue
		}
		name, _, ok := strings.Cut(f[0], "/")
		if !ok || !strings.HasPrefix(name, engine.TrunkEndpointPrefix) {
			continue
		}
		r := RegistrationLine{Known: true}
		for i, w := range f[1:] {
			switch w {
			case "Registered", "Unregistered", "Rejected":
				r.Status = w
			case "(exp.":
				if i+2 < len(f) {
					n := strings.TrimSuffix(strings.TrimSuffix(f[i+2], ")"), "s")
					if v, err := strconv.Atoi(n); err == nil {
						r.Next = v
						if i+3 < len(f) && strings.HasPrefix(f[i+3], "ago") {
							r.Next = -v
						}
					}
				}
			}
		}
		if r.Status != "" {
			out[name] = r
		}
	}
	return out
}

// RegistrationNow asks Asterisk about one trunk's registration now. Like
// the background poll it keeps the answer for trunkDown and the live
// listener (which hear nothing of a trunk under test).
func (s *Service) RegistrationNow(ctx context.Context, resource string) (RegistrationLine, error) {
	if s == nil {
		return RegistrationLine{}, ErrOff
	}
	if s.o.Control == nil {
		return RegistrationLine{}, ErrNotRunning
	}
	s.regMu.Lock()
	text, err := s.o.Control.Command(ctx, "pjsip show registrations")
	if err != nil {
		s.regMu.Unlock()
		return RegistrationLine{}, err
	}
	m := ParseRegistrations(text)
	s.regs.Store(&m)
	s.regMu.Unlock()
	s.liveTrunks()
	return ParseRegistrationLines(text)[resource], nil
}

// Contact is what Asterisk knows of the provider a trunk points at, from
// the qualify OPTIONS it sends: Avail, Unavail, NonQual (not checked) or
// Unknown, and the round trip of the last answer ("" when none).
type Contact struct {
	Known  bool
	Status string
	RTT    string
}

// ParseContactLines reads "pjsip show contacts" with each contact's round
// trip: "Contact:  <aor>/<uri>  <hash>  <status>  <rtt>".
func ParseContactLines(text string) map[string]Contact {
	out := map[string]Contact{}
	for _, line := range strings.Split(text, "\n") {
		f := strings.Fields(line)
		if len(f) < 4 || f[0] != "Contact:" {
			continue
		}
		aor, _, ok := strings.Cut(f[1], "/")
		if !ok || strings.HasPrefix(aor, "<") {
			continue
		}
		c := Contact{Known: true, Status: f[3]}
		if len(f) > 4 {
			c.RTT = f[4]
		}
		// One answering contact is enough.
		if prev, ok := out[aor]; ok && prev.Status == "Avail" {
			continue
		}
		out[aor] = c
	}
	return out
}

// ContactNow asks Asterisk about the provider of one trunk now.
func (s *Service) ContactNow(ctx context.Context, resource string) (Contact, error) {
	if s == nil {
		return Contact{}, ErrOff
	}
	if s.o.Control == nil {
		return Contact{}, ErrNotRunning
	}
	text, err := s.o.Control.Command(ctx, "pjsip show contacts")
	if err != nil {
		return Contact{}, err
	}
	return ParseContactLines(text)[resource], nil
}

// Qualify has Asterisk send the trunk's provider an OPTIONS request now;
// ContactNow reads the answer. It changes nothing on the line.
func (s *Service) Qualify(ctx context.Context, resource string) error {
	if s == nil {
		return ErrOff
	}
	if s.o.Control == nil {
		return ErrNotRunning
	}
	if !strings.HasPrefix(resource, engine.TrunkEndpointPrefix) || strings.ContainsAny(resource, " \t\r\n\x00") {
		return ErrNoRegistration
	}
	_, err := s.o.Control.Command(ctx, "pjsip qualify "+resource)
	return err
}

// NewControlOnly is a service that talks to Asterisk only through its
// control socket: the registration, contact and qualify commands, and the
// holds of connection tests. Tools and the tests against a real Asterisk
// use it; it runs no engine and applies no configuration.
func NewControlOnly(c Controller, live LiveListener) *Service {
	return &Service{o: Options{Control: c, Live: live}}
}
