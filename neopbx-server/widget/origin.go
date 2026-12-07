package widget

import (
	"net"
	"net/url"
	"slices"
	"strconv"
	"strings"
)

// NormalizeOrigin reads an origin as a browser sends it in the Origin
// header: a scheme, a host and an optional port, nothing else. https is
// required, except for http on localhost and 127.0.0.1 for trying a page
// out. A wildcard ("*.example.com") is not taken: each site is listed.
// The answer is lower case without a default port.
func NormalizeOrigin(s string) (string, bool) {
	s = strings.TrimSpace(s)
	s = strings.TrimSuffix(s, "/")
	if s == "" || len(s) > 255 || strings.ContainsAny(s, " *\\@?#") {
		return "", false
	}
	u, err := url.Parse(s)
	if err != nil || u.Opaque != "" || u.User != nil || (u.Path != "" && u.Path != "/") || u.RawQuery != "" || u.Fragment != "" {
		return "", false
	}
	scheme := strings.ToLower(u.Scheme)
	host := strings.ToLower(u.Hostname())
	if host == "" {
		return "", false
	}
	port := u.Port()
	local := host == "localhost" || host == "127.0.0.1" || host == "::1"
	switch scheme {
	case "https":
		if port == "443" {
			port = ""
		}
	case "http":
		if !local {
			return "", false
		}
		if port == "80" {
			port = ""
		}
	default:
		return "", false
	}
	if port != "" {
		n, err := strconv.Atoi(port)
		if err != nil || n < 1 || n > 65535 {
			return "", false
		}
	}
	if ip := net.ParseIP(host); ip == nil && !validHostname(host) {
		return "", false
	}
	if strings.Contains(host, ":") {
		host = "[" + host + "]"
	}
	out := scheme + "://" + host
	if port != "" {
		out += ":" + port
	}
	return out, true
}

func validHostname(h string) bool {
	if len(h) > 253 {
		return false
	}
	for _, label := range strings.Split(h, ".") {
		if label == "" || len(label) > 63 || label[0] == '-' || label[len(label)-1] == '-' {
			return false
		}
		for _, r := range label {
			if !(r >= 'a' && r <= 'z' || r >= '0' && r <= '9' || r == '-') {
				return false
			}
		}
	}
	return true
}

// NormalizeOrigins checks and sorts a widget's allowed origins.
func NormalizeOrigins(list []string) ([]string, error) {
	if len(list) > MaxOrigins {
		return nil, ErrOriginInvalid
	}
	out := make([]string, 0, len(list))
	for _, o := range list {
		n, ok := NormalizeOrigin(o)
		if !ok {
			return nil, ErrOriginInvalid
		}
		if !slices.Contains(out, n) {
			out = append(out, n)
		}
	}
	slices.Sort(out)
	return out, nil
}

// AllowsOrigin reports whether a request's Origin header is one of the
// widget's allowed origins. A request without one is refused: a browser
// sends it on every cross-site request the widget makes, and a script
// outside a browser that fakes it gets no further than the limits allow.
func (w *Widget) AllowsOrigin(origin string) bool {
	if origin == "" || origin == "null" {
		return false
	}
	n, ok := NormalizeOrigin(origin)
	if !ok {
		return false
	}
	return slices.Contains(w.AllowedOrigins, n)
}
