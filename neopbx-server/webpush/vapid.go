package webpush

import (
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"encoding/json"
	"errors"
	"fmt"
	"math/big"
	"net/url"
	"time"
)

// b64 is base64url without padding, the encoding of every key and token
// of Web Push.
var b64 = base64.RawURLEncoding

// Keys are the server's VAPID key pair (RFC 8292): push services take a
// message only with a token signed by the key the browser subscribed with.
type Keys struct {
	private *ecdsa.PrivateKey
}

// NewKeys makes a new key pair.
func NewKeys() (*Keys, error) {
	k, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		return nil, err
	}
	return &Keys{private: k}, nil
}

// PublicKey is the public key as browsers take it in
// pushManager.subscribe (applicationServerKey): the uncompressed point,
// base64url.
func (k *Keys) PublicKey() string {
	pub, err := k.private.PublicKey.ECDH()
	if err != nil {
		return ""
	}
	return b64.EncodeToString(pub.Bytes())
}

// marshal writes the private key as base64url of its 32 bytes.
func (k *Keys) marshal() string {
	return b64.EncodeToString(k.private.D.FillBytes(make([]byte, 32)))
}

// parseKeys reads what marshal wrote.
func parseKeys(s string) (*Keys, error) {
	d, err := b64.DecodeString(s)
	if err != nil || len(d) != 32 {
		return nil, errors.New("webpush: the stored VAPID key is not readable")
	}
	priv, err := ecdsa.ParseRawPrivateKey(elliptic.P256(), d)
	if err != nil {
		return nil, err
	}
	return &Keys{private: priv}, nil
}

// TokenLifetime is how long a VAPID token is valid; push services take at
// most 24 hours.
const TokenLifetime = 12 * time.Hour

// Authorization is the value of the Authorization header for a push to
// endpoint: "vapid t=<JWT>, k=<public key>". subject is the contact the
// push service may write to: the console's https address, or a mailto.
func (k *Keys) Authorization(endpoint, subject string, now time.Time) (string, error) {
	u, err := url.Parse(endpoint)
	if err != nil || u.Scheme == "" || u.Host == "" {
		return "", fmt.Errorf("webpush: endpoint %q is not a URL", endpoint)
	}
	header := b64.EncodeToString([]byte(`{"typ":"JWT","alg":"ES256"}`))
	claims, err := json.Marshal(map[string]any{"aud": u.Scheme + "://" + u.Host, "exp": now.Add(TokenLifetime).Unix(), "sub": subject})
	if err != nil {
		return "", err
	}
	signing := header + "." + b64.EncodeToString(claims)
	sum := sha256.Sum256([]byte(signing))
	r, s, err := ecdsa.Sign(rand.Reader, k.private, sum[:])
	if err != nil {
		return "", err
	}
	sig := make([]byte, 64)
	r.FillBytes(sig[:32])
	s.FillBytes(sig[32:])
	return "vapid t=" + signing + "." + b64.EncodeToString(sig) + ", k=" + k.PublicKey(), nil
}

// VerifyAuthorization checks a VAPID Authorization header the way a push
// service does, for the fake push service of the tests: the token is
// signed by publicKey, names aud as its audience and has not expired.
func VerifyAuthorization(header, publicKey, aud string, now time.Time) (subject string, err error) {
	var t, k string
	if _, err := fmt.Sscanf(header, "vapid t=%s k=%s", &t, &k); err != nil {
		return "", errors.New("webpush: not a vapid authorization")
	}
	t = trimComma(t)
	if k != publicKey {
		return "", errors.New("webpush: another key")
	}
	raw, err := b64.DecodeString(k)
	if err != nil || len(raw) != 65 {
		return "", errors.New("webpush: bad key")
	}
	pub := &ecdsa.PublicKey{Curve: elliptic.P256(), X: new(big.Int).SetBytes(raw[1:33]), Y: new(big.Int).SetBytes(raw[33:])}
	parts := splitDots(t)
	if len(parts) != 3 {
		return "", errors.New("webpush: not a JWT")
	}
	sig, err := b64.DecodeString(parts[2])
	if err != nil || len(sig) != 64 {
		return "", errors.New("webpush: bad signature")
	}
	sum := sha256.Sum256([]byte(parts[0] + "." + parts[1]))
	if !ecdsa.Verify(pub, sum[:], new(big.Int).SetBytes(sig[:32]), new(big.Int).SetBytes(sig[32:])) {
		return "", errors.New("webpush: the signature does not verify")
	}
	body, err := b64.DecodeString(parts[1])
	if err != nil {
		return "", err
	}
	var c struct {
		Aud string `json:"aud"`
		Exp int64  `json:"exp"`
		Sub string `json:"sub"`
	}
	if err := json.Unmarshal(body, &c); err != nil {
		return "", err
	}
	if c.Aud != aud {
		return "", fmt.Errorf("webpush: audience %q, want %q", c.Aud, aud)
	}
	if c.Exp <= now.Unix() || c.Exp > now.Add(24*time.Hour).Unix() {
		return "", errors.New("webpush: the token expired or lives too long")
	}
	return c.Sub, nil
}

func trimComma(s string) string {
	if len(s) > 0 && s[len(s)-1] == ',' {
		return s[:len(s)-1]
	}
	return s
}

func splitDots(s string) []string {
	var out []string
	start := 0
	for i := 0; i < len(s); i++ {
		if s[i] == '.' {
			out = append(out, s[start:i])
			start = i + 1
		}
	}
	return append(out, s[start:])
}

// Config keys of the stored key pair. The private key is sealed with a
// key made from the server secret, like the other secrets in the store.
const (
	keyPrivate = "webpush.vapid_private"
	keyPublic  = "webpush.vapid_public"
)

// ConfigStore is where the keys are kept: the store's server_config.
type ConfigStore interface {
	GetConfig(ctx context.Context, key string) (string, bool, error)
	SetConfig(ctx context.Context, key, value string) error
}

// Sealer seals the private key (auth.Sealer).
type Sealer interface {
	Seal(plain string) (string, error)
	Open(sealed string) (string, error)
}

// LoadKeys reads the stored key pair, or makes one and stores it when
// there is none. A stored key the sealer cannot open (the server secret
// changed, a backup without keys was restored) is replaced, and replaced
// is true: every subscription made with the old key is then useless.
func LoadKeys(ctx context.Context, cs ConfigStore, sealer Sealer) (k *Keys, replaced bool, err error) {
	sealed, ok, err := cs.GetConfig(ctx, keyPrivate)
	if err != nil {
		return nil, false, err
	}
	if ok && sealed != "" {
		if plain, err := sealer.Open(sealed); err == nil {
			if k, err := parseKeys(plain); err == nil {
				return k, false, nil
			}
		}
	}
	if k, err = NewKeys(); err != nil {
		return nil, false, err
	}
	s, err := sealer.Seal(k.marshal())
	if err != nil {
		return nil, false, err
	}
	if err := cs.SetConfig(ctx, keyPrivate, s); err != nil {
		return nil, false, err
	}
	if err := cs.SetConfig(ctx, keyPublic, k.PublicKey()); err != nil {
		return nil, false, err
	}
	return k, ok && sealed != "", nil
}
