package pbx

import (
	"context"
	"errors"
	"fmt"
	"regexp"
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
