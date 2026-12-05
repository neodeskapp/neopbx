package provisioning

import (
	"crypto/tls"
	"net/http"
	"strings"
	"time"
)

// PhoneOnly lets the phone-facing paths through to next and answers
// everything else 404, for the listeners that serve desk phones only:
// nothing of the console or the API is reachable there.
func PhoneOnly(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if (r.Method != http.MethodGet && r.Method != http.MethodHead) || !strings.HasPrefix(r.URL.Path, URLPrefix) || strings.Contains(r.URL.Path, "..") {
			w.Header().Set("Content-Type", "text/plain; charset=utf-8")
			w.Header().Set("X-Content-Type-Options", "nosniff")
			w.WriteHeader(http.StatusNotFound)
			_, _ = w.Write([]byte(refusal))
			return
		}
		next.ServeHTTP(w, r)
	})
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
