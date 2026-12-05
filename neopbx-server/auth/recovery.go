package auth

import (
	"crypto/pbkdf2"
	"crypto/rand"
	"crypto/sha256"
	"crypto/subtle"
	"encoding/hex"
	"encoding/json"
	"errors"
	"strings"
	"unicode"
)

// RecoveryCodeCount is how many recovery codes an account gets when it
// turns a second factor on. Each works once.
const RecoveryCodeCount = 8

// recoveryAlphabet leaves out letters and digits that look alike; ten of
// them give 50 bits per code.
const recoveryAlphabet = "ABCDEFGHJKMNPQRSTUVWXYZ23456789"

// recoveryIterations is the PBKDF2 cost of a stored code. The codes are
// random, so a low cost is enough and a check of all eight stays short.
const recoveryIterations = 10_000

// ErrRecoveryStore is the error for a stored list that does not read.
var ErrRecoveryStore = errors.New("auth: the stored recovery codes do not read")

// NewRecoveryCodes makes RecoveryCodeCount codes of the form "ABCDE-FGH23".
// They are shown once; the store keeps only HashRecoveryCodes of them.
func NewRecoveryCodes() ([]string, error) {
	out := make([]string, RecoveryCodeCount)
	for i := range out {
		text, err := randomText(10, recoveryAlphabet)
		if err != nil {
			return nil, err
		}
		out[i] = text[:5] + "-" + text[5:]
	}
	return out, nil
}

// HashRecoveryCodes is the stored form of codes: a JSON list of
// "<hex salt>$<hex hash>".
func HashRecoveryCodes(codes []string) (string, error) {
	list := make([]string, 0, len(codes))
	for _, c := range codes {
		salt := make([]byte, 16)
		if _, err := rand.Read(salt); err != nil {
			return "", err
		}
		key, err := pbkdf2.Key(sha256.New, normalizeRecoveryCode(c), salt, recoveryIterations, 32)
		if err != nil {
			return "", err
		}
		list = append(list, hex.EncodeToString(salt)+"$"+hex.EncodeToString(key))
	}
	b, err := json.Marshal(list)
	return string(b), err
}

// CountRecoveryCodes is how many codes a stored list holds.
func CountRecoveryCodes(stored string) int {
	var list []string
	if json.Unmarshal([]byte(stored), &list) != nil {
		return 0
	}
	return len(list)
}

// UseRecoveryCode checks code against the stored list. When it fits, left
// is the list without it, which the caller must store so the code is not
// used again. Spaces, dashes and letter case do not count. Every stored
// code is checked, whether one fits early or not.
func UseRecoveryCode(stored, code string) (left string, ok bool, err error) {
	if strings.TrimSpace(stored) == "" {
		return stored, false, nil
	}
	var list []string
	if json.Unmarshal([]byte(stored), &list) != nil {
		return stored, false, ErrRecoveryStore
	}
	norm := normalizeRecoveryCode(code)
	if norm == "" {
		return stored, false, nil
	}
	match := -1
	for i, entry := range list {
		saltHex, keyHex, found := strings.Cut(entry, "$")
		salt, err1 := hex.DecodeString(saltHex)
		want, err2 := hex.DecodeString(keyHex)
		if !found || err1 != nil || err2 != nil || len(want) == 0 {
			return stored, false, ErrRecoveryStore
		}
		got, err := pbkdf2.Key(sha256.New, norm, salt, recoveryIterations, len(want))
		if err != nil {
			return stored, false, err
		}
		if subtle.ConstantTimeCompare(want, got) == 1 && match < 0 {
			match = i
		}
	}
	if match < 0 {
		return stored, false, nil
	}
	rest := append(append([]string{}, list[:match]...), list[match+1:]...)
	b, err := json.Marshal(rest)
	return string(b), true, err
}

func normalizeRecoveryCode(code string) string {
	var b strings.Builder
	for _, r := range code {
		if r == '-' || unicode.IsSpace(r) {
			continue
		}
		b.WriteRune(unicode.ToUpper(r))
	}
	return b.String()
}
