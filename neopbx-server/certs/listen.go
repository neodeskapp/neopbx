package certs

import (
	"crypto/tls"
	"net"
	"net/http"
	"strconv"
)

// ServerTLSConfig is the HTTPS listener's configuration: TLS 1.2 and 1.3
// with Go's default cipher suites (AEAD only for TLS 1.2 with forward
// secrecy), the manager's certificate on every handshake, so a new
// certificate takes effect for the next connection while open ones go
// on, and ALPN for HTTP/2, HTTP/1.1 and ACME's TLS-ALPN-01.
func ServerTLSConfig(m *Manager) *tls.Config {
	return &tls.Config{
		MinVersion:     tls.VersionTLS12,
		GetCertificate: m.GetCertificate,
		NextProtos:     []string{"h2", "http/1.1", acmeTLSProto},
		CipherSuites: []uint16{
			tls.TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256,
			tls.TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256,
			tls.TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384,
			tls.TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384,
			tls.TLS_ECDHE_ECDSA_WITH_CHACHA20_POLY1305_SHA256,
			tls.TLS_ECDHE_RSA_WITH_CHACHA20_POLY1305_SHA256,
		},
	}
}

// RedirectHandler sends every request to the same host and path over
// HTTPS on httpsPort: 301 for GET and HEAD, 308 for the rest, so a POST
// stays a POST. A Host that is not a host name or an IP address gets 400.
func RedirectHandler(httpsPort int) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		host := r.Host
		if h, _, err := net.SplitHostPort(host); err == nil {
			host = h
		}
		host, err := CheckHost(host)
		if err != nil || host == "" {
			http.Error(w, "Bad Request", http.StatusBadRequest)
			return
		}
		if ip := net.ParseIP(host); ip != nil && ip.To4() == nil {
			host = "[" + host + "]"
		}
		if httpsPort != 443 {
			host += ":" + strconv.Itoa(httpsPort)
		}
		code := http.StatusPermanentRedirect
		if r.Method == http.MethodGet || r.Method == http.MethodHead {
			code = http.StatusMovedPermanently
		}
		http.Redirect(w, r, "https://"+host+r.URL.RequestURI(), code)
	})
}
