package engine

import (
	"slices"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/fake"
)

func TestConnectionLostAndRestoredWhileTalking(t *testing.T) {
	s := newTwoUsers(t, fake.Behaviour{AnswerAfter: time.Second}, fake.Behaviour{})
	s.a1.Dial("202")
	s.advance(time.Second)
	s.ast.Disconnect()
	s.advance(10 * time.Second)
	if !s.a1.TalksTo(s.b1) {
		t.Fatal("the call stopped talking while the connection was down")
	}
	s.ast.Reconnect()
	s.settle()
	if !s.a1.TalksTo(s.b1) {
		t.Fatal("the call stopped talking after the reconnect")
	}
	s.advance(5 * time.Second)
	s.a1.HangUp()
	s.settle()
	rec := s.call("c1")
	if rec.Outcome != OutcomeAnswered || rec.TalkDuration() != 15*time.Second {
		t.Errorf("record %+v", rec)
	}
	types := s.sink.Types("")
	if !slices.Contains(types, LiveAsteriskLost) || !slices.Contains(types, LiveAsteriskRestored) {
		t.Errorf("sink did not hear about the connection: %v", types)
	}
	s.assertClean()
}

func TestCalleeHangsUpWhileTheConnectionIsDown(t *testing.T) {
	s := newTwoUsers(t, fake.Behaviour{AnswerAfter: time.Second}, fake.Behaviour{})
	s.a1.Dial("202")
	s.advance(time.Second)
	s.ast.Disconnect()
	s.advance(3 * time.Second)
	s.b1.HangUp() // the events of this hangup are lost
	s.settle()
	if s.a1.Calls() != 1 {
		t.Fatal("the engine acted although the connection was down")
	}
	s.ast.Reconnect()
	s.settle()
	if s.a1.Calls() != 0 {
		t.Fatal("caller still has the call after the reconnect showed the callee is gone")
	}
	rec := s.call("c1")
	if rec.Outcome != OutcomeAnswered || rec.EndedBy != EndedByCallee {
		t.Errorf("record %+v", rec)
	}
	s.assertClean()
}

func TestRingTimeoutWhileTheConnectionIsDownFinishesAfterTheReconnect(t *testing.T) {
	s := newTwoUsers(t, fake.Behaviour{}, fake.Behaviour{})
	s.a1.Dial("202")
	s.settle()
	s.ast.Disconnect()
	s.advance(30 * time.Second)
	if rec := s.call("c1"); rec.Outcome != OutcomeNoAnswer {
		t.Fatalf("outcome %s, want no_answer", rec.Outcome)
	}
	if !s.b1.Ringing() {
		t.Fatal("hang-ups cannot reach Asterisk while it is gone; b1 should still ring")
	}
	s.ast.Reconnect()
	s.settle()
	if s.b1.Ringing() || s.b2.Ringing() || s.a1.Calls() != 0 {
		t.Fatal("clean-up did not run after the reconnect")
	}
	s.assertClean()
}

func TestCallAnsweredWhileTheConnectionIsDownIsConnectedAfterTheReconnect(t *testing.T) {
	s := newTwoUsers(t, fake.Behaviour{}, fake.Behaviour{})
	s.a1.Dial("202")
	s.settle()
	s.ast.Disconnect()
	s.advance(2 * time.Second)
	s.b2.Answer() // the answer events are lost
	s.ast.Reconnect()
	s.settle()
	if !s.a1.TalksTo(s.b2) {
		t.Fatal("caller does not talk to b2 after the reconnect")
	}
	if s.b1.Ringing() {
		t.Fatal("b1 still rings")
	}
	s.a1.HangUp()
	s.settle()
	if rec := s.call("c1"); rec.AnsweredBy == nil || rec.AnsweredBy.DeviceID != "b2" {
		t.Errorf("answered by %+v", rec.AnsweredBy)
	}
	s.assertClean()
}

func TestNewCallsDuringTheOutageAreLeftToTheFailsafe(t *testing.T) {
	s := newTwoUsers(t, fake.Behaviour{}, fake.Behaviour{})
	s.ast.Disconnect()
	s.a1.Dial("202")
	s.settle()
	s.ast.Reconnect()
	s.settle()
	if s.ast.Did("originate") || len(s.journal.All()) != 0 {
		t.Fatal("the engine handled a call that never entered the application")
	}
	s.a1.HangUp()
	s.assertClean()
}

