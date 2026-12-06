package security

import (
	"context"
	"strings"
)

// SecurityEvent is one of Asterisk's security events as the manager
// interface reports it (class "security"): its name, the service that
// raised it, the account the request named and the address it came from
// ("IPV4/UDP/203.0.113.7/5060", "IPV6/TCP/2001:db8::7/5060").
type SecurityEvent struct {
	Name          string
	Service       string
	AccountID     string
	RemoteAddress string
}

// sipKinds maps the events of PJSIP to what they count as. FailedACL is a
// request the ACL refused already; ChallengeSent is the first answer to
// every request that needs a password; neither counts.
var sipKinds = map[string]string{
	"InvalidAccountID":        SourceSIPUnknownUser,
	"ChallengeResponseFailed": SourceSIPPassword,
	"InvalidPassword":         SourceSIPPassword,
	"RequestBadFormat":        SourceSIPBadRequest,
	"RequestNotAllowed":       SourceSIPBadRequest,
	"AuthMethodNotAllowed":    SourceSIPBadRequest,
	"UnexpectedAddress":       SourceSIPBadRequest,
	"InvalidTransport":        SourceSIPBadRequest,
}

// RemoteIP is the address of a security event's RemoteAddress, "" when
// it does not read.
func RemoteIP(remote string) string {
	parts := strings.Split(remote, "/")
	if len(parts) < 3 {
		return ""
	}
	if a, ok := ParseIP(parts[2]); ok {
		return a.String()
	}
	return ""
}

// HandleSecurityEvent counts one of Asterisk's security events: a failed
// SIP request counts against its address, a successful authentication
// makes the address known. Events of other services than PJSIP are left
// alone. It reports whether the address was blocked.
func (s *Service) HandleSecurityEvent(ctx context.Context, ev SecurityEvent) bool {
	if !strings.EqualFold(ev.Service, "PJSIP") {
		return false
	}
	ip := RemoteIP(ev.RemoteAddress)
	if ip == "" {
		return false
	}
	if ev.Name == "SuccessfulAuth" {
		s.Succeeded(ip)
		return false
	}
	kind, ok := sipKinds[ev.Name]
	if !ok {
		return false
	}
	return s.Failed(ctx, Attempt{Kind: kind, Address: ip, Username: strings.Trim(ev.AccountID, `"`)})
}

// HandleSignIn counts a sign-in attempt of the console: the address of a
// failed one counts towards a web block, a successful one makes it known.
// address is the address authn counts under, an IPv6 address as its /64.
func (s *Service) HandleSignIn(ctx context.Context, username, address string, ok bool) {
	ip := address
	if i := strings.IndexByte(address, '/'); i >= 0 {
		ip = address[:i]
	}
	if ok {
		s.Succeeded(ip)
		return
	}
	s.Failed(ctx, Attempt{Kind: SourceWebSignIn, Address: ip, Username: username})
}
