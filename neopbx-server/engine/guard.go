package engine

import (
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
)

// CallGuard holds the limits against toll fraud for calls to the outside
// world (docs/security.md): which countries an extension may call, how
// many outside calls it may have at once, how many minutes a day it may
// spend on each kind of number and how long an answered outside call may
// last. Emergency calls never meet it. Routing.Guard carries it, so the
// engine and the dry runs of the API ask the same guard; nil allows every
// call.
//
// Every method runs in the engine's loop and must answer from memory,
// without waiting for the database.
type CallGuard interface {
	// CountryAllowed reports whether u may call the outside number e164
	// at all.
	CountryAllowed(u Extension, e164 string) bool
	// Admit says why u may not place a call to e164 now, or "" when it
	// may. live counts the outside calls u has up or ringing, without
	// this one.
	Admit(u Extension, e164 string, live int) string
	// MaxDuration is how long an answered outside call of u may last; 0
	// is no limit.
	MaxDuration(u Extension) time.Duration
}

// DecideCountry: the number lies in a country the extension may not call.
const DecideCountry DecisionKind = "country_refused"

// The reasons Admit gives, also the outcome detail of a refused call.
const (
	// GuardTooManyCalls: the extension has as many outside calls as it
	// may have at once.
	GuardTooManyCalls = "too_many_calls"
	// GuardDailyMinutes: the extension spent its minutes of the day for
	// this kind of number.
	GuardDailyMinutes = "daily_minutes"
)

// OutcomeLimited: a call limit against toll fraud refused the call
// (CallGuard.Admit).
const OutcomeLimited Outcome = "limited"

// SegmentMaxDuration closes the talk segment of a call the guard's
// maximum duration ended.
const SegmentMaxDuration = "max_duration"

// guardRefusal asks the guard of routing whether u may place an outside
// call to number now; it counts u's live outside calls in the engine.
func (e *Engine) guardRefusal(r *Routing, c *Call, u Extension, number string) string {
	if r == nil || r.Guard == nil || u.ID == "" {
		return ""
	}
	live := 0
	for _, o := range e.order {
		if o != c && !o.ended && o.rec.Direction == DirectionOutbound && o.rec.From.ExtensionID == u.ID {
			live++
		}
	}
	return r.Guard.Admit(u, number, live)
}

// startDurationLimit ends an answered outside call once the guard's
// maximum duration has passed. The timer belongs to the call, not to its
// application, so a transfer keeps it.
func (c *Call) startDurationLimit() {
	if c.limit != nil || c.rec.Emergency || c.limitFor <= 0 {
		return
	}
	c.limit = c.e.after(c.limitFor, func() {
		c.limit = nil
		if c.ended {
			return
		}
		c.e.log.Info("call reached its maximum duration", "call", c.ID, "max", c.limitFor)
		c.closeSegment(SegmentMaxDuration)
		c.End(OutcomeAnswered, EndedBySystem, asterisk.CauseNormal)
	})
}

// stopDurationLimit stops the timer of startDurationLimit.
func (c *Call) stopDurationLimit() {
	if c.limit != nil {
		c.e.cancel(c.limit)
		c.limit = nil
	}
}