func TestRestartedEngineClearsCallsItDoesNotKnow(t *testing.T) {
	s := newTwoUsers(t, fake.Behaviour{AnswerAfter: time.Second}, fake.Behaviour{})
	s.a1.Dial("202")
	s.advance(time.Second)
	if !s.a1.TalksTo(s.b1) {
		t.Fatal("call does not talk")
	}
	// The server restarts: a new engine on the same Asterisk, which
	// reports the connection as it comes up.
	s.stopEngine()
	s.startEngine()
	s.ast.Disconnect()
	s.ast.Reconnect()
	s.settle()
	s.advance(time.Second)
	if !s.a1.TalksTo(s.b1) {
		t.Fatal("the call the old engine left was cleared before the grace ran out")
	}
	s.advance(time.Second)
	if s.a1.Calls() != 0 || s.b1.Calls() != 0 {
		t.Fatalf("phones still have calls: %v", s.ast.Leftovers())
	}
	s.assertClean()
}

func TestOrphanGraceLetsQueuedCallsClaimTheirChannels(t *testing.T) {
	s := newTwoUsers(t, fake.Behaviour{}, fake.Behaviour{})
	s.ast.Disconnect()
	s.ast.Reconnect()
	// A call arrives right behind the reconnect, before the engine had
	// a chance to see it: it must not be taken for an orphan.
	s.a1.Dial("202")
	s.settle()
	s.advance(3 * time.Second)
	if !s.b1.Ringing() {
		t.Fatal("a new call was cleared as an orphan")
	}
	s.a1.HangUp()
	s.assertClean()
}

// After another client took the application over, the reconnect does not
// clear the channels the engine does not know: they may be the other
// client's calls (#31). A later reconnect clears them as usual.
func TestReconnectAfterATakeoverLeavesUnknownCallsAlone(t *testing.T) {
	s := newTwoUsers(t, fake.Behaviour{AnswerAfter: time.Second}, fake.Behaviour{})
	s.a1.Dial("202")
	s.advance(time.Second)
	if !s.a1.TalksTo(s.b1) {
		t.Fatal("call does not talk")
	}
	// The call belongs to another server process now: this engine
	// starts fresh and knows nothing of it.
	s.stopEngine()
	s.startEngine()
	s.ast.Replace()
	s.ast.Reconnect()
	s.advance(5 * time.Second)
	if !s.a1.TalksTo(s.b1) {
		t.Fatal("the engine cleared another client's call after a takeover")
	}
	if !slices.Contains(s.sink.Types(""), LiveAsteriskLost) {
		t.Error("the sink did not hear about the takeover")
	}
	s.ast.Disconnect()
	s.ast.Reconnect()
	s.advance(3 * time.Second)
	if s.a1.Calls() != 0 || s.b1.Calls() != 0 {
		t.Fatalf("an ordinary reconnect did not clear the unknown call: %v", s.ast.Leftovers())
	}
	s.assertClean()
}

// A channel the engine cannot ask about after a reconnect skips only its
// own call: the other calls are still checked and the orphan check runs
// (#31).
func TestReconnectChecksEveryCallWhenOneChannelCannotBeAsked(t *testing.T) {
	h := newHarness(t, func(c *Config) { c.CommandTimeout = 50 * time.Millisecond })
	alice := h.user("alice", "201", "Alice Example")
	bob := h.user("bob", "202", "Bob Example")
	carol := h.user("carol", "203", "Carol Example")
	dave := h.user("dave", "204", "Dave Example")
	a1 := h.device(alice, "a1", fake.Behaviour{})
	b1 := h.device(bob, "b1", fake.Behaviour{AnswerAfter: time.Second})
	c1 := h.device(carol, "c1", fake.Behaviour{})
	d1 := h.device(dave, "d1", fake.Behaviour{AnswerAfter: time.Second})
	a1.Dial("202")
	c1.Dial("204")
	h.advance(time.Second)
	if !a1.TalksTo(b1) || !c1.TalksTo(d1) {
		t.Fatal("calls do not talk")
	}
	h.ast.Disconnect()
	b1.HangUp()
	d1.HangUp()
	h.ast.Stall("get channel", 1)
	h.ast.Reconnect()
	h.settle()
	if c1.Calls() != 0 {
		t.Fatal("the second call was not checked after the first one's channel could not be asked about")
	}
	h.ast.Disconnect()
	h.ast.Reconnect()
	h.advance(3 * time.Second)
	if a1.Calls() != 0 {
		t.Fatalf("the first call was not checked at the next reconnect: %v", h.ast.Leftovers())
	}
	h.assertClean()
}
