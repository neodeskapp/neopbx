package ws

import (
	"net/http"
	"strings"
)

// OriginPolicy decides which pages may open a socket. A browser sends
// Origin on every upgrade and cookies with it, so a page of another site
// could otherwise use a signed-in person's session.
type OriginPolicy struct {
	// Allowed are origins accepted besides the request's own host
	// (NEOPBX_WS_ALLOWED_ORIGINS), compared exactly.
	Allowed []string
	// Host is the request's host as the client asked for it, counting a
	// trusted proxy's X-Forwarded-Host. nil: r.Host.
	Host func(r *http.Request) string
}

// Allow reports whether an upgrade may go on, and when not, why:
//
//	no Origin (an app, not a browser page)   yes
//	Origin http://<host> or https://<host>   yes
//	Origin in Allowed                        yes
//	any other Origin                         no
func (p OriginPolicy) Allow(r *http.Request) (bool, string) {
	origin := r.Header.Get("Origin")
	if origin == "" {
		return true, ""
	}
	host := r.Host
	if p.Host != nil {
		host = p.Host(r)
	}
	if host != "" && (strings.EqualFold(origin, "http://"+host) || strings.EqualFold(origin, "https://"+host)) {
		return true, ""
	}
	for _, allowed := range p.Allowed {
		if origin == strings.TrimRight(allowed, "/") {
			return true, ""
		}
	}
	return false, "origin " + origin + " is not allowed"
}
