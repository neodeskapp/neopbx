package sbc

import (
	"crypto/rand"
	"crypto/sha256"
	"crypto/tls"
	"crypto/x509"
	"encoding/base64"
	"encoding/hex"
	"errors"
	"slices"
	"strings"
)

// codeAlphabet has no letters that look alike (0 and O, 1 and I).
const codeAlphabet = "23456789ABCDEFGHJKLMNPQRSTUVWXYZ"

// CodeLength is the number of characters of a pairing code: 100 bits.
const CodeLength = 20

// NewCode makes a pairing code: 20 characters in groups of four.
func NewCode() string {
	var b [CodeLength]byte
	if _, err := rand.Read(b[:]); err != nil {
		panic(err)
	}
	var sb strings.Builder
	for i, v := range b {
		if i > 0 && i%4 == 0 {
			sb.WriteByte('-')
		}
		// 256 is a multiple of 32, so every character is equally likely.
		sb.WriteByte(codeAlphabet[int(v)%len(codeAlphabet)])
	}
	return sb.String()
}

// NormalizeCode reads a code as a person types it: lower case, spaces and
// hyphens are fine. ok is false for anything that cannot be a code.
func NormalizeCode(s string) (string, bool) {
	var sb strings.Builder
	for _, r := range strings.ToUpper(s) {
		switch {
		case r == '-' || r == ' ':
			continue
		case strings.ContainsRune(codeAlphabet, r):
			sb.WriteRune(r)
		default:
			return "", false
		}
	}
	if sb.Len() != CodeLength {
		return "", false
	}
	return sb.String(), true
}

// NewSecret makes a gateway's secret: 32 random bytes, base64url.
func NewSecret() string {
	var b [32]byte
	if _, err := rand.Read(b[:]); err != nil {
		panic(err)
	}
	return base64.RawURLEncoding.EncodeToString(b[:])
}

// PinOf is the pin of a certificate: the SHA-256 of its public key, in hex.
// A renewal with the same key keeps the pin.
func PinOf(cert *x509.Certificate) string {
	sum := sha256.Sum256(cert.RawSubjectPublicKeyInfo)
	return hex.EncodeToString(sum[:])
}

// NormalizePin reads "sha256:<hex>" or plain hex.
func NormalizePin(s string) (string, bool) {
	s = strings.ToLower(strings.TrimSpace(strings.TrimPrefix(strings.TrimSpace(s), "sha256:")))
	if b, err := hex.DecodeString(s); err != nil || len(b) != sha256.Size {
		return "", false
	}
	return s, true
}

// ErrUntrusted is a server certificate that neither the system's roots
// nor a pin vouch for.
var ErrUntrusted = errors.New("sbc: the server's certificate is not trusted and matches no pin")

// ClientTLS is the gateway's TLS configuration toward the server: the
// certificate must chain to the system's roots (or roots, when given) and
// name the server, or its public key must match one of the pins.
func ClientTLS(serverName string, roots *x509.CertPool, pins func() []string) *tls.Config {
	return &tls.Config{
		ServerName: serverName,
		MinVersion: tls.VersionTLS12,
		// The check below replaces the standard one, so that a pinned
		// certificate passes without a trusted chain.
		InsecureSkipVerify: true, //nolint:gosec // VerifyConnection checks the chain or the pin
		VerifyConnection: func(cs tls.ConnectionState) error {
			return verifyServer(cs, serverName, roots, pins)
		},
	}
}

func verifyServer(cs tls.ConnectionState, serverName string, roots *x509.CertPool, pins func() []string) error {
	if len(cs.PeerCertificates) == 0 {
		return ErrUntrusted
	}
	leaf := cs.PeerCertificates[0]
	if pins != nil && slices.Contains(pins(), PinOf(leaf)) {
		return nil
	}
	inter := x509.NewCertPool()
	for _, c := range cs.PeerCertificates[1:] {
		inter.AddCert(c)
	}
	if _, err := leaf.Verify(x509.VerifyOptions{DNSName: serverName, Roots: roots, Intermediates: inter}); err != nil {
		return errors.Join(ErrUntrusted, err)
	}
	return nil
}
