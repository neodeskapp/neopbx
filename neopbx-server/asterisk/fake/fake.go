// Package fake is an Asterisk in memory. It implements asterisk.Port with
// a clock the test controls, and scripted phones that ring, answer, are
// busy, cannot be reached, hang up and send DTMF.
//
// The fake keeps the rules Asterisk keeps: a channel is in at most one
// bridge, a destroyed channel gives asterisk.ErrNotFound, a channel that
// left the application gives asterisk.ErrNotInApplication, and events
// come in the order Asterisk sends them (for a hangup: ChannelHangupRequest,
// ChannelLeftBridge, StasisEnd, ChannelDestroyed).
//
// It records every operation the engine called (Actions), so a test can
// assert on what the engine did, and it can drop the connection
// (Disconnect, Reconnect) to test what the engine does when Asterisk is
// gone for a while.
//
// Operations the fake does not model return asterisk.ErrNotImplemented:
// Redirect and ExternalMedia.
package fake

import (
	"context"
	"fmt"
	"sort"
	"strings"
	"sync"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
	"github.com/neodeskapp/neopbx/neopbx-server/internal/clock"
)

// EventBuffer is the size of the event channel. The fake panics when it is
// full, because that means nobody reads the events.
const EventBuffer = 4096

// Fake is an Asterisk in memory. Make one with New.
type Fake struct {
	mu        sync.Mutex
	clock     clock.Clock
	events    chan asterisk.Event
	connected bool

	seq        int
	channels   map[asterisk.ChannelID]*channel
	bridges    map[asterisk.BridgeID]*bridge
	playbacks  map[asterisk.PlaybackID]*playback
	recordings map[string]*recording
	phones     map[string]*Phone
	devices    map[string]asterisk.DeviceState
	mailboxes  map[string]asterisk.MailboxState
	actions    []string
	reloads    []string

	// MediaLength is how long each media URI of a playback plays.
	mediaLength time.Duration
}

// Options configure a Fake.
type Options struct {
	// MediaLength is how long each media URI of a playback plays. The
	// default is two seconds.
	MediaLength time.Duration
}

// New returns a connected fake that uses clk for every delay.
func New(clk clock.Clock, opts Options) *Fake {
	if opts.MediaLength <= 0 {
		opts.MediaLength = 2 * time.Second
	}
	return &Fake{
		clock:       clk,
		events:      make(chan asterisk.Event, EventBuffer),
		connected:   true,
		channels:    map[asterisk.ChannelID]*channel{},
		bridges:     map[asterisk.BridgeID]*bridge{},
		playbacks:   map[asterisk.PlaybackID]*playback{},
		recordings:  map[string]*recording{},
		phones:      map[string]*Phone{},
		devices:     map[string]asterisk.DeviceState{},
		mailboxes:   map[string]asterisk.MailboxState{},
		mediaLength: opts.MediaLength,
	}
}

var _ asterisk.Port = (*Fake)(nil)

type channel struct {
	asterisk.Channel
	inApp     bool
	bridge    asterisk.BridgeID
	phone     *Phone
	outgoing  bool
	dialing   bool // dial started and not finished
	caller    asterisk.ChannelID
	timers    []clock.Timer
	vars      map[string]string
	held      bool
	muted     asterisk.Direction
	moh       string
	ringing   bool // the far end hears ringing from us (Ring)
	snoopOf   asterisk.ChannelID
	spy       asterisk.Direction
	whisper   asterisk.Direction
	dialplan  asterisk.DialplanTarget
	destroyed bool
}

type bridge struct {
	asterisk.Bridge
	moh string
}

type playback struct {
	asterisk.Playback
	channel asterisk.ChannelID
	bridge  asterisk.BridgeID
	timer   clock.Timer
}

type recording struct {
	asterisk.Recording
	channel asterisk.ChannelID
	bridge  asterisk.BridgeID
	started time.Time
	timer   clock.Timer
}

// Events returns the event stream.
func (f *Fake) Events() <-chan asterisk.Event { return f.events }

// Pending returns the number of events nobody has read yet.
func (f *Fake) Pending() int { return len(f.events) }

// emitLocked sends an event, or drops it while the connection is down.
func (f *Fake) emitLocked(ev asterisk.Event) {
	if !f.connected {
		return
	}
	select {
	case f.events <- ev:
	default:
		panic("fake: event buffer full, nobody reads Events")
	}
}

func (f *Fake) at() asterisk.At { return asterisk.At{At: f.clock.Now()} }

// recordLocked adds an operation to the action log.
func (f *Fake) recordLocked(format string, args ...any) {
	f.actions = append(f.actions, fmt.Sprintf(format, args...))
}

