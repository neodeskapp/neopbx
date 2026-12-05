// Package webpush sends Web Push messages (RFC 8030) to browsers that
// installed the web caller: the server's VAPID keys (RFC 8292), the
// encryption of the message for the browser (RFC 8291, aes128gcm), the
// subscriptions of each account, and the notifier that tells a browser a
// call is coming when no tab of the web caller is open. docs/web-push.md
// describes the whole path.
package webpush

import (
	"crypto/aes"
	"crypto/cipher"
	"crypto/ecdh"
	"crypto/hkdf"
	"crypto/rand"
	"crypto/sha256"
	"encoding/binary"
	"errors"
	"io"
)

// recordSize is the record size of a message: one record of up to this
// many bytes (RFC 8188). Push services take messages of up to 4096 bytes.
const recordSize = 4096

// MaxPayload is the largest message the server sends: a record of 4096
// bytes less the header, the delimiter and the tag.
const MaxPayload = recordSize - 86 - 1 - 16

// ErrBadKeys: the browser's keys are not a P-256 point and a 16-byte
// secret.
var ErrBadKeys = errors.New("webpush: the subscription's keys are not usable")

// ErrTooLarge: the message does not fit into one record.
var ErrTooLarge = errors.New("webpush: the message is too large")

// encryption holds what one encryption uses; tests fix the random parts.
type encryption struct {
	salt []byte
	key  *ecdh.PrivateKey
}

// Encrypt encrypts a message for a browser with its public key p256dh (65
// bytes, uncompressed) and its auth secret (16 bytes), as RFC 8291 says,
// and returns the body of the push request (Content-Encoding: aes128gcm).
func Encrypt(payload, p256dh, auth []byte) ([]byte, error) {
	salt := make([]byte, 16)
	if _, err := io.ReadFull(rand.Reader, salt); err != nil {
		return nil, err
	}
	key, err := ecdh.P256().GenerateKey(rand.Reader)
	if err != nil {
		return nil, err
	}
	return encrypt(payload, p256dh, auth, encryption{salt: salt, key: key})
}

func encrypt(payload, p256dh, auth []byte, e encryption) ([]byte, error) {
	if len(payload) > MaxPayload {
		return nil, ErrTooLarge
	}
	if len(auth) != 16 {
		return nil, ErrBadKeys
	}
	ua, err := ecdh.P256().NewPublicKey(p256dh)
	if err != nil {
		return nil, ErrBadKeys
	}
	secret, err := e.key.ECDH(ua)
	if err != nil {
		return nil, ErrBadKeys
	}
	asPublic := e.key.PublicKey().Bytes()
	// IKM = HKDF(auth, ecdh_secret, "WebPush: info" || 0x00 || ua_public || as_public, 32)
	prkKey, err := hkdf.Extract(sha256.New, secret, auth)
	if err != nil {
		return nil, err
	}
	info := append(append([]byte("WebPush: info\x00"), p256dh...), asPublic...)
	ikm, err := hkdf.Expand(sha256.New, prkKey, string(info), 32)
	if err != nil {
		return nil, err
	}
	prk, err := hkdf.Extract(sha256.New, ikm, e.salt)
	if err != nil {
		return nil, err
	}
	cek, err := hkdf.Expand(sha256.New, prk, "Content-Encoding: aes128gcm\x00", 16)
	if err != nil {
		return nil, err
	}
	nonce, err := hkdf.Expand(sha256.New, prk, "Content-Encoding: nonce\x00", 12)
	if err != nil {
		return nil, err
	}
	block, err := aes.NewCipher(cek)
	if err != nil {
		return nil, err
	}
	gcm, err := cipher.NewGCM(block)
	if err != nil {
		return nil, err
	}
	// One record, the last one: the message and the delimiter 0x02.
	plain := append(append([]byte{}, payload...), 0x02)
	head := make([]byte, 0, 16+4+1+len(asPublic))
	head = append(head, e.salt...)
	head = binary.BigEndian.AppendUint32(head, recordSize)
	head = append(head, byte(len(asPublic)))
	head = append(head, asPublic...)
	return gcm.Seal(head, nonce, plain, nil), nil
}

// Decrypt is the browser's side of Encrypt, for tests and the fake push
// service: it opens a body with the browser's private key and auth
// secret.
func Decrypt(body []byte, private *ecdh.PrivateKey, auth []byte) ([]byte, error) {
	if len(body) < 21 {
		return nil, errors.New("webpush: short body")
	}
	salt := body[:16]
	idlen := int(body[20])
	if len(body) < 21+idlen {
		return nil, errors.New("webpush: short body")
	}
	asPublic := body[21 : 21+idlen]
	as, err := ecdh.P256().NewPublicKey(asPublic)
	if err != nil {
		return nil, err
	}
	secret, err := private.ECDH(as)
	if err != nil {
		return nil, err
	}
	prkKey, err := hkdf.Extract(sha256.New, secret, auth)
	if err != nil {
		return nil, err
	}
	info := append(append([]byte("WebPush: info\x00"), private.PublicKey().Bytes()...), asPublic...)
	ikm, err := hkdf.Expand(sha256.New, prkKey, string(info), 32)
	if err != nil {
		return nil, err
	}
	prk, err := hkdf.Extract(sha256.New, ikm, salt)
	if err != nil {
		return nil, err
	}
	cek, _ := hkdf.Expand(sha256.New, prk, "Content-Encoding: aes128gcm\x00", 16)
	nonce, _ := hkdf.Expand(sha256.New, prk, "Content-Encoding: nonce\x00", 12)
	block, err := aes.NewCipher(cek)
	if err != nil {
		return nil, err
	}
	gcm, err := cipher.NewGCM(block)
	if err != nil {
		return nil, err
	}
	plain, err := gcm.Open(nil, nonce, body[21+idlen:], nil)
	if err != nil {
		return nil, err
	}
	// Strip the padding and the delimiter.
	i := len(plain) - 1
	for i >= 0 && plain[i] == 0 {
		i--
	}
	if i < 0 || plain[i] != 2 {
		return nil, errors.New("webpush: no record delimiter")
	}
	return plain[:i], nil
}
