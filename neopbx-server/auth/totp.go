package auth

import (
	"crypto/aes"
	"crypto/cipher"
	"crypto/hmac"
	"crypto/rand"
	"crypto/sha1"
	"crypto/sha256"
	"crypto/subtle"
	"encoding/base32"
	"encoding/base64"
	"encoding/binary"
	"errors"
	"fmt"
	"net/url"
	"strings"
	"time"
)

// The second-factor methods. An account's second_factor column holds one
// of them, or "" for none. TOTP is the first; console/authn's Factor
// interface is where passkeys join as the next.
const (
	MethodTOTP = "totp"
	// MethodPasskey is an account whose only second factor is passkeys.
	MethodPasskey = "passkey"
)

// TOTP parameters (RFC 6238): 30 second steps, 6 digits, SHA-1, and one
// step of clock drift each way.
const (
	TOTPPeriod = 30
	TOTPDigits = 6
	totpWindow = 1
)

var b32 = base32.StdEncoding.WithPadding(base32.NoPadding)

// NewTOTPSecret is a new secret of 20 random bytes in base32.
func NewTOTPSecret() (string, error) {
	raw := make([]byte, 20)
	if _, err := rand.Read(raw); err != nil {
		return "", err
	}
	return b32.EncodeToString(raw), nil
}

// TOTPCode is the code of the secret for the step that holds t.
func TOTPCode(secret string, t time.Time) (string, error) {
	return totpAt(secret, uint64(t.Unix())/TOTPPeriod)
}

func totpAt(secret string, step uint64) (string, error) {
	key, err := b32.DecodeString(strings.ToUpper(strings.TrimSpace(secret)))
	if err != nil {
		return "", fmt.Errorf("auth: read the TOTP secret: %w", err)
	}
	var buf [8]byte
	binary.BigEndian.PutUint64(buf[:], step)
	mac := hmac.New(sha1.New, key)
	mac.Write(buf[:])
	sum := mac.Sum(nil)
	offset := sum[len(sum)-1] & 0x0f
	code := binary.BigEndian.Uint32(sum[offset:offset+4]) & 0x7fffffff
	return fmt.Sprintf("%06d", code%1_000_000), nil
}

// CheckTOTP reports whether code fits the secret at now, one step either
// way, and which step it fits. A code of a step at or before lastStep was
// used already and never fits, so a code cannot be used twice. Every step
// is compared, in the same time whether it fits or not.
func CheckTOTP(secret, code string, now time.Time, lastStep int64) (step int64, ok bool) {
	code = strings.ReplaceAll(strings.TrimSpace(code), " ", "")
	if len(code) != TOTPDigits {
		return 0, false
	}
	current := int64(now.Unix()) / TOTPPeriod
	found := int64(0)
	for i := -totpWindow; i <= totpWindow; i++ {
		s := current + int64(i)
		want, err := totpAt(secret, uint64(s))
		if err != nil {
			return 0, false
		}
		if subtle.ConstantTimeCompare([]byte(want), []byte(code)) == 1 && s > lastStep && found == 0 {
			found = s
		}
	}
	return found, found != 0
}

// TOTPURI is the otpauth:// address an authenticator app reads from a QR
// code.
func TOTPURI(secret, issuer, account string) string {
	return fmt.Sprintf("otpauth://totp/%s:%s?secret=%s&issuer=%s&algorithm=SHA1&digits=%d&period=%d",
		url.PathEscape(issuer), url.PathEscape(account), secret, url.QueryEscape(issuer), TOTPDigits, TOTPPeriod)
}

// Sealer seals second-factor secrets for the store with AES-256-GCM under
// a key made from the server's secret, so a copy of the database alone
// does not hold them.
type Sealer struct {
	aead cipher.AEAD
}

// sealPrefix starts a sealed value.
const sealPrefix = "v1:"

// NewSealer makes the sealer of the server's secret for second-factor
// secrets.
func NewSealer(serverSecret string) (*Sealer, error) {
	return NewSealerFor(serverSecret, "neopbx second factor secrets")
}

// NewSealerFor makes a sealer of the server's secret with a key of its
// own for purpose, so values sealed for one purpose do not open for
// another. Calling uses it for SIP passwords.
func NewSealerFor(serverSecret, purpose string) (*Sealer, error) {
	if len(serverSecret) < 16 {
		return nil, errors.New("auth: the server secret is shorter than 16 characters")
	}
	mac := hmac.New(sha256.New, []byte(serverSecret))
	mac.Write([]byte(purpose))
	block, err := aes.NewCipher(mac.Sum(nil))
	if err != nil {
		return nil, err
	}
	aead, err := cipher.NewGCM(block)
	if err != nil {
		return nil, err
	}
	return &Sealer{aead: aead}, nil
}

// Seal returns the sealed form of plain.
func (s *Sealer) Seal(plain string) (string, error) {
	nonce := make([]byte, s.aead.NonceSize())
	if _, err := rand.Read(nonce); err != nil {
		return "", err
	}
	out := s.aead.Seal(nonce, nonce, []byte(plain), nil)
	return sealPrefix + base64.RawStdEncoding.EncodeToString(out), nil
}

// ErrUnseal is the error for a sealed value that does not open: damaged,
// or sealed under another server secret.
var ErrUnseal = errors.New("auth: the second-factor secret does not open with this server's secret")

// Open returns the plain form of a sealed value.
func (s *Sealer) Open(sealed string) (string, error) {
	rest, ok := strings.CutPrefix(sealed, sealPrefix)
	if !ok {
		return "", ErrUnseal
	}
	raw, err := base64.RawStdEncoding.DecodeString(rest)
	if err != nil || len(raw) < s.aead.NonceSize() {
		return "", ErrUnseal
	}
	plain, err := s.aead.Open(nil, raw[:s.aead.NonceSize()], raw[s.aead.NonceSize():], nil)
	if err != nil {
		return "", ErrUnseal
	}
	return string(plain), nil
}