// Actions returns every operation the port's user called, in order, as
// lines such as "answer 1765.1" or "hangup c-2 answered_elsewhere".
func (f *Fake) Actions() []string {
	f.mu.Lock()
	defer f.mu.Unlock()
	return append([]string(nil), f.actions...)
}

// Did reports whether an action that starts with prefix was recorded.
func (f *Fake) Did(prefix string) bool {
	for _, a := range f.Actions() {
		if strings.HasPrefix(a, prefix) {
			return true
		}
	}
	return false
}

// Count returns how many recorded actions start with prefix.
func (f *Fake) Count(prefix string) int {
	n := 0
	for _, a := range f.Actions() {
		if strings.HasPrefix(a, prefix) {
			n++
		}
	}
	return n
}

// Disconnect drops the connection: the stream gets ConnectionLost, events
// until Reconnect are lost, and operations return asterisk.ErrUnavailable.
// Phones and channels go on as before.
func (f *Fake) Disconnect() {
	f.mu.Lock()
	defer f.mu.Unlock()
	if !f.connected {
		return
	}
	f.emitLocked(asterisk.ConnectionLost{At: f.at(), Err: fmt.Errorf("fake: connection dropped")})
	f.connected = false
}

// Reconnect restores the connection; the stream gets ConnectionRestored.
func (f *Fake) Reconnect() {
	f.mu.Lock()
	defer f.mu.Unlock()
	if f.connected {
		return
	}
	f.connected = true
	f.emitLocked(asterisk.ConnectionRestored{At: f.at()})
}

// Leftovers lists the channels, bridges, playbacks and recordings that
// still exist, one line each. A finished call leaves none.
func (f *Fake) Leftovers() []string {
	f.mu.Lock()
	defer f.mu.Unlock()
	var out []string
	for id, c := range f.channels {
		out = append(out, fmt.Sprintf("channel %s %s %s", id, c.Name, c.State))
	}
	for id, b := range f.bridges {
		out = append(out, fmt.Sprintf("bridge %s with %v", id, b.Channels))
	}
	for id := range f.playbacks {
		out = append(out, fmt.Sprintf("playback %s", id))
	}
	for name := range f.recordings {
		out = append(out, fmt.Sprintf("recording %s", name))
	}
	sort.Strings(out)
	return out
}

// ChannelState returns a channel's state and whether it exists.
func (f *Fake) ChannelState(id asterisk.ChannelID) (asterisk.ChannelState, bool) {
	f.mu.Lock()
	defer f.mu.Unlock()
	c, ok := f.channels[id]
	if !ok {
		return "", false
	}
	return c.State, true
}

// BridgeOf returns the bridge a channel is in, or "".
func (f *Fake) BridgeOf(id asterisk.ChannelID) asterisk.BridgeID {
	f.mu.Lock()
	defer f.mu.Unlock()
	if c, ok := f.channels[id]; ok {
		return c.bridge
	}
	return ""
}

// DeviceState returns a device state set through the port.
func (f *Fake) DeviceState(name string) asterisk.DeviceState {
	f.mu.Lock()
	defer f.mu.Unlock()
	return f.devices[name]
}

// Mailbox returns a mailbox state set through the port.
func (f *Fake) Mailbox(name string) (asterisk.MailboxState, bool) {
	f.mu.Lock()
	defer f.mu.Unlock()
	m, ok := f.mailboxes[name]
	return m, ok
}

// Reloads returns the modules reloaded through the port, in order.
func (f *Fake) Reloads() []string {
	f.mu.Lock()
	defer f.mu.Unlock()
	return append([]string(nil), f.reloads...)
}

// check returns the error every operation gives while disconnected.
func (f *Fake) checkLocked(ctx context.Context, op string) error {
	if err := ctx.Err(); err != nil {
		return &asterisk.Error{Op: op, Kind: asterisk.ErrUnavailable, Err: err}
	}
	if !f.connected {
		return &asterisk.Error{Op: op, Kind: asterisk.ErrUnavailable, Message: "not connected"}
	}
	return nil
}

// controlLocked finds a channel the application controls.
func (f *Fake) controlLocked(ctx context.Context, op string, id asterisk.ChannelID) (*channel, error) {
	if err := f.checkLocked(ctx, op); err != nil {
		return nil, err
	}
	c, ok := f.channels[id]
	if !ok {
		return nil, &asterisk.Error{Op: op, Kind: asterisk.ErrNotFound, Status: 404, Message: "Channel not found"}
	}
	if !c.inApp {
		return nil, &asterisk.Error{Op: op, Kind: asterisk.ErrNotInApplication, Status: 409, Message: "Channel not in Stasis application"}
	}
	return c, nil
}

