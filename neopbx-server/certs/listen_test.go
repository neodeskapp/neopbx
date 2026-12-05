package certs

import (
	"context"
	"crypto/tls"
	"errors"
	"fmt"
	"io"
	"net"
	"net/http"
	"net/http/httptest"
	"sync"
	"sync/atomic"
	"testing"
	"time"
)

// serveTLS runs an HTTPS server with the manager's configuration on the
// loopback address and returns its address.
func serveTLS(t *testing.T, m *Manager, h http.Handler, state ...func(net.Conn, http.ConnState)) (string, *http.Server) {
	t.Helper()
	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	srv := &http.Server{Handler: h, TLSConfig: ServerTLSConfig(m)}
	if len(state) > 0 {
		srv.ConnState = state[0]
	}
	go func() { _ = srv.ServeTLS(ln, "", "") }()
	t.Cleanup(func() { _ = srv.Close() })
	return ln.Addr().String(), srv
}

func fingerprintOfConn(cs tls.ConnectionState) string {
	return infoOf(cs.PeerCertificates[0], 1).Fingerprint
}

// The HTTPS listener speaks TLS 1.2 and 1.3 and refuses 1.0 and 1.1.
func TestHTTPSRefusesTLSBelow12(t *testing.T) {
	f := newFixture(t, func(s *Settings) { s.PublicHost = host })
	addr, _ := serveTLS(t, f.m, http.NotFoundHandler())
	for _, c := range []struct {
		version uint16
		ok      bool
	}{{tls.VersionTLS10, false}, {tls.VersionTLS11, false}, {tls.VersionTLS12, true}, {tls.VersionTLS13, true}} {
		conn, err := tls.Dial("tcp", addr, &tls.Config{InsecureSkipVerify: true, MinVersion: c.version, MaxVersion: c.version, ServerName: host})
		if (err == nil) != c.ok {
			t.Errorf("TLS %x: err %v, want ok %v", c.version, err, c.ok)
		}
		if err == nil {
			conn.Close()
		}
	}
}

// A new certificate takes effect for the next handshake while requests
// keep running: no request fails, a connection opened before the change
// goes on, and a new one sees the new certificate.
func TestHotReloadUnderLoad(t *testing.T) {
	f := newFixture(t, func(s *Settings) { s.PublicHost = host })
	f.upload(t, []string{host}, leafOpts{})
	f.use(SourceUploaded)
	var opened atomic.Int64
	addr, _ := serveTLS(t, f.m, http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		_, _ = io.WriteString(w, "ok")
	}), func(_ net.Conn, s http.ConnState) {
		if s == http.StateNew {
			opened.Add(1)
		}
	})
	trust := &tls.Config{RootCAs: f.ca.pool, ServerName: host}

	// One connection held open across every change.
	held := &http.Client{Transport: &http.Transport{TLSClientConfig: trust.Clone(), MaxConnsPerHost: 1}}
	get := func(c *http.Client) error {
		res, err := c.Get("https://" + addr + "/")
		if err != nil {
			return err
		}
		defer res.Body.Close()
		b, err := io.ReadAll(res.Body)
		if err != nil || string(b) != "ok" {
			return fmt.Errorf("answer %q, %v", b, err)
		}
		return nil
	}
	if err := get(held); err != nil {
		t.Fatal(err)
	}
	before := opened.Load()

	ctx, stop := context.WithCancel(context.Background())
	var wg sync.WaitGroup
	var requests, failures atomic.Int64
	var firstErr atomic.Value
	for i := range 16 {
		wg.Add(1)
		go func() {
			defer wg.Done()
			tr := &http.Transport{TLSClientConfig: trust.Clone()}
			if i%2 == 0 {
				tr.DisableKeepAlives = true // a new handshake every time
			}
			c := &http.Client{Transport: tr, Timeout: 5 * time.Second}
			for ctx.Err() == nil {
				requests.Add(1)
				if err := get(c); err != nil {
					failures.Add(1)
					firstErr.CompareAndSwap(nil, err)
				}
			}
		}()
	}
	var last Info
	for range 20 {
		last = f.upload(t, []string{host}, leafOpts{})
		time.Sleep(10 * time.Millisecond)
	}
	stop()
	wg.Wait()
	if failures.Load() > 0 {
		t.Fatalf("%d of %d requests failed, first: %v", failures.Load(), requests.Load(), firstErr.Load())
	}
	if requests.Load() < 100 {
		t.Errorf("only %d requests ran", requests.Load())
	}
	// The held connection is still the first one.
	opened.Store(before)
	if err := get(held); err != nil || opened.Load() != before {
		t.Errorf("the held connection: %v, %d new connections", err, opened.Load()-before)
	}
	conn, err := tls.Dial("tcp", addr, trust)
	if err != nil {
		t.Fatal(err)
	}
	defer conn.Close()
	if got := fingerprintOfConn(conn.ConnectionState()); got != last.Fingerprint {
		t.Errorf("a new connection gets %s, want the last upload %s", got, last.Fingerprint)
	}
}

