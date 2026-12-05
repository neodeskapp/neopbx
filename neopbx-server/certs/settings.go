package certs

import (
	"fmt"
	"net"
	"net/url"
	"strings"
)

// Source is where the certificate in use comes from.
type Source string

// The sources.
const (
	// SourceACME is a certificate from an ACME directory: Let's Encrypt or
	// any RFC 8555 one.
	SourceACME Source = "acme"
	// SourceUploaded is a certificate and key uploaded through the API,
	// the console or "neopbx local cert import".
	SourceUploaded Source = "uploaded"
	// SourceFiles is a certificate and key in files on the server that
	// another tool keeps up to date; the server reads them again when they
	// change.
	SourceFiles Source = "files"
	// SourceSelfSigned is a certificate the server signs itself, for the
	// first contact and for tests.
	SourceSelfSigned Source = "self_signed"
)

// Sources lists every source in the order the console shows them.
var Sources = []Source{SourceACME, SourceUploaded, SourceFiles, SourceSelfSigned}

// Valid reports whether s is one of Sources.
func (s Source) Valid() bool {
	for _, x := range Sources {
		if s == x {
			return true
		}
	}
	return false
}

// The ACME directories with a name.
const (
	DirectoryLetsEncrypt        = "letsencrypt"
	DirectoryLetsEncryptStaging = "letsencrypt-staging"
	LetsEncryptURL              = "https://acme-v02.api.letsencrypt.org/directory"
	LetsEncryptStagingURL       = "https://acme-staging-v02.api.letsencrypt.org/directory"
)

// The challenges NeoPBX answers.
const (
	ChallengeAuto    = "auto"
	ChallengeHTTP01  = "http-01"
	ChallengeTLSALPN = "tls-alpn-01"
)

// DirectoryURL is the URL of an ACME directory setting: a name above or an
// https URL.
func DirectoryURL(v string) (string, error) {
	switch strings.ToLower(strings.TrimSpace(v)) {
	case "", DirectoryLetsEncrypt:
		return LetsEncryptURL, nil
	case DirectoryLetsEncryptStaging:
		return LetsEncryptStagingURL, nil
	}
	u, err := url.Parse(strings.TrimSpace(v))
	if err != nil || u.Scheme != "https" || u.Host == "" || u.User != nil || u.Fragment != "" {
		return "", fmt.Errorf("%q is neither letsencrypt, letsencrypt-staging nor an https:// address", v)
	}
	return u.String(), nil
}

// CheckChallenge checks an ACME challenge setting.
func CheckChallenge(v string) error {
	switch v {
	case ChallengeAuto, ChallengeHTTP01, ChallengeTLSALPN:
		return nil
	}
	return fmt.Errorf("%q is none of auto, http-01 and tls-alpn-01", v)
}

// CheckHost checks a public host name: a DNS name of letters, digits,
// hyphens and dots, or an IP address. It returns the name in lower case.
func CheckHost(v string) (string, error) {
	h := strings.ToLower(strings.TrimSuffix(strings.TrimSpace(v), "."))
	if h == "" {
		return "", nil
	}
	if ip := net.ParseIP(h); ip != nil {
		return ip.String(), nil
	}
	if len(h) > 253 {
		return "", fmt.Errorf("%q is longer than 253 characters", v)
	}
	for _, label := range strings.Split(h, ".") {
		if label == "" || len(label) > 63 || label[0] == '-' || label[len(label)-1] == '-' {
			return "", fmt.Errorf("%q is not a host name", v)
		}
		for _, r := range label {
			if !(r >= 'a' && r <= 'z' || r >= '0' && r <= '9' || r == '-') {
				return "", fmt.Errorf("%q is not a host name: write an international name in its xn-- form", v)
			}
		}
	}
	return h, nil
}

// Settings are the certificate settings of one moment: the saved values,
// else the environment, else the defaults (console/config reads them).
type Settings struct {
	Source Source
	// PublicHost is the name phones and browsers reach the server by. The
	// certificate must hold it; ACME asks for it.
	PublicHost string
	// CertFile and KeyFile are the files of SourceFiles.
	CertFile, KeyFile string
	// WarnDays is how many days before its end the certificate in use
	// raises a warning.
	WarnDays int
	// ACMEDirectory is the directory's URL, ACMEEmail the account's
	// contact (may be empty), ACMEChallenge auto, http-01 or tls-alpn-01.
	ACMEDirectory string
	ACMEEmail     string
	ACMEChallenge string
	// SIPTLS turns on Asterisk's TLS transport with the certificate.
	SIPTLS bool
}
