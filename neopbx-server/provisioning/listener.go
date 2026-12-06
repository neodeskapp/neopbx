package provisioning

import (
	"context"
	"crypto/tls"
	"net/http"
	"strings"
	"time"
)

// directKey marks a request that came in on a listener for desk phones.
type directKey struct{}

// PhoneOnly lets the phone-facing paths through to next and answers
// everything else 404, for the listeners that serve desk phones only:
// nothing of the console or the API is reachable there. Phones reach
// these listeners directly, so RequestOf reads no forwarding header for a
// request that came this way, also when NEOPBX_TRUST_PROXY trusts the
// sender.
func PhoneOnly(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if (r.Method != http.MethodGet && r.Method != http.MethodHead) || !strings.HasPrefix(r.URL.Path, URLPrefix) || strings.Contains(r.URL.Path, "..") {
			w.Header().Set("Content-Type", "text/plain; charset=utf-8")
			w.Header().Set("X-Content-Type-Options", "nosniff")
			w.WriteHeader(http.StatusNotFound)
			_, _ = w.Write([]byte(refusal))
			return
		}
		// The console's pipeline behind this (the address list, the rate
		// limits) reads the client's address from these headers when
		// NEOPBX_TRUST_PROXY trusts the sender; here they are the sender's
		// own claim, so a blocked phone or scanner could name another
		// address.
		for _, h := range forwardingHeaders {
			r.Header.Del(h)
		}
		next.ServeHTTP(w, r.WithContext(context.WithValue(r.Context(), directKey{}, true)))
	})
}

// forwardingHeaders are the headers a proxy names the client and the
// scheme in.
var forwardingHeaders = []string{"Forwarded", "X-Forwarded-For", "X-Real-Ip", "X-Forwarded-Proto", "X-Forwarded-Host"}

// direct reports whether a request came in on a listener for desk phones.
func direct(r *http.Request) bool {
	on, _ := r.Context().Value(directKey{}).(bool)
	return on
}

// PhoneServer is the http.Server of a listener for desk phones: only the
// phone-facing paths, and with base set, TLS that asks for the phone's
// device certificate (TLSConfig). base nil is the plain HTTP listener,
// where the handler serves no file with a secret.
func PhoneServer(handler http.Handler, base *tls.Config) *http.Server {
	srv := &http.Server{
		Handler:           PhoneOnly(handler),
		ReadHeaderTimeout: 10 * time.Second,
		ReadTimeout:       30 * time.Second,
		WriteTimeout:      30 * time.Second,
		IdleTimeout:       time.Minute,
		MaxHeaderBytes:    16 << 10,
	}
	if base != nil {
		srv.TLSConfig = TLSConfig(base)
	}
	return srv
}
