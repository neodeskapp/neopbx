package engine

import (
	"context"
	"errors"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
)

// RingUser rings every device of a user at once. The caller hears ringing.
// The first device to answer wins: the others stop ringing and the call
// is connected. When nobody answers within Timeout, when every device is
// busy or fails, or when the user has no device that is online, the
// application gives up (Call.GiveUp) with no_answer, busy or unavailable.
type RingUser struct {
	User    User
	Timeout time.Duration

	legs   []*Leg
	winner *Leg
	// leaveResult is what the legs that still ring get when the
	// application leaves without a winner.
	leaveResult LegResult
	// tones is set when the caller was answered before the ringing (an
	// IVR menu answered it): Asterisk then plays the ringing tone into the
	// call, which must stop when the application leaves.
	tones bool
}

// NewRingUser returns the application that rings u's devices for timeout.
func NewRingUser(u User, timeout time.Duration) *RingUser {
	return &RingUser{User: u, Timeout: timeout, leaveResult: LegCancelled}
}

// Name returns "ring_user".
func (r *RingUser) Name() string { return "ring_user" }

// Enter dials every device of the user that is online.
func (r *RingUser) Enter(c *Call) {
	ctx, cancel := c.e.command()
	devices, err := c.Directory().Devices(ctx, r.User.ID)
	cancel()
	if err != nil {
		c.Logger().Error("could not list the user's devices", "user", r.User.ID, "err", err)
		c.GiveUp(OutcomeFailed, asterisk.CauseFailure)
		return
	}
	for _, dev := range devices {
		if !online(c, dev) {
			continue
		}
		leg, _ := c.Dial(dev, r.Timeout)
		r.legs = append(r.legs, leg)
	}
	if r.alive() == 0 {
		c.GiveUp(OutcomeUnavailable, asterisk.CauseSubscriberAbsent)
		return
	}
	caller := c.Caller().Channel
	r.tones = c.Caller().State == LegUp
	c.Do("ring caller", func(ctx context.Context, p asterisk.Port) error {
		return p.Ring(ctx, caller)
	})
	c.SetRinging(r.User.ID)
	c.After("ring", r.Timeout)
}

// online asks Asterisk whether a device is registered. An endpoint
// Asterisk does not know counts as offline; any other error counts as
// online, so the dial decides.
func online(c *Call, dev Device) bool {
	var ep asterisk.Endpoint
	err := c.Do("get endpoint", func(ctx context.Context, p asterisk.Port) error {
		var err error
		ep, err = p.Endpoint(ctx, "PJSIP", dev.Resource())
		return err
	})
	switch {
	case errors.Is(err, asterisk.ErrNotFound):
		return false
	case err != nil:
		return true
	}
	return ep.State != asterisk.EndpointOffline
}

func (r *RingUser) alive() int {
	n := 0
	for _, l := range r.legs {
		if !l.Gone {
			n++
		}
	}
	return n
}

func (r *RingUser) owns(l *Leg) bool {
	for _, m := range r.legs {
		if m == l {
			return true
		}
	}
	return false
}

// Event reacts to the caller giving up and to the devices.
func (r *RingUser) Event(c *Call, leg *Leg, ev asterisk.Event) {
	if leg == c.Caller() {
		if leg.Gone {
			c.End(OutcomeCancelled, EndedByCaller, asterisk.CauseNormal)
		}
		return
	}
	if !r.owns(leg) {
		return
	}
	if leg.State == LegUp && !leg.Gone && r.winner == nil {
		r.winner = leg
		c.Connect(leg)
		return
	}
	if !leg.Gone && leg.DialStatus.Final() && leg.DialStatus != asterisk.DialAnswer {
		c.Hangup(leg, asterisk.CauseNormal, resultFor(leg))
	}
	if leg.Gone {
		r.check(c)
		return
	}
	if _, ok := ev.(asterisk.ChannelStateChange); ok && leg.State == LegRinging {
		c.SetRinging(r.User.ID)
	}
}

// check gives up when no device rings any more.
func (r *RingUser) check(c *Call) {
	if r.alive() > 0 || r.winner != nil {
		return
	}
	busy, noAnswer := false, false
	for _, l := range r.legs {
		switch l.Result {
		case LegBusy, LegRejected:
			busy = true
		case LegNoAnswer:
			noAnswer = true
		}
	}
	switch {
	case busy:
		c.GiveUp(OutcomeBusy, asterisk.CauseBusy)
	case noAnswer:
		c.GiveUp(OutcomeNoAnswer, asterisk.CauseNoAnswer)
	default:
		c.GiveUp(OutcomeUnavailable, asterisk.CauseSubscriberAbsent)
	}
}

// Timer ends the ringing when the ring time is up.
func (r *RingUser) Timer(c *Call, name string) {
	if name != "ring" {
		return
	}
	r.leaveResult = LegNoAnswer
	c.GiveUp(OutcomeNoAnswer, asterisk.CauseNoAnswer)
}

// Leave stops the devices that still ring.
func (r *RingUser) Leave(c *Call) {
	if r.tones && !c.Caller().Gone {
		caller := c.Caller().Channel
		c.Do("stop ringing caller", func(ctx context.Context, p asterisk.Port) error {
			return p.StopRing(ctx, caller)
		})
	}
	for _, l := range r.legs {
		if l == r.winner || l.Gone {
			continue
		}
		if r.winner != nil {
			c.Hangup(l, asterisk.CauseAnsweredElsewhere, LegAnsweredElsewhere)
		} else {
			c.Hangup(l, asterisk.CauseNormal, r.leaveResult)
		}
	}
}
