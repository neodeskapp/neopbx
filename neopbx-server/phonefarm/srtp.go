package phonefarm

import (
	"crypto/rand"
	"encoding/base64"
	"fmt"
	"strconv"
	"strings"

	"github.com/pion/srtp/v3"
)

// sdesSuite is the one SDES crypto suite the farm speaks (RFC 4568): AES in
// counter mode with an 80-bit HMAC-SHA1 tag, which every SIP phone and
// Asterisk offer first.
const sdesSuite = "AES_CM_128_HMAC_SHA1_80"

// sdesKeyLen is the length of the master key and salt in a=crypto: 16 and
// 14 bytes.
const sdesKeyLen = 30

// sdpCrypto is one a=crypto line.
type sdpCrypto struct {
	tag   int
	suite string
	key   []byte // master key and salt, sdesKeyLen bytes for sdesSuite
}

func (c sdpCrypto) marshal() string {
	return fmt.Sprintf("%d %s inline:%s", c.tag, c.suite, base64.StdEncoding.EncodeToString(c.key))
}

// parseCrypto reads the value of an a=crypto line. Lifetimes and MKIs after
// the key ("inline:<key>|2^31|1:1") are not supported: such a line has no
// key the farm can use.
func parseCrypto(v string) (sdpCrypto, bool) {
	f := strings.Fields(v)
	if len(f) < 3 {
		return sdpCrypto{}, false
	}
	tag, err := strconv.Atoi(f[0])
	if err != nil {
		return sdpCrypto{}, false
	}
	b64, ok := strings.CutPrefix(f[2], "inline:")
	if !ok || strings.Contains(b64, "|") {
		return sdpCrypto{tag: tag, suite: f[1]}, true
	}
	key, err := base64.StdEncoding.DecodeString(b64)
	if err != nil {
		key, err = base64.RawStdEncoding.DecodeString(b64)
	}
	if err != nil {
		key = nil
	}
	return sdpCrypto{tag: tag, suite: f[1], key: key}, true
}

// newSDESKey makes a random master key and salt.
func newSDESKey() []byte {
	k := make([]byte, sdesKeyLen)
	_, _ = rand.Read(k)
	return k
}

// srtpContext makes an SRTP context from a master key and salt.
func srtpContext(key []byte) (*srtp.Context, error) {
	if len(key) != sdesKeyLen {
		return nil, fmt.Errorf("phonefarm: SRTP key of %d bytes, want %d", len(key), sdesKeyLen)
	}
	return srtp.CreateContext(key[:16], key[16:], srtp.ProtectionProfileAes128CmHmacSha1_80)
}

// pickCrypto returns the first usable a=crypto line of an SDP.
func pickCrypto(s *sdpAudio) (sdpCrypto, bool) {
	for _, c := range s.crypto {
		if c.suite == sdesSuite && len(c.key) == sdesKeyLen {
			return c, true
		}
	}
	return sdpCrypto{}, false
}
