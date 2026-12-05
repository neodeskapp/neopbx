package pbx

import (
	"context"
	"errors"
	"fmt"
	"regexp"
	"slices"
	"strings"
)

// ErrNoContact is SendNotify's error for an endpoint Asterisk does not
// know.
var ErrNoContact = errors.New("pbx: Asterisk does not know the endpoint")

// notifyName is what a NOTIFY type and an endpoint name may look like: the
// names NeoPBX writes (decision P8), nothing a console command could
// split.
var notifyName = regexp.MustCompile(`^[a-z0-9][a-z0-9-]{0,62}$`)

// SendNotify sends a SIP NOTIFY of a type in pjsip_notify.conf to every
// contact of a PJSIP endpoint, with Asterisk's "pjsip send notify" over the
// control socket. ARI has no call for it. Desk phones use it to resync and
// reboot (docs/provisioning.md).
func (s *Service) SendNotify(ctx context.Context, notifyType, endpoint string) error {
	if s == nil || s.o.Control == nil {
		return fmt.Errorf("pbx: no control socket to send a NOTIFY with: %w", ErrNotRunning)
	}
	if !notifyName.MatchString(notifyType) || !notifyName.MatchString(endpoint) {
		return fmt.Errorf("pbx: %q to %q is not a NOTIFY NeoPBX sends", notifyType, endpoint)
	}
	out, err := s.o.Control.Command(ctx, "pjsip send notify "+notifyType+" endpoint "+endpoint)
	if err != nil {
		return err
	}
	return notifyResult(out)
}

// notifyResult reads the remote console's answer: "Sending NOTIFY of type
// ..." on success, "Unable to retrieve endpoint ..." for an unknown
// endpoint, and other "Unable ..." lines for the rest.
func notifyResult(out string) error {
	out = strings.TrimSpace(out)
	switch {
	case strings.Contains(out, "Unable to retrieve endpoint"):
		return ErrNoContact
	case strings.Contains(out, "Unable"), !strings.Contains(out, "Sending NOTIFY"):
		return fmt.Errorf("pbx: pjsip send notify: %s", out)
	}
	return nil
}

// contactURI finds the URIs in the "Contact:" lines of "pjsip show aor":
// "Contact:  dev-17/sip:dev-17@192.0.2.10:5060;ob  1a2b3c4d5e Avail 12.3".
var contactURI = regexp.MustCompile(`(?m)^\s*Contact:\s+[a-z0-9-]+/(sips?:\S+)`)

// ContactHosts returns the hosts of an endpoint's registered contacts, as
// Asterisk sees them: with rewrite_contact on, which NeoPBX sets for
// devices, the address the phone's registration came from. None when the
// endpoint has no contact. The endpoint's aor has the endpoint's name
// (decision P8).
func (s *Service) ContactHosts(ctx context.Context, endpoint string) ([]string, error) {
	if s == nil || s.o.Control == nil {
		return nil, fmt.Errorf("pbx: no control socket to read contacts with: %w", ErrNotRunning)
	}
	if !notifyName.MatchString(endpoint) {
		return nil, fmt.Errorf("pbx: %q is not an endpoint NeoPBX writes", endpoint)
	}
	out, err := s.o.Control.Command(ctx, "pjsip show aor "+endpoint)
	if err != nil {
		return nil, err
	}
	return ParseContactHosts(out), nil
}

// ParseContactHosts reads the hosts of the contacts in the output of
// Asterisk's "pjsip show aor", each once, in their order.
func ParseContactHosts(out string) []string {
	var hosts []string
	for _, m := range contactURI.FindAllStringSubmatch(out, -1) {
		if h := uriHost(m[1]); h != "" && !slices.Contains(hosts, h) {
			hosts = append(hosts, h)
		}
	}
	return hosts
}

// uriHost is the host of a SIP URI: sip:user@host:port;params, with an
// IPv6 host in brackets.
func uriHost(uri string) string {
	rest := uri[strings.IndexByte(uri, ':')+1:]
	if at := strings.LastIndexByte(rest, '@'); at >= 0 {
		rest = rest[at+1:]
	}
	if strings.HasPrefix(rest, "[") {
		if end := strings.IndexByte(rest, ']'); end > 0 {
			return rest[1:end]
		}
		return ""
	}
	if end := strings.IndexAny(rest, ":;>?"); end >= 0 {
		rest = rest[:end]
	}
	return rest
}
