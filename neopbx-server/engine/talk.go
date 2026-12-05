package engine

import "github.com/neodeskapp/neopbx/neopbx-server/asterisk"

// Talk is the answered call: the caller and one callee in the call's
// bridge. When either hangs up, the call ends.
type Talk struct {
	Callee *Leg
}

// Name returns "talk".
func (t *Talk) Name() string { return "talk" }

// Enter does nothing; Call.Connect has bridged the two legs.
func (t *Talk) Enter(c *Call) {}

// Event ends the call when one side hangs up.
func (t *Talk) Event(c *Call, leg *Leg, ev asterisk.Event) {
	if leg == nil || !leg.Gone {
		return
	}
	switch leg {
	case c.Caller():
		c.End(OutcomeAnswered, EndedByCaller, asterisk.CauseNormal)
	case t.Callee:
		c.End(OutcomeAnswered, EndedByCallee, asterisk.CauseNormal)
	}
}

// Timer does nothing.
func (t *Talk) Timer(c *Call, name string) {}

// Leave does nothing; End hangs up both sides.
func (t *Talk) Leave(c *Call) {}
