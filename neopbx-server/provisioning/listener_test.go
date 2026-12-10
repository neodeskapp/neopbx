package provisioning

import (
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/tls"
	"crypto/x509"
	"crypto/x509/pkix"
	"math/big"
	"net"
	"net/http"
	"testing"
	"time"
)

// tlsRefused lists the fetch log's tls_refused lines.
func tlsRefused(t *testing.T, s Store) []Fetch {
	t.Helper()
	all, _, err := s.Fetches(context.Background(), FetchFilter{AllDepartments: true}, 100, 0)
	if err != nil {
		t.Fatal(err)
	}
	var out []Fetch
	for _, f := range all {
		if f.Reason == ReasonTLSRefused {
			out = append(out, f)
		}
	}
	return out
}

// waitLines waits until the fetch log has n tls_refused lines; ConnState
// reports a close after the client is gone.
func waitLines(t *testing.T, s Store, n int) []Fetch {
	t.Helper()
	deadline := time.Now().Add(5 * time.Second)
	for {
		got := tlsRefused(t, s)
		if len(got) >= n || time.Now().After(deadline) {
			return got
		}
		time.Sleep(20 * time.Millisecond)
	}
}

// TestAFailedHandshakeGoesIntoTheFetchLog runs the phones' TLS listener
// (PhoneServer with the service) and lets clients fail their handshake: a
// firmware that speaks TLS 1.1 at most, and a phone that does not trust
// the server's certificate. Each failure is a tls_refused line with the
// address, one a minute per address; a good connection and a port scan
// that sends no client hello leave none.
func TestAFailedHandshakeGoesIntoTheFetchLog(t *testing.T) {
	e := newTestEnv(t)
	ca := newTestCA(t, "Server stand-in CA")
	key, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	tmpl := &x509.Certificate{SerialNumber: big.NewInt(3), Subject: pkix.Name{CommonName: "pbx.example.com"},
		IPAddresses: []net.IP{net.ParseIP("127.0.0.1")}, NotBefore: time.Now().Add(-time.Hour), NotAfter: time.Now().Add(time.Hour),
		ExtKeyUsage: []x509.ExtKeyUsage{x509.ExtKeyUsageServerAuth}, KeyUsage: x509.KeyUsageDigitalSignature}
	der, err := x509.CreateCertificate(rand.Reader, tmpl, ca.cert, &key.PublicKey, ca.key)
	if err != nil {
		t.Fatal(err)
	}
	base := &tls.Config{Certificates: []tls.Certificate{{Certificate: [][]byte{der}, PrivateKey: key}}}
	handler := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		e.svc.ServePhone(w, r, RequestOf(r, "127.0.0.1", true))
	})
	srv := PhoneServer(handler, base, e.svc)
	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	go func() { _ = srv.ServeTLS(ln, "", "") }()
	t.Cleanup(func() { srv.Close() })
	addr := ln.Addr().String()
	dial := func(cfg *tls.Config) error {
		c, err := tls.Dial("tcp", addr, cfg)
		if err == nil {
			c.Close()
		}
		return err
	}

	// A port scan: connected and gone without a client hello
	if c, err := net.Dial("tcp", addr); err == nil {
		c.Close()
	}
	// A good phone: handshake and a request
	good := &http.Client{Transport: &http.Transport{TLSClientConfig: &tls.Config{RootCAs: ca.pool}}}
	resp, err := good.Get("https://" + addr + "/provisioning/mac/y000000000096.cfg")
	if err != nil {
		t.Fatalf("a good phone: %v", err)
	}
	resp.Body.Close()
	good.CloseIdleConnections()
	time.Sleep(200 * time.Millisecond)
	if got := tlsRefused(t, e.store); len(got) != 0 {
		t.Fatalf("a good connection or a port scan was logged: %+v", got)
	}

	// Old firmware: TLS 1.1 at most
	if err := dial(&tls.Config{RootCAs: ca.pool, MinVersion: tls.VersionTLS10, MaxVersion: tls.VersionTLS11}); err == nil {
		t.Fatal("a TLS 1.1 client got through")
	}
	got := waitLines(t, e.store, 1)
	if len(got) != 1 || got[0].Address != "127.0.0.1" || got[0].PhoneID != "" || got[0].Result != "refused" || !got[0].Secure {
		t.Fatalf("the refused handshake: %+v", got)
	}
	// The same address again within the minute: no second line
	if err := dial(&tls.Config{RootCAs: ca.pool, MinVersion: tls.VersionTLS10, MaxVersion: tls.VersionTLS11}); err == nil {
		t.Fatal("a TLS 1.1 client got through")
	}
	time.Sleep(200 * time.Millisecond)
	if got := tlsRefused(t, e.store); len(got) != 1 {
		t.Fatalf("a retry within the minute added a line: %d", len(got))
	}

	// A minute later: a phone that does not trust the server's certificate
	e.clock.Add(time.Minute)
	if err := dial(&tls.Config{RootCAs: x509.NewCertPool()}); err == nil {
		t.Fatal("a client without the CA got through")
	}
	if got := waitLines(t, e.store, 2); len(got) != 2 {
		t.Fatalf("an untrusted certificate was not logged: %+v", got)
	}
}
