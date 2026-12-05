package engine

import (
	"context"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
)

// Pickup sets how a device picks up a call that rings at another
// extension. Code followed by an extension's number picks up the call that
// has rung longest at that extension (directed pickup); Code alone picks
// up the call that has rung longest at any extension the caller may pick up
// (group pickup).
//
// The device's channel joins the ringing call in place of the devices that
// rang: they stop with "answered elsewhere", the call is answered and the
// journal records the picking device as a leg with the role "pickup" and
// as the one who answered. A pickup that finds nothing, or that is not
// allowed, is a call of its own that ends at once with the outcome
// nothing_to_pick_up or pickup_refused.
type Pickup struct {
	// Code starts a pickup, such as "*20*". Empty turns pickup off.
	Code string
	// Allowed says whether picker may pick up a call that rings at target.
	// Nil allows extensions of the same department.
	Allowed func(ctx context.Context, picker, target User) bool
}

func (p Pickup) allowed(ctx context.Context, picker, target User) bool {
	if p.Allowed == nil {
		return picker.DepartmentID != "" && picker.DepartmentID == target.DepartmentID
	}
	return p.Allowed(ctx, picker, target)
}

// pickup handles a call c of a device that dialled a pickup code. rest is
// what follows the code: an extension's number, or nothing.
func (e *Engine) pickup(c *Call, from User, dialled, rest string) {
	c.rec.To = Party{Number: dialled}
	ctx, cancel := e.command()
	defer cancel()
	refused := false
	var target *Call
	if rest != "" {
		dest, err := e.cfg.Directory.ResolveNumber(ctx, rest)
		if err == nil && dest.Kind == DestinationExtension {
			c.rec.To = Party{UserID: dest.User.ID, Extension: dest.User.Extension, Name: dest.User.Name, Number: dialled}
			if t := e.ringingAt(dest.User.ID, from.ID); t != nil {
				if e.cfg.Pickup.allowed(ctx, from, dest.User) {
					target = t
				} else {
					refused = true
				}
			}
		}
	} else {
		target = e.groupPickup(ctx, from)
	}
	if target == nil || !e.takeOver(c, target) {
		c.publish(LiveCallStarted)
		if refused {
			c.End(OutcomePickupRefused, EndedBySystem, asterisk.CauseRejected)
		} else {
			c.End(OutcomeNothingToPickUp, EndedBySystem, asterisk.CauseUnallocated)
		}
	}
}

// ringingAt returns the call that has rung longest at a device of the
// extension userID, leaving out calls the picker made itself.
func (e *Engine) ringingAt(userID, pickerID string) *Call {
	for _, t := range e.order {
		if !pickable(t, pickerID) {
			continue
		}
		for _, l := range t.legs {
			if ringingLeg(l) && l.Device.UserID == userID {
				return t
			}
		}
	}
	return nil
}

// groupPickup returns the call that has rung longest at an extension the
// picker may pick up.
func (e *Engine) groupPickup(ctx context.Context, picker User) *Call {
	decided := map[string]bool{}
	for _, t := range e.order {
		if !pickable(t, picker.ID) {
			continue
		}
		for _, l := range t.legs {
			id := l.Device.UserID
			if !ringingLeg(l) || id == "" || id == picker.ID {
				continue
			}
			ok, seen := decided[id]
			if !seen {
				target, err := e.cfg.Directory.User(ctx, id)
				ok = err == nil && e.cfg.Pickup.allowed(ctx, picker, target)
				decided[id] = ok
			}
			if ok {
				return t
			}
		}
	}
	return nil
}

// pickable reports whether a call rings and someone else than the picker
// made it.
func pickable(t *Call, pickerID string) bool {
	return !t.ended && !t.precall && t.state == CallRinging && t.app != nil && t.rec.From.UserID != pickerID
}

func ringingLeg(l *Leg) bool {
	return l.Role == RoleCallee && !l.Gone && l.State != LegUp && l.Device.ID != ""
}

// takeOver moves the caller's channel of c into the ringing call t and
// connects it there. c was never published or saved, so it disappears.
// It reports false when the channel could not be answered; c is then
// still the device's call.
func (e *Engine) takeOver(c *Call, t *Call) bool {
	leg := c.caller
	err := c.Do("answer pickup", func(ctx context.Context, p asterisk.Port) error {
		return p.Answer(ctx, leg.Channel)
	})
	if err != nil {
		return false
	}
	delete(e.calls, c.ID)
	for i, oc := range e.order {
		if oc == c {
			e.order = append(e.order[:i:i], e.order[i+1:]...)
			break
		}
	}
	c.ended = true
	leg.Role = RolePickup
	leg.State = LegNew
	t.addLeg(leg)
	leg.up(e.now())
	t.syncLeg(leg)
	t.pickedUp = true
	t.Logger().Info("picked up", "device", leg.Device.ID, "extension", leg.Device.UserID)
	t.Connect(leg)
	return true
}
