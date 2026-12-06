// Package pinhash keeps the PINs people dial on a phone: conference room
// PINs and the hot desking PIN. A PIN is stored as an HMAC-SHA256 of the
// PIN and what it belongs to, under a key made from the server secret
// (NEOPBX_SECRET or the secret file, never the database), so the store
// alone does not give the PINs away. The check is quick, because the call
// engine makes it while a caller waits.
//
// PINs never go into logs, audit entries, answers or the journal.
package pinhash

import (
	"crypto/hmac"
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"strings"
)

// Purpose is what the key is made for, so it differs from every other key
// made from the server secret.
const Purpose = "neopbx dialled pins"

// The length of a PIN in digits.
const (
	MinLength = 4
	MaxLength = 12
)

// The refusals of Check.
var (
	ErrInvalid = errors.New("pinhash: a PIN is 4 to 12 digits")
	ErrSimple  = errors.New("pinhash: the PIN is too simple")
)

// Hasher makes and checks the stored form of PINs.
type Hasher struct{ key []byte }

// New makes a hasher from the server secret.
func New(serverSecret string) (*Hasher, error) {
	if len(serverSecret) < 16 {
		return nil, errors.New("pinhash: the server secret is shorter than 16 characters")
	}
	mac := hmac.New(sha256.New, []byte(serverSecret))
	mac.Write([]byte(Purpose))
	return &Hasher{key: mac.Sum(nil)}, nil
}

// Hash returns the stored form of pin for scope (such as "room:12" or
// "hotdesk:7"), so the same PIN in two places has two forms.
func (h *Hasher) Hash(scope, pin string) string {
	mac := hmac.New(sha256.New, h.key)
	mac.Write([]byte(scope))
	mac.Write([]byte{0})
	mac.Write([]byte(pin))
	return "h1:" + hex.EncodeToString(mac.Sum(nil))
}

// Match reports whether pin is the PIN stored as stored for scope. An
// empty stored form matches nothing.
func (h *Hasher) Match(scope, pin, stored string) bool {
	if stored == "" || h == nil {
		return false
	}
	return hmac.Equal([]byte(h.Hash(scope, pin)), []byte(stored))
}

// Check refuses a new PIN that is not 4 to 12 digits, or that is one digit
// repeated or a run up or down (1234, 9876).
func Check(pin string) error {
	if len(pin) < MinLength || len(pin) > MaxLength || strings.Trim(pin, "0123456789") != "" {
		return ErrInvalid
	}
	same, up, down := true, true, true
	for i := 1; i < len(pin); i++ {
		d := int(pin[i]) - int(pin[i-1])
		same = same && d == 0
		up = up && (d == 1 || d == -9)
		down = down && (d == -1 || d == 9)
	}
	if same || up || down {
		return ErrSimple
	}
	return nil
}
