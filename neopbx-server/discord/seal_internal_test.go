package discord

import (
	"bytes"
	"testing"

	"github.com/disgoorg/godave"
	davesession "github.com/thomas-vilte/dave-go/session"
)

type quietCallbacks struct{}

func (quietCallbacks) SendMLSKeyPackage([]byte) error        { return nil }
func (quietCallbacks) SendMLSCommitWelcome([]byte) error     { return nil }
func (quietCallbacks) SendReadyForTransition(uint16) error   { return nil }
func (quietCallbacks) SendInvalidCommitWelcome(uint16) error { return nil }

// A session without a key, such as a fresh one that took over between
// send's check and the encryption, would pass the caller's voice through
// unencrypted: daveSeal drops it. Opus silence may go out as it is.
func TestNoVoiceLeavesWithoutEndToEndEncryption(t *testing.T) {
	s := davesession.New(godave.UserID("1500000000000000001"), quietCallbacks{})
	defer s.Close()
	s.AssignSsrcToCodec(7, godave.CodecOpus)
	s.OnSelectProtocolAck(1)
	voice := []byte{0x78, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07}
	got, err := daveSeal(s, 7, voice)
	if err != nil || got != nil {
		t.Fatalf("a session without a key sealed %x (%v)", got, err)
	}
	// The same frame through Encrypt alone goes out in plain: what the
	// check is for.
	plain := make([]byte, s.MaxEncryptedFrameSize(len(voice)))
	n, _ := s.Encrypt(7, voice, plain)
	if !bytes.Equal(plain[:n], voice) {
		t.Fatalf("the session no longer passes frames through without a key; this test needs another way to show it")
	}
	got, err = daveSeal(s, 7, silenceFrame)
	if err != nil || !bytes.Equal(got, silenceFrame) {
		t.Fatalf("silence came out as %x (%v)", got, err)
	}
}
