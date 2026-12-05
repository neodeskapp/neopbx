//go:build calls

package calls_test

import (
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/calls"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
)

// threeUsers adds carol (203, device c1) to alice and bob.
func threeUsers() []calls.User {
	return append(aliceAndBob(), calls.User{ID: "carol", Extension: "203", Name: "Carol Example", Devices: []calls.Device{{ID: "c1"}}})
}

func TestCallGoesOnWhileTheEngineIsAway(t *testing.T) {
	t.Parallel()
	pbx := calls.Start(t, calls.Setup{Users: threeUsers()})
	ctx := pbx.Context()
	a1, b1 := pbx.Phone("a1"), pbx.Phone("b1")
	out, in := answered(t, pbx)

	pbx.CutAsterisk()
	// Asterisk keeps the call: both still hear each other.
	must(t, out.HearsOnly(ctx, b1.Tone()))
	must(t, in.HearsOnly(ctx, a1.Tone()))
	// A new call cannot reach the engine and takes the failsafe, which
	// refuses everything but emergency numbers (cause 34, SIP 503).
	other, err := pbx.Phone("c1").Dial(ctx, "201")
	must(t, err)
	code, err := other.WaitFailed(ctx)
	must(t, err)
	if code != 503 {
		t.Errorf("a call while the engine is away got %d, want 503", code)
	}

	pbx.RestoreAsterisk()
	must(t, out.HearsOnly(ctx, b1.Tone()))
	must(t, in.HearsOnly(ctx, a1.Tone()))
	must(t, in.Hangup(ctx))
	must(t, out.WaitEnded(ctx))
	rec, err := pbx.WaitEnded(ctx, "c1")
	must(t, err)
	wantOutcome(t, rec, engine.OutcomeAnswered, engine.EndedByCallee)
	if n := len(pbx.Journal.All()); n != 1 {
		t.Errorf("%d calls in the journal; the refused one must not be there", n)
	}
	pbx.AssertIdle(ctx)
}

func TestCallThatEndedWhileTheEngineWasAwayIsCleanedUp(t *testing.T) {
	t.Parallel()
	pbx := calls.Start(t, calls.Setup{Users: aliceAndBob()})
	ctx := pbx.Context()
	out, in := answered(t, pbx)

	pbx.CutAsterisk()
	must(t, in.Hangup(ctx))
	// Nobody is there to end alice's side.
	must(t, out.HearsSilence(ctx))

	pbx.RestoreAsterisk()
	must(t, out.WaitEnded(ctx))
	if !out.EndedByRemote() {
		t.Error("alice's phone did not get a BYE")
	}
	rec, err := pbx.WaitEnded(ctx, "c1")
	must(t, err)
	wantOutcome(t, rec, engine.OutcomeAnswered, engine.EndedByCallee)
	wantLeg(t, rec, "b1", engine.LegAnswered)
	pbx.AssertIdle(ctx)
}

func TestNewEngineClearsCallsItDoesNotKnow(t *testing.T) {
	t.Parallel()
	pbx := calls.Start(t, calls.Setup{Users: aliceAndBob()})
	ctx := pbx.Context()
	out, in := answered(t, pbx)

	// The server stops while the call is up and a new process starts:
	// it does not know the call and clears it away.
	pbx.StopEngine()
	must(t, out.HearsOnly(ctx, pbx.Phone("b1").Tone()))
	pbx.StartEngine()
	must(t, out.WaitEnded(ctx))
	must(t, in.WaitEnded(ctx))
	pbx.AssertIdle(ctx)
}
