package metrics

import (
	"crypto/subtle"
	"net"
	"net/http"
	"strings"
)

// Access is the part of the rule for GET /metrics that needs no account:
// NEOPBX_METRICS_PUBLIC, NEOPBX_METRICS_IP_ALLOWLIST and
// NEOPBX_METRICS_TOKEN. Everyone else needs a sign-in or an API token
// with metrics.view, which the console checks once sign-in exists.
type Access struct {
	Public    bool     // NEOPBX_METRICS_PUBLIC: everyone
	Allowlist []string // NEOPBX_METRICS_IP_ALLOWLIST: IPs and CIDRs
	Token     string   // NEOPBX_METRICS_TOKEN: "Authorization: Bearer <token>" ("" for none)
}

// Allows reports whether a caller at ip (the client address as the
// endpoint trusts it) with request r passes without an account.
func (a Access) Allows(r *http.Request, ip string) bool {
	if a.Public {
		return true
	}
	if len(a.Allowlist) > 0 && InAllowlist(ip, a.Allowlist) {
		return true
	}
	return a.TokenMatches(r)
}

// TokenMatches reports whether r carries NEOPBX_METRICS_TOKEN as its bearer
// token. Without a token set nothing matches.
func (a Access) TokenMatches(r *http.Request) bool {
	if a.Token == "" || r == nil {
		return false
	}
	h := r.Header.Get("Authorization")
	const prefix = "bearer "
	if len(h) <= len(prefix) || !strings.EqualFold(h[:len(prefix)], prefix) {
		return false
	}
	got := strings.TrimSpace(h[len(prefix):])
	return subtle.ConstantTimeCompare([]byte(got), []byte(a.Token)) == 1
}

// InAllowlist reports whether ip matches a literal IP or a CIDR of list.
func InAllowlist(ip string, list []string) bool {
	parsed := net.ParseIP(ip)
	if parsed == nil {
		return false
	}
	for _, entry := range list {
		entry = strings.TrimSpace(entry)
		if entry == "" {
			continue
		}
		if strings.Contains(entry, "/") {
			if _, n, err := net.ParseCIDR(entry); err == nil && n.Contains(parsed) {
				return true
			}
			continue
		}
		if other := net.ParseIP(entry); other != nil && other.Equal(parsed) {
			return true
		}
	}
	return false
}
