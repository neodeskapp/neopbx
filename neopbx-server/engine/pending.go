package engine

import (
	"context"
	"errors"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
)

// Answering a specific pending call on a waking device (#654).
//
// A sleeping phone app woken for one pending call registers over SIP and
// asks to answer that exact call by id. The engine verifies that the
// device belongs to the extension and is authorized for this ringing call
// (either offered a wake for it, or the extension currently has a ringing
// leg on it), then dials only that device with TakeHeader set to the call
// id so the app answers it automatically without touching any other call
// ringing at the same extension.
//
// Desk phones and the web caller keep directed pickup (*20*<ext>) as it is.

var (
	// ErrCallNotRinging: the call is no longer ringing (already answered or ended).
	ErrCallNotRinging = errors.New("engine: the call is not ringing")
	// ErrAnswerInProgress: this device already rings for the call.
	ErrAnswerInProgress = errors.New("engine: this device is already answering the call")
)

// AnswerPendingRequest asks the engine to ring one registered device of
// ExtensionID so it can take the exact ringing call CallID.
type AnswerPendingRequest struct {
	CallID      string
	ExtensionID string
	DeviceID    string
	// Timeout is how long the device rings; zero takes the extension's ring time.
	Timeout time.Duration
}

// AnswerPendingState is returned once the engine starts ringing the device.
type AnswerPendingState struct {
	CallID       string
	ExtensionID  string
	DepartmentID string
	DeviceID     string
	State        string
	StartedAt    time.Time
}

type pendingAnswer struct {
	deviceID string
	leg      *Leg
	ring     *timer
	started  time.Time
}

// AnswerPending dials req.DeviceID with TakeHeader so a woken app device
// takes the exact pending call req.CallID, even when several calls ring at
// req.ExtensionID at once.
func (e *Engine) AnswerPending(ctx context.Context, req AnswerPendingRequest) (AnswerPendingState, error) {
	var st AnswerPendingState
	err := e.inLoop(ctx, func() error {
		c, ok := e.calls[req.CallID]
		if !ok || c.ended {
			return ErrCallNotFound
		}
		var err error
		st, err = c.startPendingAnswer(req)
		return err
	})
	return st, err
}

func (c *Call) startPendingAnswer(req AnswerPendingRequest) (AnswerPendingState, error) {
	if c.ended || c.precall || c.MonitorOf() != nil {
		return AnswerPendingState{}, ErrCallNotFound
	}
	if req.ExtensionID == "" || req.DeviceID == "" {
		return AnswerPendingState{}, ErrDeviceNotMine
	}
	if c.rec.Emergency || c.rec.From.ExtensionID == req.ExtensionID {
		return AnswerPendingState{}, ErrNotParty
	}

	ctx, cancel := c.e.command()
	devices, err := c.Directory().Devices(ctx, req.ExtensionID)
	cancel()
	if err != nil {
		return AnswerPendingState{}, err
	}
	var dev *Device
	for i := range devices {
		if devices[i].ID == req.DeviceID {
			dev = &devices[i]
			break
		}
	}
	if dev == nil {
		return AnswerPendingState{}, ErrDeviceNotMine
	}

	if c.state == CallTalking {
		if partyLegOf(c, req.ExtensionID) != nil || (c.rec.AnsweredBy != nil && c.rec.AnsweredBy.ExtensionID == req.ExtensionID) {
			return AnswerPendingState{}, ErrCallNotRinging
		}
		return AnswerPendingState{}, ErrNotParty
	}
	if c.state == CallEnded || c.app == nil {
		return AnswerPendingState{}, ErrCallNotFound
	}
	if c.heldGiveUp != nil {
		// The ring time is over and the call waits only for the phones
		// that pressed Answer in time; a later one would keep it ringing.
		return AnswerPendingState{}, ErrCallNotRinging
	}

	// Device authorization: either this specific device holds an active wake
	// offer for this call, or this call currently has a ringing callee leg on
	// the person's extension.
	authorized := false
	if wd, ok := c.wakeDevices[dev.ID]; ok && wd.ExtensionID == req.ExtensionID {
		authorized = true
	}
	alreadyRinging := false
	for _, l := range c.legs {
		if ringingLeg(l) && l.Device.ExtensionID == req.ExtensionID {
			authorized = true
			if l.Device.ID == dev.ID {
				alreadyRinging = true
			}
		}
	}
	if !authorized {
		return AnswerPendingState{}, ErrNotParty
	}
	if alreadyRinging {
		return AnswerPendingState{}, ErrAnswerInProgress
	}
	for _, pa := range c.pendingAnswers {
		if pa.deviceID == dev.ID && !pa.leg.Gone {
			return AnswerPendingState{}, ErrAnswerInProgress
		}
	}

	if known, _ := endpointState(c, *dev); !known {
		return AnswerPendingState{}, ErrDeviceOffline
	}

	timeout := req.Timeout
	if timeout <= 0 {
		uctx, ucancel := c.e.command()
		if u, err := c.Directory().Extension(uctx, req.ExtensionID); err == nil && u.RingTimeout > 0 {
			timeout = u.RingTimeout
		}
		ucancel()
	}
	if timeout <= 0 {
		timeout = c.e.cfg.RingTimeout
	}

	shown := c.shownParty(c.caller)
	vars := map[string]string{"PJSIP_HEADER(add," + TakeHeader + ")": c.ID}
	leg, err := c.dialAs(*dev, timeout, vars, &shown)
	if err != nil {
		c.dropLeg(leg)
		return AnswerPendingState{}, ErrDeviceOffline
	}
	leg.Role = RolePickup
	c.syncLeg(leg)

	now := c.e.now()
	pa := &pendingAnswer{deviceID: dev.ID, leg: leg, started: now}
	if c.pendingAnswers == nil {
		c.pendingAnswers = make(map[*Leg]*pendingAnswer)
	}
	c.pendingAnswers[leg] = pa
	pa.ring = c.e.after(timeout, func() {
		pa.ring = nil
		if c.pendingAnswers[leg] != pa || c.ended {
			return
		}
		delete(c.pendingAnswers, leg)
		if !leg.Gone {
			c.Hangup(leg, asterisk.CauseNormal, LegNoAnswer)
		}
		c.releaseGiveUp()
		c.saveIfDirty()
	})
	c.Logger().Info("answering pending call", "device", dev.ID, "extension", req.ExtensionID)
	return AnswerPendingState{
		CallID:       c.ID,
		ExtensionID:  req.ExtensionID,
		DepartmentID: c.rec.DepartmentID,
		DeviceID:     dev.ID,
		State:        MoveRinging,
		StartedAt:    now,
	}, nil
}