func TestRedirectToHTTPS(t *testing.T) {
	for _, c := range []struct {
		method, host, target string
		port, code           int
		location             string
	}{
		{"GET", "pbx.example.com", "/users?tab=2", 443, 301, "https://pbx.example.com/users?tab=2"},
		{"GET", "pbx.example.com:80", "/", 8443, 301, "https://pbx.example.com:8443/"},
		{"POST", "pbx.example.com", "/api/x", 443, 308, "https://pbx.example.com/api/x"},
		{"GET", "[2001:db8::1]:80", "/", 443, 301, "https://[2001:db8::1]/"},
		{"GET", "evil.example.com/@x", "/", 443, 400, ""},
		{"GET", "", "/", 443, 400, ""},
	} {
		r := httptest.NewRequest(c.method, c.target, nil)
		r.Host = c.host
		w := httptest.NewRecorder()
		RedirectHandler(c.port).ServeHTTP(w, r)
		if w.Code != c.code || w.Header().Get("Location") != c.location {
			t.Errorf("%s %s%s: %d %q", c.method, c.host, c.target, w.Code, w.Header().Get("Location"))
		}
	}
}

// The HTTP listener answers a challenge only while an order waits for it.
func TestChallengeHandler(t *testing.T) {
	f := newFixture(t, nil)
	next := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) { w.WriteHeader(299) })
	h := f.m.ChallengeHandler(next)
	get := func(path string) *httptest.ResponseRecorder {
		w := httptest.NewRecorder()
		h.ServeHTTP(w, httptest.NewRequest("GET", path, nil))
		return w
	}
	if w := get(HTTPChallengePrefix + "tok"); w.Code != 404 {
		t.Errorf("no order: %d", w.Code)
	}
	f.m.challengeMu.Lock()
	f.m.httpTokens["tok"] = "tok.thumb"
	f.m.challengeMu.Unlock()
	if w := get(HTTPChallengePrefix + "tok"); w.Code != 200 || w.Body.String() != "tok.thumb" {
		t.Errorf("challenge: %d %q", w.Code, w.Body.String())
	}
	if w := get("/other"); w.Code != 299 {
		t.Errorf("other path: %d", w.Code)
	}
}

// A TLS-ALPN-01 handshake gets the challenge certificate, an ordinary
// one the certificate in use.
func TestTLSALPNChallengeCertificate(t *testing.T) {
	f := newFixture(t, func(s *Settings) { s.PublicHost = host })
	chal, err := SelfSigned(host, time.Now())
	if err != nil {
		t.Fatal(err)
	}
	f.m.challengeMu.Lock()
	f.m.alpnCerts[host] = &chal.TLS
	f.m.challengeMu.Unlock()
	addr, _ := serveTLS(t, f.m, http.NotFoundHandler())
	conn, err := tls.Dial("tcp", addr, &tls.Config{InsecureSkipVerify: true, ServerName: host, NextProtos: []string{acmeTLSProto}})
	if err != nil {
		t.Fatal(err)
	}
	cs := conn.ConnectionState()
	conn.Close()
	if cs.NegotiatedProtocol != acmeTLSProto || fingerprintOfConn(cs) != chal.Info.Fingerprint {
		t.Errorf("ALPN %q", cs.NegotiatedProtocol)
	}
	conn, err = tls.Dial("tcp", addr, &tls.Config{InsecureSkipVerify: true, ServerName: host})
	if err != nil {
		t.Fatal(err)
	}
	defer conn.Close()
	active, _ := f.m.Active()
	if fingerprintOfConn(conn.ConnectionState()) != active.Info.Fingerprint {
		t.Error("an ordinary handshake got the challenge certificate")
	}
	// A challenge for a name without one fails the handshake.
	_, err = tls.Dial("tcp", addr, &tls.Config{InsecureSkipVerify: true, ServerName: "other.example.com", NextProtos: []string{acmeTLSProto}})
	var alert tls.AlertError
	if err == nil || (!errors.As(err, &alert) && err.Error() == "") {
		t.Errorf("no challenge: %v", err)
	}
}
