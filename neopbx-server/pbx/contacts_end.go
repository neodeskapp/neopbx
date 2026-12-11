package pbx

import (
	"context"
	"fmt"
	"regexp"
	"sort"
	"strings"

	"github.com/neodeskapp/neopbx/neopbx-server/logging"
)

// A device that loses its SIP login (a new password when a phone lets go
// of it, #1120, #1246) can no longer register or call out once Asterisk
// has the new password, but a phone that registered before keeps its
// contact until the registration expires and goes on ringing for the
// extension (#1382). Asterisk has no CLI or AMI command that removes a
// registered contact (lead/neopbx/ASTERISK-BUGS.md, B9); PJSIP keeps the
// contacts of its registrar in Asterisk's database under
// registrar/contact/<aor>;@<hash>, and deleting a key there ends that
// contact at once. NeoPBX writes one AOR per device with the endpoint's
// name (decision P8).

// contactKey is a key of registrar/contact as "database show" prints it:
// "/registrar/contact/dev-17;@0f1e2d3c..." followed by its value.
var contactKey = regexp.MustCompile(`(?m)^/registrar/contact/([a-z0-9][a-z0-9-]{0,62};@[0-9a-f]{1,64})\s*:`)

// EndLogins removes the registered contacts of the endpoints right after
// the next apply that reloads Asterisk's configuration, so the phones
// that still hold the old passwords stop ringing, and cannot register
// again in between. It asks for that apply itself. A nil service does
// nothing; a name NeoPBX does not write is skipped.
func (s *Service) EndLogins(endpoints ...string) {
	if s == nil {
		return
	}
	s.cmu.Lock()
	for _, e := range endpoints {
		if !notifyName.MatchString(e) {
			logging.Logf("pbx", "WARN: %q is not an endpoint NeoPBX writes; its contacts stay", e)
			continue
		}
		if s.endLogins == nil {
			s.endLogins = map[string]bool{}
		}
		s.endLogins[e] = true
	}
	s.cmu.Unlock()
	s.Changed()
}

// takeEndLogins hands an apply the endpoints whose contacts go once it
// reloaded; endpoints queued later wait for the next apply.
func (s *Service) takeEndLogins() []string {
	s.cmu.Lock()
	defer s.cmu.Unlock()
	out := make([]string, 0, len(s.endLogins))
	for e := range s.endLogins {
		out = append(out, e)
	}
	s.endLogins = nil
	sort.Strings(out)
	return out
}

// requeueEndLogins puts endpoints back for the next apply, after one
// that failed: their contacts must not go before Asterisk has the new
// passwords, or the phones register again with the old ones.
func (s *Service) requeueEndLogins(endpoints []string) {
	if len(endpoints) == 0 {
		return
	}
	s.cmu.Lock()
	if s.endLogins == nil {
		s.endLogins = map[string]bool{}
	}
	for _, e := range endpoints {
		s.endLogins[e] = true
	}
	s.cmu.Unlock()
}

// DropContacts deletes the registered contacts of the endpoints from
// Asterisk's database and says how many went. Without a control socket
// there is no Asterisk running, so no contact either.
func (s *Service) DropContacts(ctx context.Context, endpoints []string) (int, error) {
	if len(endpoints) == 0 || s.o.Control == nil {
		return 0, nil
	}
	out, err := s.o.Control.Command(ctx, "database show registrar/contact")
	if err != nil {
		return 0, err
	}
	n := 0
	for _, key := range ContactKeys(out, endpoints) {
		res, err := s.o.Control.Command(ctx, "database del registrar/contact "+key)
		if err != nil {
			return n, err
		}
		// "Database entry removed.", or "... does not exist." for a
		// contact that expired in between
		if !strings.Contains(res, "removed") && !strings.Contains(res, "does not exist") {
			return n, fmt.Errorf("pbx: database del registrar/contact %s: %s", key, strings.TrimSpace(res))
		}
		n++
	}
	return n, nil
}

// ContactKeys picks the registrar/contact keys of the endpoints from the
// output of "database show registrar/contact", in their order.
func ContactKeys(out string, endpoints []string) []string {
	want := map[string]bool{}
	for _, e := range endpoints {
		want[e] = true
	}
	var keys []string
	for _, m := range contactKey.FindAllStringSubmatch(out, -1) {
		aor, _, _ := strings.Cut(m[1], ";@")
		if want[aor] {
			keys = append(keys, m[1])
		}
	}
	return keys
}
