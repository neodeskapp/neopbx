package engine

import "github.com/neodeskapp/neopbx/neopbx-server/asterisk"

// transferred handles a channel that entered the application in place of
// one of the call's legs. Asterisk does this when a phone transfers a call
// in a bridge of the application (SIP REFER): for a blind transfer a Local
// channel to the target takes the transferring leg's place in the bridge,
// for an attended transfer one Local channel replaces a leg in each of the
// two calls. The new channel enters with no arguments and names the leg
// it replaces; Asterisk then stops telling the application about the
// replaced leg.
//
// The engine does not carry out transfers yet (phase 1). Until it does, a
// transfer ends the call: the new channel and every other leg are hung
// up, the journal records the transferring leg with the result
// transfer_unsupported and closes the open segment with the same word.
// The call keeps its outcome (answered when someone answered) and is
// ended by the side that transferred.
func (c *Call) transferred(old *Leg, ev asterisk.StasisStart) {
	now := c.e.now()
	l := &Leg{Channel: ev.Channel.ID, Role: RoleTransfer, State: LegNew, StartedAt: now}
	if ev.Channel.State == asterisk.StateUp {
		l.State = LegUp
		l.AnsweredAt = now
	}
	c.addLeg(l)
	// No more events come about the replaced leg, StasisEnd and
	// ChannelDestroyed included.
	old.left = true
	c.Logger().Warn("a phone transferred a call; transfers are not supported yet, so the call ends",
		"leg", old.Channel, "role", old.Role, "channel", ev.Channel.ID, "name", ev.Channel.Name)
	if c.ended {
		// The call is over already: hang up what came in.
		c.cleanup()
		c.save()
		c.e.maybeRemove(c)
		return
	}
	// This replaces "answered" on a callee leg: the leg's answer time
	// stays in the record.
	old.Result = LegTransferUnsupported
	c.syncLeg(old)
	c.publish(LiveCallTransferred)
	c.closeSegment(string(LegTransferUnsupported))
	by := EndedByCallee
	if old == c.caller {
		by = EndedByCaller
	}
	outcome := OutcomeFailed
	if !c.rec.AnsweredAt.IsZero() {
		outcome = OutcomeAnswered
	}
	c.End(outcome, by, asterisk.CauseNormal)
}
