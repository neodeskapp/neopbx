package engine

import "github.com/neodeskapp/neopbx/neopbx-server/asterisk"

// holdEvent follows a phone that puts its call on hold or takes it off
// again: the leg is marked and the live state hears call.held or
// call.resumed. Asterisk plays the music on hold through the bridge; the
// application still gets the event after this.
func (c *Call) holdEvent(leg *Leg, ev asterisk.Event) {
	var held bool
	switch ev.(type) {
	case asterisk.ChannelHold:
		held = true
	case asterisk.ChannelUnhold:
	default:
		return
	}
	if c.ended || leg.Gone || leg.Held == held {
		return
	}
	leg.Held = held
	if held {
		c.publish(LiveCallHeld)
		return
	}
	c.publish(LiveCallResumed)
}

// onHold reports whether a leg of the call that is still there holds it.
func (c *Call) onHold() bool {
	for _, l := range c.legs {
		if l.Held && !l.Gone {
			return true
		}
	}
	return false
}
