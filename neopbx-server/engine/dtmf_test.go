package engine

import (
	"context"
	"errors"
	"testing"
	"time"
)

func TestDTMFThroughTheAPIReachesTheOtherParty(t *testing.T) {
	s := newThreeUsers(t, Features{}, noAnswer())
	ctx := context.Background()
	s.a1.Dial("202")
	s.settle()
	if err := s.eng.SendDTMF(ctx, "c1", "alice", "12"); !errors.Is(err, ErrNotAnswered) {
		t.Errorf("digits into a ringing call: %v", err)
	}
	s.advance(time.Second)
	if err := s.eng.SendDTMF(ctx, "c1", "alice", "12x"); !errors.Is(err, ErrDigits) {
		t.Errorf("a letter that is no digit: %v", err)
	}
	if err := s.eng.SendDTMF(ctx, "c1", "carol", "12"); !errors.Is(err, ErrNotParty) {
		t.Errorf("an extension that is not in the call: %v", err)
	}
	if err := s.eng.SendDTMF(ctx, "c1", "alice", "12#"); err != nil {
		t.Fatal(err)
	}
	s.settle()
	if got := s.b1.ReceivedDTMF(); got != "12#" {
		t.Errorf("bob's phone got %q", got)
	}
	if got := s.a1.ReceivedDTMF(); got != "" {
		t.Errorf("alice's own phone got %q", got)
	}
	s.a1.HangUp()
	s.assertClean()
}
