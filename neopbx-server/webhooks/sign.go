package webhooks

import (
	"crypto/hmac"
	"crypto/sha256"
	"encoding/hex"
	"strconv"
	"time"
)

// Sign is the signature of a delivery: "sha256=" and the hex HMAC-SHA256,
// keyed with the webhook's secret, of the timestamp (Unix seconds as
// text), a dot and the body. A receiver computes it again over the
// X-NeoPBX-Timestamp header and the raw body, compares in constant time,
// refuses a timestamp more than five minutes away from its own clock and
// remembers the delivery ids it took within that time.
func Sign(secret string, timestamp int64, body []byte) string {
	mac := hmac.New(sha256.New, []byte(secret))
	mac.Write([]byte(strconv.FormatInt(timestamp, 10)))
	mac.Write([]byte{'.'})
	mac.Write(body)
	return "sha256=" + hex.EncodeToString(mac.Sum(nil))
}

// Tolerance is how far a delivery's timestamp may be from the receiver's
// clock.
const Tolerance = 5 * time.Minute

// Verify checks a delivery the way a receiver does: the signature must
// match and the timestamp lie within Tolerance of now.
func Verify(secret, signature string, timestamp int64, body []byte, now time.Time) bool {
	at := time.Unix(timestamp, 0)
	if now.Sub(at) > Tolerance || at.Sub(now) > Tolerance {
		return false
	}
	return hmac.Equal([]byte(signature), []byte(Sign(secret, timestamp, body)))
}