// pendingAnswerEvent handles ARI events for a leg dialed by AnswerPending.
func (c *Call) pendingAnswerEvent(pa *pendingAnswer, _ asterisk.Event) {
	leg := pa.leg
	if leg.State == LegUp && !leg.Gone {
		c.cancelTimer(&pa.ring)
		delete(c.pendingAnswers, leg)
		if c.ended || c.state == CallTalking || c.state == CallEnded || c.app == nil {
			c.Hangup(leg, asterisk.CauseAnsweredElsewhere, LegAnsweredElsewhere)
			return
		}
		c.abortPendingAnswers(leg, true)
		leg.up(c.e.now())
		c.syncLeg(leg)
		c.pickedUp = true
		c.Logger().Info("answered pending call", "device", leg.Device.ID, "extension", leg.Device.ExtensionID)
		if p, ok := c.app.(Pickable); ok {
			p.PickedUp(c, leg)
			return
		}
		c.Connect(leg)
		return
	}
	if !leg.Gone && leg.DialStatus.Final() && leg.DialStatus != asterisk.DialAnswer {
		c.Hangup(leg, asterisk.CauseNormal, resultFor(leg))
	}
	if leg.Gone {
		c.cancelTimer(&pa.ring)
		delete(c.pendingAnswers, leg)
		c.releaseGiveUp()
	}
}

// heldGiveUp is the give-up of an application that waits for a pending
// answer. The person pressed Answer on a woken phone, which then starts,
// registers and answers the leg AnswerPending dialed: seconds a phone
// needs, which may run past the ring time. A "no answer" then waits for
// that leg (as long as its own ring time at most) instead of sending the
// call on to voicemail or a forward while the phone connects (#929). The
// application's other devices ring on meanwhile.
type heldGiveUp struct {
	outcome Outcome
	cause   asterisk.Cause
}

// answerPending reports whether a leg AnswerPending dialed still rings.
func (c *Call) answerPending() bool {
	for leg := range c.pendingAnswers {
		if !leg.Gone {
			return true
		}
	}
	return false
}

// releaseGiveUp gives up as the application asked once no pending answer
// is left: the woken phone did not answer in its time.
func (c *Call) releaseGiveUp() {
	g := c.heldGiveUp
	if g == nil || c.ended || c.answerPending() {
		return
	}
	c.heldGiveUp = nil
	c.GiveUp(g.outcome, g.cause)
}

// abortPendingAnswers cancels any in-flight AnswerPending dials except winner.
func (c *Call) abortPendingAnswers(winner *Leg, answered bool) {
	if len(c.pendingAnswers) == 0 {
		return
	}
	cause, result := asterisk.CauseNormal, LegCancelled
	if answered {
		cause, result = asterisk.CauseAnsweredElsewhere, LegAnsweredElsewhere
	}
	for leg, pa := range c.pendingAnswers {
		if leg == winner {
			continue
		}
		c.cancelTimer(&pa.ring)
		delete(c.pendingAnswers, leg)
		if !leg.Gone {
			c.Hangup(leg, cause, result)
		}
	}
}

// abortPendingAnswersFor cancels in-flight AnswerPending dials for specific device ids.
func (c *Call) abortPendingAnswersFor(deviceIDs []string, declined bool) {
	if len(c.pendingAnswers) == 0 || len(deviceIDs) == 0 {
		return
	}
	stop := make(map[string]bool, len(deviceIDs))
	for _, id := range deviceIDs {
		stop[id] = true
	}
	cause, result := asterisk.CauseNormal, LegCancelled
	if declined {
		cause, result = asterisk.CauseAnsweredElsewhere, LegDeclinedElsewhere
	}
	for leg, pa := range c.pendingAnswers {
		if !stop[pa.deviceID] {
			continue
		}
		c.cancelTimer(&pa.ring)
		delete(c.pendingAnswers, leg)
		if !leg.Gone {
			c.Hangup(leg, cause, result)
		}
	}
}
