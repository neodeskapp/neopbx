package recording

import (
	"strings"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/fake"
)

// A recording an extension's rule asked for ends when that extension
// transfers the call away, and does not start again for new parties no
// rule records.
func TestRecordingEndsWhenATransferLeavesNoRuleThatRecords(t *testing.T) {
	h := newHarness(t, []Rule{{ID: "1", Name: "Bob", Enabled: true, AppliesTo: AppliesExtension, TargetID: "2",
		Direction: DirectionAll, Mode: ModeAlways, Announcement: AnnounceNone}})
	a := h.ext("1", "201", "10")
	b := h.ext("2", "202", "10")
	c := h.ext("3", "203", "10")
	a1 := h.phone(a, "a1", fake.Behaviour{})
	b1 := h.phone(b, "b1", fake.Behaviour{AnswerAfter: time.Second})
	x1 := h.phone(c, "x1", fake.Behaviour{AnswerAfter: 2 * time.Second})
	a1.Dial("202")
	h.advance(5 * time.Second)
	if n := h.ast.Count("record npr-"); n != 2 {
		t.Fatalf("%d recordings before the transfer: %v", n, h.ast.Actions())
	}
	if !b1.Transfer("203") {
		t.Fatal("no transfer")
	}
	h.advance(5 * time.Second)
	if !a1.TalksTo(x1) {
		t.Fatal("the transfer did not connect")
	}
	if n := h.ast.Count("record npr-"); n != 2 {
		t.Errorf("the recording went on for parties no rule records: %v", h.ast.Actions())
	}
	a1.HangUp()
	h.advance(40 * time.Second)
	if rows := h.recordings(); len(rows) != 1 {
		t.Errorf("%d recordings", len(rows))
	}
	h.assertClean()
}

// A party that joins a call recorded with a notice hears the notice
// before the recording of the new parties starts.
func TestNewPartyHearsTheNoticeBeforeItIsRecorded(t *testing.T) {
	h := newHarness(t, []Rule{serverRule(ModeAlways, func(r *Rule) { r.Announcement = AnnounceNotice })})
	a := h.ext("1", "201", "10")
	b := h.ext("2", "202", "10")
	c := h.ext("3", "203", "10")
	a1 := h.phone(a, "a1", fake.Behaviour{})
	b1 := h.phone(b, "b1", fake.Behaviour{AnswerAfter: time.Second})
	x1 := h.phone(c, "x1", fake.Behaviour{AnswerAfter: 2 * time.Second})
	a1.Dial("202")
	h.advance(8 * time.Second)
	if n := h.ast.Count("record npr-"); n != 2 {
		t.Fatalf("%d recordings before the transfer: %v", n, h.ast.Actions())
	}
	if !b1.Transfer("203") {
		t.Fatal("no transfer")
	}
	h.advance(3 * time.Second)
	if !a1.TalksTo(x1) {
		t.Fatal("the transfer did not connect")
	}
	h.advance(500 * time.Millisecond)
	if n := h.ast.Count("record npr-"); n != 2 {
		t.Fatalf("the new parties were recorded before the notice ended: %v", h.ast.Actions())
	}
	h.advance(6 * time.Second)
	if n := h.ast.Count("record npr-"); n != 4 {
		t.Errorf("no recording of the new parties after the notice: %v", h.ast.Actions())
	}
	plays := 0
	for _, act := range h.ast.Actions() {
		if strings.HasPrefix(act, "play ") {
			plays++
		}
	}
	if plays < 2 {
		t.Errorf("the notice played %d times: %v", plays, h.ast.Actions())
	}
	a1.HangUp()
	h.advance(40 * time.Second)
	if rows := h.recordings(); len(rows) != 2 {
		t.Errorf("%d recordings, want one per pair of parties", len(rows))
	}
	h.assertClean()
}
