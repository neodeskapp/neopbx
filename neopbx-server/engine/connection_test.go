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
