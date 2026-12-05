package certs

import (
	"bytes"
	"crypto/x509"
	"encoding/pem"
	"strings"
	"testing"
	"time"
)

const host = "pbx.example.com"

func problemCode(err error) string {
	if p := AsProblem(err); p != nil {
		return p.Code
	}
	if err != nil {
		return "other: " + err.Error()
	}
	return ""
}

// A chain given in any order comes out leaf first, then each issuer.
func TestParsePutsTheChainInOrder(t *testing.T) {
	ca := newTestCA(t)
	leaf, inter, root, key := ca.leaf(t, []string{host}, leafOpts{})
	b, err := Parse(cat(root, leaf, inter), key)
	if err != nil {
		t.Fatal(err)
	}
	if !bytes.Equal(b.CertPEM, cat(leaf, inter, root)) {
		t.Errorf("chain order:\n%s", b.CertPEM)
	}
	if b.Info.ChainLength != 3 || len(b.TLS.Certificate) != 3 {
		t.Errorf("chain length %d, %d", b.Info.ChainLength, len(b.TLS.Certificate))
	}
	if b.Info.Names[0] != host || b.Info.SelfSigned || b.Info.KeyType != "ECDSA P-256" {
		t.Errorf("info %+v", b.Info)
	}
	if !strings.Contains(b.Info.Issuer, "Fernhill Test Intermediate") {
		t.Errorf("issuer %q", b.Info.Issuer)
	}
	// The key comes out as PKCS #8 whatever went in.
	if blk, _ := pem.Decode(b.KeyPEM); blk == nil || blk.Type != "PRIVATE KEY" {
		t.Errorf("key block %v", blk)
	}
}

// One file with the key and the chain reads like two files, and so do
// keys in PKCS #1 and SEC 1.
func TestParseTakesOneFileAndEveryKeyForm(t *testing.T) {
	ca := newTestCA(t)
	leaf, inter, _, key := ca.leaf(t, []string{host}, leafOpts{})
	both := cat(key, leaf, inter)
	if _, err := Parse(both, both); err != nil {
		t.Errorf("one file: %v", err)
	}
	ec := mustKey(t)
	leaf, _, _, _ = ca.leaf(t, []string{host}, leafOpts{key: ec})
	der, _ := x509.MarshalECPrivateKey(ec)
	if _, err := Parse(leaf, pemOf("EC PRIVATE KEY", der)); err != nil {
		t.Errorf("SEC 1: %v", err)
	}
	rk := rsaKey(t, 2048)
	leaf, _, _, _ = ca.leaf(t, []string{host}, leafOpts{key: rk})
	if b, err := Parse(leaf, pemOf("RSA PRIVATE KEY", x509.MarshalPKCS1PrivateKey(rk))); err != nil {
		t.Errorf("PKCS #1: %v", err)
	} else if b.Info.KeyType != "RSA 2048" {
		t.Errorf("key type %q", b.Info.KeyType)
	}
}

func TestParseRefuses(t *testing.T) {
	ca := newTestCA(t)
	other := newTestCA(t)
	leaf, inter, _, key := ca.leaf(t, []string{host}, leafOpts{})
	_, _, _, otherKey := ca.leaf(t, []string{host}, leafOpts{})
	_, otherInter, _, _ := other.leaf(t, []string{host}, leafOpts{})
	weak := rsaKey(t, 1024)
	weakLeaf, _, _, _ := ca.leaf(t, []string{host}, leafOpts{key: weak})
	clientKey := mustKey(t)
	clientLeaf, _, _, _ := ca.leaf(t, []string{host}, leafOpts{key: clientKey, extUsage: []x509.ExtKeyUsage{x509.ExtKeyUsageClientAuth}})
	caKey := mustKey(t)
	caLeaf, _, _, _ := ca.leaf(t, []string{host}, leafOpts{key: caKey, isCA: true})
	encrypted := []byte("-----BEGIN ENCRYPTED PRIVATE KEY-----\nAAAA\n-----END ENCRYPTED PRIVATE KEY-----\n")
	pk := func(k any) []byte {
		d, err := x509.MarshalPKCS8PrivateKey(k)
		if err != nil {
			t.Fatal(err)
		}
		return pemOf("PRIVATE KEY", d)
	}
	cases := []struct {
		name      string
		cert, key []byte
		want      string
	}{
		{"no certificate", key, key, ProblemNoCertificate},
		{"no key", leaf, leaf, ProblemNoKey},
		{"the key of another certificate", leaf, otherKey, ProblemKeyMismatch},
		{"a certificate outside the chain", cat(leaf, inter, otherInter), key, ProblemChain},
		{"RSA 1024", weakLeaf, pk(weak), ProblemKeyType},
		{"a client certificate", clientLeaf, pk(clientKey), ProblemNotForServers},
		{"a CA certificate", caLeaf, pk(caKey), ProblemCACertificate},
		{"an encrypted key", leaf, encrypted, ProblemUnreadable},
		{"two keys", leaf, cat(key, otherKey), ProblemSeveralKeys},
		{"garbage", []byte("-----BEGIN CERTIFICATE-----\nAAAA\n-----END CERTIFICATE-----\n"), key, ProblemUnreadable},
		{"too large", bytes.Repeat([]byte("a"), maxBundleBytes+1), key, ProblemTooLarge},
	}
	for _, c := range cases {
		_, err := Parse(c.cert, c.key)
		if got := problemCode(err); got != c.want {
			t.Errorf("%s: %q, want %q", c.name, got, c.want)
		}
		// No detail ever holds key material.
		if err != nil && strings.Contains(err.Error(), "PRIVATE KEY") {
			t.Errorf("%s: the error names the key: %v", c.name, err)
		}
	}
}

