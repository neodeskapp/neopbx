package engine

import (
	"context"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
)

// The prompts the engine plays to a caller before it refuses a call, keys
// of the prompt catalogue (docs/prompts.md).
const (
	// PromptNoRoute: no outbound rule takes the number, or no trunk of it
	// may be used.
	PromptNoRoute = "error.call_failed"
	// PromptBarred: the extension may not call such numbers, or the
	// number is blocked or lies in a refused range.
	PromptBarred = "error.number_blocked"
	// PromptUnknown: the number is no internal number and no phone
	// number.
	PromptUnknown = "error.not_in_service"
	// PromptEmergencyNoRoute: an emergency call that no trunk took.
	PromptEmergencyNoRoute = "emergency.no_route"
)

// Announcements resolves a prompt of the catalogue to the media a call's
// caller hears, in the call's language. The engine calls it from its
// loop, so it must answer from memory. Nil media plays nothing.
type Announcements interface {
	Media(c *Call, prompt string) []string
}

// AnnouncementsFunc is Announcements as a function.
type AnnouncementsFunc func(c *Call, prompt string) []string

// Media calls f.
func (f AnnouncementsFunc) Media(c *Call, prompt string) []string { return f(c, prompt) }

// refusalLimit is the longest a refusal plays before the call ends anyway.
const refusalLimit = 20 * time.Second

// SegmentRefusal is the journal segment of a refusal's announcement; its
// result is the prompt's key.
const SegmentRefusal = "refusal"

// Refuse ends a call from a device that the engine refuses, after it told
// the caller why: the phone gets early media (183 with audio) and hears
// the prompt, then the call ends with the outcome and the cause, which
// the phone shows as before (#276). Without Config.Announcements, for a
// call from a trunk, or when the prompt does not resolve, it ends at once.
func (c *Call) Refuse(outcome Outcome, cause asterisk.Cause, prompt string) {
	a := c.e.cfg.Announcements
	if a == nil || prompt == "" || c.caller == nil || c.caller.Device.ID == "" || c.caller.Gone || c.caller.State == LegUp {
		c.End(outcome, EndedBySystem, cause)
		return
	}
	media := a.Media(c, prompt)
	if len(media) == 0 {
		c.End(outcome, EndedBySystem, cause)
		return
	}
	c.Enter(&refusal{outcome: outcome, cause: cause, prompt: prompt, media: media})
}

// refusal plays a prompt as early media and then ends the call.
type refusal struct {
	outcome  Outcome
	cause    asterisk.Cause
	prompt   string
	media    []string
	playback asterisk.PlaybackID
}

func (r *refusal) Name() string { return "refusal" }

func (r *refusal) Enter(c *Call) {
	caller := c.caller.Channel
	if err := c.Do("send progress", func(ctx context.Context, p asterisk.Port) error { return p.Progress(ctx, caller) }); err != nil {
		r.end(c)
		return
	}
	c.openSegment(SegmentRefusal, c.caller.Device.ExtensionID, c.caller.Device.ID)
	id, err := c.Play(c.caller, r.media...)
	if err != nil {
		r.end(c)
		return
	}
	r.playback = id
	c.After("refusal", refusalLimit)
}

func (r *refusal) Event(c *Call, leg *Leg, ev asterisk.Event) {
	if f, ok := ev.(asterisk.PlaybackFinished); ok && f.Playback.ID == r.playback {
		r.end(c)
		return
	}
	// A caller who hangs up during the prompt keeps the call's outcome.
	if leg == c.caller && c.caller.Gone {
		r.end(c)
	}
}

func (r *refusal) Timer(c *Call, name string) {
	if name == "refusal" {
		r.end(c)
	}
}

func (r *refusal) Leave(c *Call) {}

func (r *refusal) end(c *Call) {
	if c.ended {
		return
	}
	c.closeSegment(r.prompt)
	c.End(r.outcome, EndedBySystem, r.cause)
}