func (f *Fake) newIDLocked() asterisk.ChannelID {
	f.seq++
	return asterisk.ChannelID(fmt.Sprintf("%d.%d", f.clock.Now().Unix(), f.seq))
}

func (f *Fake) channelNameLocked(endpoint string) string {
	f.seq++
	return fmt.Sprintf("%s-%08x", endpoint, f.seq)
}

// afterLocked runs fn under the lock after d, tied to the channel so it
// is dropped when the channel goes. A zero d runs fn at once.
func (f *Fake) afterLocked(c *channel, d time.Duration, fn func()) {
	if d <= 0 {
		fn()
		return
	}
	t := f.clock.AfterFunc(d, func() {
		f.mu.Lock()
		defer f.mu.Unlock()
		if c.destroyed {
			return
		}
		fn()
	})
	c.timers = append(c.timers, t)
}

func (f *Fake) snapshotLocked(id asterisk.ChannelID) *asterisk.Channel {
	if c, ok := f.channels[id]; ok {
		ch := c.Channel
		return &ch
	}
	return nil
}

func (f *Fake) setStateLocked(c *channel, s asterisk.ChannelState) {
	if c.State == s {
		return
	}
	c.State = s
	f.emitLocked(asterisk.ChannelStateChange{At: f.at(), Channel: c.Channel})
}

// hangupLocked ends a channel with Asterisk's order of events.
func (f *Fake) hangupLocked(c *channel, cause asterisk.Cause, soft bool) {
	if c.destroyed {
		return
	}
	if c.dialing {
		c.dialing = false
		status := asterisk.DialCancel
		switch cause {
		case asterisk.CauseBusy, asterisk.CauseRejected:
			status = asterisk.DialBusy
		case asterisk.CauseNoAnswer:
			status = asterisk.DialNoAnswer
		case asterisk.CauseNoUserResponse, asterisk.CauseSubscriberAbsent:
			status = asterisk.DialUnavailable
		case asterisk.CauseCongestion:
			status = asterisk.DialCongestion
		}
		if soft {
			status = asterisk.DialCancel
		}
		f.emitLocked(asterisk.Dial{At: f.at(), Caller: f.snapshotLocked(c.caller), Peer: c.Channel, Status: status})
	}
	f.emitLocked(asterisk.ChannelHangupRequest{At: f.at(), Channel: c.Channel, Cause: cause, Soft: soft})
	c.destroyed = true
	for _, t := range c.timers {
		t.Stop()
	}
	c.timers = nil
	if c.bridge != "" {
		f.leaveBridgeLocked(c)
	}
	for id, p := range f.playbacks {
		if p.channel == c.ID {
			f.finishPlaybackLocked(id, asterisk.PlaybackDone)
		}
	}
	for name, r := range f.recordings {
		if r.channel == c.ID {
			f.finishRecordingLocked(name, asterisk.RecordingStateDone)
		}
	}
	if c.inApp {
		c.inApp = false
		f.emitLocked(asterisk.StasisEnd{At: f.at(), Channel: c.Channel})
	}
	delete(f.channels, c.ID)
	if c.phone != nil {
		c.phone.dropLocked(c.ID)
	}
	f.emitLocked(asterisk.ChannelDestroyed{At: f.at(), Channel: c.Channel, Cause: cause, CauseText: causeText(cause)})
	// Snoop channels end with the channel they snoop on.
	for _, s := range f.channels {
		if s.snoopOf == c.ID {
			f.hangupLocked(s, asterisk.CauseNormal, false)
		}
	}
}

func causeText(c asterisk.Cause) string {
	switch c {
	case asterisk.CauseNormal:
		return "Normal Clearing"
	case asterisk.CauseBusy:
		return "User busy"
	case asterisk.CauseNoAnswer:
		return "No answer"
	case asterisk.CauseNoUserResponse:
		return "No user responding"
	case asterisk.CauseSubscriberAbsent:
		return "Subscriber absent"
	case asterisk.CauseUnallocated:
		return "Unallocated (unassigned) number"
	case asterisk.CauseAnsweredElsewhere:
		return "Answered elsewhere"
	}
	return c.String()
}

func (f *Fake) leaveBridgeLocked(c *channel) {
	b, ok := f.bridges[c.bridge]
	c.bridge = ""
	if !ok {
		return
	}
	for i, id := range b.Channels {
		if id == c.ID {
			b.Channels = append(b.Channels[:i:i], b.Channels[i+1:]...)
			break
		}
	}
	f.emitLocked(asterisk.ChannelLeftBridge{At: f.at(), Bridge: b.snapshot(), Channel: c.Channel})
}

func (b *bridge) snapshot() asterisk.Bridge {
	s := b.Bridge
	s.Channels = append([]asterisk.ChannelID(nil), b.Channels...)
	return s
}