func TestCheckTimeAndNames(t *testing.T) {
	ca := newTestCA(t)
	now := time.Now()
	mk := func(names []string, o leafOpts) *Bundle {
		leaf, inter, _, key := ca.leaf(t, names, o)
		b, err := Parse(cat(leaf, inter), key)
		if err != nil {
			t.Fatal(err)
		}
		return b
	}
	valid := mk([]string{host}, leafOpts{})
	expired := mk([]string{host}, leafOpts{notBefore: now.Add(-48 * time.Hour), notAfter: now.Add(-time.Hour)})
	future := mk([]string{host}, leafOpts{notBefore: now.Add(time.Hour), notAfter: now.Add(48 * time.Hour)})
	wildcard := mk([]string{"*.example.com"}, leafOpts{})
	for _, c := range []struct {
		name string
		b    *Bundle
		host string
		want string
	}{
		{"valid", valid, host, ""},
		{"no host to check", valid, "", ""},
		{"another name", valid, "pbx.example.net", ProblemName},
		{"expired", expired, host, ProblemExpired},
		{"not yet valid", future, host, ProblemNotYetValid},
		{"wildcard", wildcard, host, ""},
		{"wildcard one level only", wildcard, "a.pbx.example.com", ProblemName},
	} {
		if got := problemCode(Check(c.b, now, c.host)); got != c.want {
			t.Errorf("%s: %q, want %q", c.name, got, c.want)
		}
	}
}

func TestSelfSignedNamesTheHostAndLocalhost(t *testing.T) {
	now := time.Now()
	b, err := SelfSigned(host, now)
	if err != nil {
		t.Fatal(err)
	}
	if !b.Info.SelfSigned || b.Info.Names[0] != host || !b.Covers("localhost") || !b.Covers("127.0.0.1") {
		t.Errorf("info %+v", b.Info)
	}
	if d := b.Info.NotAfter.Sub(now); d < 364*24*time.Hour || d > 366*24*time.Hour {
		t.Errorf("valid for %s", d)
	}
	if err := Check(b, now, host); err != nil {
		t.Error(err)
	}
}

func TestSettingsChecks(t *testing.T) {
	for in, want := range map[string]string{"letsencrypt": LetsEncryptURL, "": LetsEncryptURL,
		"letsencrypt-staging": LetsEncryptStagingURL, "https://acme.example.com/dir": "https://acme.example.com/dir"} {
		if got, err := DirectoryURL(in); err != nil || got != want {
			t.Errorf("DirectoryURL(%q) = %q, %v", in, got, err)
		}
	}
	for _, bad := range []string{"http://acme.example.com/dir", "acme.example.com", "https://user@acme.example.com/"} {
		if _, err := DirectoryURL(bad); err == nil {
			t.Errorf("DirectoryURL(%q) took it", bad)
		}
	}
	for in, want := range map[string]string{"PBX.Example.com.": "pbx.example.com", "192.0.2.10": "192.0.2.10", "": ""} {
		if got, err := CheckHost(in); err != nil || got != want {
			t.Errorf("CheckHost(%q) = %q, %v", in, got, err)
		}
	}
	for _, bad := range []string{"-pbx.example.com", "pbx..example.com", "pbx_1.example.com", "pbx.exämple.com", "a/b"} {
		if _, err := CheckHost(bad); err == nil {
			t.Errorf("CheckHost(%q) took it", bad)
		}
	}
}
