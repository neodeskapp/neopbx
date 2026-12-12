package fake

import (
	"fmt"
	"sort"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/astconf"
)

// The fake has no dialplan. For fax, a test plays the dialplan helpers
// itself: Continue leaves the channel outside the application (where it
// went is InDialplan), SetDialplanVars sets what the helper sets, and
// ReturnToApp brings the channel back as the helper's Stasis() does.
// FaxTone plays a fax machine's calling tone for fax detection.

// InDialplan returns where a channel the engine sent out of the
// application went, and false while it is in the application or gone.
func (f *Fake) InDialplan(id asterisk.ChannelID) (asterisk.DialplanTarget, bool) {
	f.mu.Lock()
	defer f.mu.Unlock()
	c, ok := f.channels[id]
	if !ok || c.destroyed || c.inApp {
		return asterisk.DialplanTarget{}, false
	}
	return c.dialplan, true
}

// SetDialplanVars sets channel variables as the dialplan does, with a
// ChannelVarset for each while the application watches the channel.
func (f *Fake) SetDialplanVars(id asterisk.ChannelID, vars map[string]string) error {
	f.mu.Lock()
	defer f.mu.Unlock()
	c, ok := f.channels[id]
	if !ok || c.destroyed {
		return fmt.Errorf("fake: no channel %s", id)
	}
	names := make([]string, 0, len(vars))
	for n := range vars {
		names = append(names, n)
	}
	sort.Strings(names)
	for _, n := range names {
		c.vars[n] = vars[n]
		ch := c.Channel
		f.emitLocked(asterisk.ChannelVarset{At: f.at(), Channel: &ch, Variable: n, Value: vars[n]})
	}
	return nil
}

// ReturnToApp sets vars on a channel outside the application and brings
// it back into the application with args.
func (f *Fake) ReturnToApp(id asterisk.ChannelID, args []string, vars map[string]string) error {
	if err := f.SetDialplanVars(id, vars); err != nil {
		return err
	}
	f.mu.Lock()
	defer f.mu.Unlock()
	c := f.channels[id]
	if c.inApp {
		return fmt.Errorf("fake: channel %s is in the application", id)
	}
	f.enterAppLocked(c, args)
	return nil
}

func (f *Fake) enterAppLocked(c *channel, args []string) {
	c.dialplan = asterisk.DialplanTarget{}
	c.inApp = true
	c.subs++
	delete(f.quiet, c.ID)
	f.emitLocked(asterisk.StasisStart{At: f.at(), Channel: c.Channel, Args: append([]string(nil), args...)})
}

// FaxTone plays a fax machine's calling tone on a channel. With fax
// detection on (FAXOPT(faxdetect) set and not "no"), the channel leaves
// the application and comes back with astconf.FaxDetectedArg, as the
// "fax" extension of the trunks' context makes it, in the order Asterisk
// 24 sends it: a ChannelVarset of FAXEXTEN (the number it was called
// on), ChannelLeftBridge when it was in a bridge, PlaybackFinished for a
// playback on it, RecordingFinished for a recording of it (the file is
// kept), StasisEnd, then StasisStart. It works in every state
// of the call: ringing, in a bridge, during a playback. It reports
// whether detection was on.
func (f *Fake) FaxTone(id asterisk.ChannelID) bool {
	f.mu.Lock()
	defer f.mu.Unlock()
	c, ok := f.channels[id]
	if !ok || c.destroyed || !c.inApp {
		return false
	}
	if v := c.vars["FAXOPT(faxdetect)"]; v == "" || v == "no" {
		return false
	}
	f.recordLocked("fax detected %s", id)
	delete(c.vars, "FAXOPT(faxdetect)")
	c.vars["FAXEXTEN"] = c.Dialplan.Extension
	ch := c.Channel
	f.emitLocked(asterisk.ChannelVarset{At: f.at(), Channel: &ch, Variable: "FAXEXTEN", Value: c.Dialplan.Extension})
	if c.bridge != "" {
		f.leaveBridgeLocked(c)
	}
	for pid, p := range f.playbacks {
		if p.channel == c.ID {
			f.finishPlaybackLocked(pid, asterisk.PlaybackDone)
		}
	}
	// A recording of the channel ends with the jump and keeps its file,
	// as Asterisk's does when the channel leaves Stasis.
	for name, r := range f.recordings {
		if r.channel == c.ID {
			f.finishRecordingLocked(name, asterisk.RecordingStateDone)
		}
	}
	f.leaveAppLocked(c)
	f.enterAppLocked(c, []string{astconf.FaxDetectedArg})
	return true
}

// HangUpRunningHandler hangs up a channel outside the application as its
// far end does, while a hangup handler sets vars: ChannelHangupRequest,
// a ChannelVarset per variable, then ChannelDestroyed, the order Asterisk
// sends them in.
func (f *Fake) HangUpRunningHandler(id asterisk.ChannelID, vars map[string]string) error {
	f.mu.Lock()
	c, ok := f.channels[id]
	if !ok || c.destroyed {
		f.mu.Unlock()
		return fmt.Errorf("fake: no channel %s", id)
	}
	f.emitLocked(asterisk.ChannelHangupRequest{At: f.at(), Channel: c.Channel, Cause: asterisk.CauseNormal})
	f.mu.Unlock()
	if err := f.SetDialplanVars(id, vars); err != nil {
		return err
	}
	f.mu.Lock()
	defer f.mu.Unlock()
	f.hangupLocked(c, asterisk.CauseNormal, false)
	return nil
}
