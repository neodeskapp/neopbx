package engine

import (
	"context"
	"errors"
	"fmt"
)

// ErrNotWaiting is returned by Divert for a call that is answered by a
// person: such a call is transferred, not diverted.
var ErrNotWaiting = errors.New("engine: the call does not wait to be answered")

// Waiting reports whether a call waits for someone to take it: it rings,
// or its caller waits in a queue or another application that holds the
// caller without a person on the line.
func (c *Call) waiting() bool {
	if c.ended || c.rec.Emergency || c.precall || c.caller == nil || c.caller.Gone {
		return false
	}
	return c.state == CallRinging || (c.state == CallRouting && c.app != nil)
}

// Divert sends a call that waits to be answered (it rings, or waits in a
// queue) to number, as the receptionist's switchboard does: the number is
// resolved like one byExtensionID dials, with its rights, and the call
// leaves where it waited. A divert to the receptionist's own number is
// how the switchboard picks a call up. Emergency calls are never
// diverted.
func (e *Engine) Divert(ctx context.Context, callID, number, byExtensionID string) error {
	out := make(chan error, 1)
	if !e.post(func() {
		c, ok := e.calls[callID]
		if !ok || c.ended {
			out <- ErrCallNotFound
			return
		}
		err := c.divert(number, byExtensionID)
		e.saveDirty()
		out <- err
	}) {
		return ErrStopped
	}
	select {
	case err := <-out:
		return err
	case <-ctx.Done():
		return ctx.Err()
	case <-e.done:
		return ErrStopped
	}
}

func (c *Call) divert(number, byExtensionID string) error {
	if !c.waiting() {
		return ErrNotWaiting
	}
	ctx, cancel := c.e.command()
	defer cancel()
	u, err := c.Directory().Extension(ctx, byExtensionID)
	if err != nil {
		return fmt.Errorf("%w: %v", ErrTransferRefused, err)
	}
	routing, err := c.e.routing(ctx)
	if err != nil {
		return fmt.Errorf("%w: %v", ErrTransferRefused, err)
	}
	d, err := Decide(ctx, c.Directory(), routing, u, Device{ExtensionID: u.ID}, number, false)
	if err != nil {
		return fmt.Errorf("%w: %v", ErrTransferRefused, err)
	}
	var app Application
	switch d.Kind {
	case DecideInternal:
		if c.caller.Device.ExtensionID != "" && d.Destination.Kind == DestinationExtension && d.Destination.Extension.ID == c.caller.Device.ExtensionID {
			// Back to the caller itself.
			return ErrTransferRefused
		}
		app = c.e.cfg.Route(c, d.Destination)
	case DecideOutbound:
		app = newOutboundDial(d, false)
	}
	if app == nil {
		return ErrTransferRefused
	}
	c.closeSegment("diverted")
	c.state = CallRouting
	if d.Kind == DecideInternal {
		c.dest = d.Destination
		if d.Destination.Kind == DestinationExtension {
			x := d.Destination.Extension
			c.rec.To = Party{ExtensionID: x.ID, Extension: x.Number, Name: x.Name, Number: d.Dialled}
		}
	}
	c.Logger().Info("diverted", "by", byExtensionID, "number", number, "kind", d.Kind)
	c.publish(LiveCallChanged)
	c.Enter(app)
	return nil
}
