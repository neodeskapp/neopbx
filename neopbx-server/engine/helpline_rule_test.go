package engine

import (
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/fake"
)

// An outbound rule that takes an outside-line 9 off the front turns
// "9 116 123" into the help line: the number that goes out decides, so the
// call keeps the number nowhere, as if 116 123 had been dialled.
func TestARuleThatRewritesToAHelpLineKeepsTheNumberNowhere(t *testing.T) {
	s := newHelpLineHarness(t, "DE", func(r *Routing) {
		r.AreaCode = "30"
		r.Outbound = []OutboundRule{{ID: "r9", Prefix: "9", StripDigits: 1, TrunkIDs: []string{"1"}}}
	})
	s.carrier.SetNumber("116123", fake.Behaviour{AnswerAfter: time.Second})
	s.a1.Dial("9116123")
	s.advance(2 * time.Second)
	if dials := s.carrier.Dials(); len(dials) != 1 || dials[0].Number != "116123" {
		t.Fatalf("the trunk was dialled with %+v, want 116123", dials)
	}
	s.a1.HangUp()
	s.settle()
	if rec := s.call("c1"); !rec.HelpLine || rec.To.Number != "" {
		t.Errorf("record %+v", rec)
	}
	s.noLeak("116123")
	s.assertClean()
}
