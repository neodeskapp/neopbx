package discord

import (
	"crypto/aes"
	"crypto/cipher"
	"encoding/binary"
	"errors"
	"fmt"

	"golang.org/x/crypto/chacha20poly1305"
)

// The transport encryption modes of Discord's voice UDP
// (docs.discord.com/developers/topics/voice-connections). Discord always
// offers the XChaCha20 mode and every client must speak it; the AES-GCM
// mode is preferred when the voice server offers it. The older modes
// were switched off in November 2024.
const (
	ModeAES256GCM = "aead_aes256_gcm_rtpsize"
	ModeXChaCha20 = "aead_xchacha20_poly1305_rtpsize"
)

// RTP's fixed parts of Discord's voice packets.
const (
	rtpHeaderSize  = 12
	rtpVersion     = 0x80
	rtpPayloadOpus = 0x78
	rtpExtension   = 0x10
	rtpPadding     = 0x20
	rtpCSRCMask    = 0x0f
)

// silenceFrame is Opus silence; five of them end a stretch of speech.
var silenceFrame = []byte{0xF8, 0xFF, 0xFE}

var errShortPacket = errors.New("discord: voice packet too short")

// chooseMode picks the preferred mode the server offers.
func chooseMode(offered []string) (string, error) {
	has := func(m string) bool {
		for _, o := range offered {
			if o == m {
				return true
			}
		}
		return false
	}
	switch {
	case has(ModeAES256GCM):
		return ModeAES256GCM, nil
	case has(ModeXChaCha20):
		return ModeXChaCha20, nil
	}
	return "", fmt.Errorf("discord: the voice server offers no encryption mode the bot speaks (%v)", offered)
}

// transport encrypts and decrypts the voice packets of one connection.
// The nonce is a 32-bit counter appended to the packet; the cipher's
// nonce is that counter followed by zeros. The RTP header (with CSRCs and
// the extension's first four bytes) is the authenticated data.
type transport struct {
	aead  cipher.AEAD
	nonce uint32
}

func newTransport(mode string, key []byte) (*transport, error) {
	if len(key) != 32 {
		return nil, fmt.Errorf("discord: the voice key has %d bytes, not 32", len(key))
	}
	var aead cipher.AEAD
	switch mode {
	case ModeAES256GCM:
		block, err := aes.NewCipher(key)
		if err != nil {
			return nil, err
		}
		if aead, err = cipher.NewGCM(block); err != nil {
			return nil, err
		}
	case ModeXChaCha20:
		var err error
		if aead, err = chacha20poly1305.NewX(key); err != nil {
			return nil, err
		}
	default:
		return nil, fmt.Errorf("discord: unknown encryption mode %q", mode)
	}
	return &transport{aead: aead}, nil
}

// seal appends header, the encrypted payload and the nonce counter to dst.
func (t *transport) seal(dst, header, payload []byte) []byte {
	nonce := make([]byte, t.aead.NonceSize())
	binary.BigEndian.PutUint32(nonce, t.nonce)
	t.nonce++
	dst = append(dst, header...)
	dst = t.aead.Seal(dst, nonce, payload, header)
	return append(dst, nonce[:4]...)
}

// rtpPacket is a received voice packet after transport decryption.
type rtpPacket struct {
	Seq       uint16
	Timestamp uint32
	SSRC      uint32
	// Payload is the media after the header extension and padding: the
	// DAVE frame, or plain Opus before DAVE is up.
	Payload []byte
}

// open decrypts a packet. It returns ok false for packets that are not
// voice (RTCP and others).
func (t *transport) open(packet []byte) (rtpPacket, bool, error) {
	if len(packet) < rtpHeaderSize+4 {
		return rtpPacket{}, false, errShortPacket
	}
	if packet[1]&0x7f != rtpPayloadOpus {
		return rtpPacket{}, false, nil
	}
	p := rtpPacket{
		Seq:       binary.BigEndian.Uint16(packet[2:4]),
		Timestamp: binary.BigEndian.Uint32(packet[4:8]),
		SSRC:      binary.BigEndian.Uint32(packet[8:12]),
	}
	headerLen := rtpHeaderSize + 4*int(packet[0]&rtpCSRCMask)
	extWords := 0
	if packet[0]&rtpExtension != 0 {
		if len(packet) < headerLen+4 {
			return rtpPacket{}, false, errShortPacket
		}
		extWords = int(binary.BigEndian.Uint16(packet[headerLen+2 : headerLen+4]))
		headerLen += 4
	}
	if len(packet) < headerLen+t.aead.Overhead()+4 {
		return rtpPacket{}, false, errShortPacket
	}
	nonce := make([]byte, t.aead.NonceSize())
	copy(nonce, packet[len(packet)-4:])
	plain, err := t.aead.Open(nil, nonce, packet[headerLen:len(packet)-4], packet[:headerLen])
	if err != nil {
		return rtpPacket{}, false, err
	}
	if extWords*4 > len(plain) {
		return rtpPacket{}, false, errShortPacket
	}
	plain = plain[extWords*4:]
	if packet[0]&rtpPadding != 0 && len(plain) > 0 {
		pad := int(plain[len(plain)-1])
		if pad > 0 && pad <= len(plain) {
			plain = plain[:len(plain)-pad]
		}
	}
	p.Payload = plain
	return p, true, nil
}

// rtpHeader builds the 12-byte header of a packet the bot sends.
func rtpHeader(seq uint16, ts, ssrc uint32) []byte {
	h := make([]byte, rtpHeaderSize)
	h[0], h[1] = rtpVersion, rtpPayloadOpus
	binary.BigEndian.PutUint16(h[2:4], seq)
	binary.BigEndian.PutUint32(h[4:8], ts)
	binary.BigEndian.PutUint32(h[8:12], ssrc)
	return h
}

// discoveryRequest is the IP discovery packet: type 1, length 70, the
// SSRC, then 66 bytes of zeros for the address and port.
func discoveryRequest(ssrc uint32) []byte {
	b := make([]byte, 74)
	binary.BigEndian.PutUint16(b[0:2], 1)
	binary.BigEndian.PutUint16(b[2:4], 70)
	binary.BigEndian.PutUint32(b[4:8], ssrc)
	return b
}

// parseDiscovery reads the answer to discoveryRequest: the bot's address
// and port as the voice server sees them.
func parseDiscovery(b []byte, ssrc uint32) (string, int, error) {
	if len(b) < 74 || binary.BigEndian.Uint16(b[0:2]) != 2 || binary.BigEndian.Uint16(b[2:4]) != 70 {
		return "", 0, errors.New("discord: the voice server sent no address discovery answer")
	}
	if binary.BigEndian.Uint32(b[4:8]) != ssrc {
		return "", 0, errors.New("discord: the address discovery answer is for another SSRC")
	}
	addr := b[8:72]
	n := 0
	for n < len(addr) && addr[n] != 0 {
		n++
	}
	return string(addr[:n]), int(binary.BigEndian.Uint16(b[72:74])), nil
}
