package voicemail

import (
	"crypto/hmac"
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"errors"
	"strings"
)

// MaxPINLength is the longest PIN.
const MaxPINLength = 12

// pinPurpose separates the PIN key from every other key made from the
// server secret.
const pinPurpose = "neopbx voicemail pins"

// pinPrefix starts a stored PIN hash.
const pinPrefix = "v1$"

// PINs hashes and checks PINs with a key made from the server secret.
//
// A PIN has few digits, so a slow hash would not keep it safe from
// someone with the database: they would try every PIN. The key does: a
// stored PIN is HMAC-SHA256 under a key only the server knows, over a
// random salt and the PIN, so a copy of the database alone tells nothing.
// It is also fast, so a phone call checks it without holding anything up.
// The lockout after wrong PINs stops trying by phone.
type PINs struct {
	key []byte
}

// NewPINs makes the PIN key of the server's secret.
func NewPINs(serverSecret string) (*PINs, error) {
	if len(serverSecret) < 16 {
		return nil, errors.New("voicemail: the server secret is shorter than 16 characters")
	}
	mac := hmac.New(sha256.New, []byte(serverSecret))
	mac.Write([]byte(pinPurpose))
	return &PINs{key: mac.Sum(nil)}, nil
}

func (p *PINs) mac(salt []byte, pin string) []byte {
	m := hmac.New(sha256.New, p.key)
	m.Write(salt)
	m.Write([]byte{0})
	m.Write([]byte(pin))
	return m.Sum(nil)
}

// Hash returns the stored form of a PIN.
func (p *PINs) Hash(pin string) (string, error) {
	salt := make([]byte, 16)
	if _, err := rand.Read(salt); err != nil {
		return "", err
	}
	enc := base64.RawStdEncoding
	return pinPrefix + enc.EncodeToString(salt) + "$" + enc.EncodeToString(p.mac(salt, pin)), nil
}

// Match reports whether pin is the PIN stored as hash. An empty or
// broken hash matches nothing.
func (p *PINs) Match(hash, pin string) bool {
	rest, ok := strings.CutPrefix(hash, pinPrefix)
	if !ok {
		return false
	}
	s, m, ok := strings.Cut(rest, "$")
	if !ok {
		return false
	}
	enc := base64.RawStdEncoding
	salt, err1 := enc.DecodeString(s)
	want, err2 := enc.DecodeString(m)
	if err1 != nil || err2 != nil || len(salt) == 0 {
		return false
	}
	return hmac.Equal(want, p.mac(salt, pin))
}

// CheckPIN applies the PIN rules: digits only, minLength to MaxPINLength
// of them, and nothing trivial: not one digit repeated, not a run up or
// down (1234, 9876, also 7890 wrapping round), not a short pattern
// repeated (1212, 123123), not the box's own number or its reverse.
func CheckPIN(pin string, minLength int, boxNumber string) error {
	if len(pin) < minLength || len(pin) > MaxPINLength {
		return ErrPINLength
	}
	for _, r := range pin {
		if r < '0' || r > '9' {
			return ErrPINDigits
		}
	}
	if trivialPIN(pin) {
		return ErrPINTrivial
	}
	if boxNumber != "" && (pin == boxNumber || pin == reverse(boxNumber) || strings.Contains(pin, boxNumber) && len(boxNumber) >= 3) {
		return ErrPINTrivial
	}
	return nil
}

func trivialPIN(pin string) bool {
	n := len(pin)
	up, down := true, true
	for i := 1; i < n; i++ {
		d := (int(pin[i]) - int(pin[i-1]) + 10) % 10
		if d != 1 {
			up = false
		}
		if d != 9 {
			down = false
		}
	}
	if up || down {
		return true
	}
	// One digit repeated is a pattern of length 1.
	for size := 1; size <= n/2; size++ {
		if n%size != 0 {
			continue
		}
		if strings.Repeat(pin[:size], n/size) == pin {
			return true
		}
	}
	return false
}

func reverse(s string) string {
	b := []byte(s)
	for i, j := 0, len(b)-1; i < j; i, j = i+1, j-1 {
		b[i], b[j] = b[j], b[i]
	}
	return string(b)
}
