package engine

import (
	"context"
	"errors"
	"fmt"
	"regexp"
	"strconv"
	"strings"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/astconf"
)

// Fax in the engine (docs/fax.md). Receiving and sending are dialplan
// applications of res_fax, so the engine hands the call's channel to a
// helper context (astconf.FaxReceiveContext, FaxSendContext) with the
// settings in channel variables, and takes it back when the helper
// returns into Stasis with the result in channel variables, which the
// engine reads through the port. While the channel is in the helper the
// call stays the engine's: its leg is not gone, its timers run, and the
// journal has a segment of the kind "fax".

// DestinationFax is the destination kind of a fax box.
const DestinationFax DestinationKind = "fax"

// SegmentFax is the journal segment of a fax being received or sent.
const SegmentFax = "fax"

// SegmentFaxDetect is the journal segment of a call listened to for a fax
// machine: its target is the fax box, its result "fax" when the calling
// tone was heard, "none" when the time ran out without it and "hung_up"
// when the caller hung up first.
const SegmentFaxDetect = "fax_detect"

// FaxSettings are what a fax may use.
type FaxSettings struct {
	// ECM turns on error correction.
	ECM bool
	// MinRate and MaxRate bound the speed in bits per second: 2400,
	// 4800, 7200, 9600, 12000 or 14400.
	MinRate, MaxRate int
	// StationID is the number the fax sends as its own (TSI or CSID): up
	// to 20 of digits, "+" and spaces.
	StationID string
	// Header is the line printed at the top of each page sent, up to 50
	// characters.
	Header string
	// AudioOnly forbids T.38: the fax goes as audio (G.711) even when the
	// trunk could carry T.38. Otherwise T.38 is used when both ends offer
	// it, and audio when they do not.
	AudioOnly bool
	// MaxDuration ends a fax that runs longer. Zero means an hour.
	MaxDuration time.Duration
}

// FaxResult is how a fax went.
type FaxResult struct {
	CallID string
	// Success is set when res_fax reported success.
	Success bool
	// Status and Error are res_fax's words ("SUCCESS", "FAILED"; "NO_FAX",
	// "HANGUP", ...); Error is empty on success.
	Status, Error string
	Pages         int
	// RateBPS is the speed the fax ran at.
	RateBPS int
	// RemoteStationID is the number the other fax machine sent as its own.
	RemoteStationID string
	ECM             bool
	// T38 is set when the fax went over T.38, unset for audio.
	T38 bool
	// Outcome is the call's outcome when the fax never started: busy,
	// no_answer, unavailable, trunks_failed, no_route, barred, blocked.
	// It is answered once the far end answered.
	Outcome Outcome
	Cause   asterisk.Cause
	// TrunkID is the trunk the fax went through, for a fax sent.
	TrunkID string
}

var (
	reFaxFile      = regexp.MustCompile(`^/[A-Za-z0-9/_.-]+\.tiff?$`)
	reFaxStationID = regexp.MustCompile(`^[0-9+ ]{0,20}$`)
	faxRates       = map[int]bool{2400: true, 4800: true, 7200: true, 9600: true, 12000: true, 14400: true}
)

// faxVars turns the settings into the helper's channel variables. A value
// that does not fit is refused, because the helper's application takes
// them as arguments.
func faxVars(file string, s FaxSettings, send bool) (map[string]string, error) {
	if !reFaxFile.MatchString(file) || strings.Contains(file, "..") {
		return nil, fmt.Errorf("engine: fax file %q is not a plain path", file)
	}
	if !reFaxStationID.MatchString(s.StationID) {
		return nil, fmt.Errorf("engine: fax station id %q", s.StationID)
	}
	minRate, maxRate := s.MinRate, s.MaxRate
	if minRate == 0 {
		minRate = 2400
	}
	if maxRate == 0 {
		maxRate = 14400
	}
	if !faxRates[minRate] || !faxRates[maxRate] || minRate > maxRate {
		return nil, fmt.Errorf("engine: fax rates %d to %d", minRate, maxRate)
	}
	header := strings.Map(func(r rune) rune {
		if r < 0x20 || r > 0x7e || r == ',' || r == '|' || r == '$' || r == '{' || r == '}' {
			return ' '
		}
		return r
	}, s.Header)
	if len(header) > 50 {
		header = header[:50]
	}
	options := "f"
	if send {
		options = "fz"
	}
	if s.AudioOnly {
		options = "F"
	}
	ecm := "no"
	if s.ECM {
		ecm = "yes"
	}
	station := strings.TrimSpace(s.StationID)
	if station == "" {
		station = "0"
	}
	return map[string]string{
		astconf.FaxVarFile:      file,
		astconf.FaxVarOptions:   options,
		astconf.FaxVarECM:       ecm,
		astconf.FaxVarMinRate:   strconv.Itoa(minRate),
		astconf.FaxVarMaxRate:   strconv.Itoa(maxRate),
		astconf.FaxVarStationID: station,
		astconf.FaxVarHeader:    strings.TrimSpace(header),
	}, nil
}

// handOff sends a leg into a helper context. The leg stays in the call:
// its StasisEnd does not make it gone, and its return into Stasis goes to
// the application like any event.
func (c *Call) handOff(l *Leg, helper string, vars map[string]string) error {
	// Set the variables in a fixed order, so the actions are the same on
	// every run.
	names := sortedKeys(vars)
	for _, name := range names {
		value := vars[name]
		ch := l.Channel
		if err := c.Do("set fax variable", func(ctx context.Context, p asterisk.Port) error {
			return p.SetVariable(ctx, ch, name, value)
		}); err != nil {
			return err
		}
	}
	l.expectLeave = true
	ch := l.Channel
	if err := c.Do("continue to fax", func(ctx context.Context, p asterisk.Port) error {
		return p.Continue(ctx, ch, asterisk.DialplanTarget{Context: helper, Extension: "s", Priority: 1})
	}); err != nil {
		l.expectLeave = false
		return err
	}
	return nil
}

// isArg reports whether an event is the leg's return into Stasis with an
// argument.
func isArg(ev asterisk.Event, arg string) bool {
	s, ok := ev.(asterisk.StasisStart)
	return ok && len(s.Args) > 0 && s.Args[0] == arg
}

// faxSession follows one fax on a leg: the hand-off, the result and the
// guard against a fax that never ends.
type faxSession struct {
	leg     *Leg
	vars    map[string]string // the result as ChannelVarset reported it
	done    func(FaxResult)
	result  FaxResult
	settled bool
}

func (s *faxSession) noteVarset(ev asterisk.Event) {
	v, ok := ev.(asterisk.ChannelVarset)
	if !ok || !strings.HasPrefix(v.Variable, "NPBX_FAX_") {
		return
	}
	if s.vars == nil {
		s.vars = map[string]string{}
	}
	s.vars[v.Variable] = v.Value
}

// read reads the result the helper set, through the port; what it cannot
// read comes from the ChannelVarset events.
func (s *faxSession) read(c *Call) {
	vals := map[string]string{}
	for k, v := range s.vars {
		vals[k] = v
	}
	if s.leg != nil && !s.leg.Gone && !s.leg.left {
		// Back in the application: read what the helper set.
		for _, name := range astconf.FaxResultVars {
			var v string
			ch := s.leg.Channel
			if err := c.Do("read fax result", func(ctx context.Context, p asterisk.Port) error {
				var err error
				v, err = p.Variable(ctx, ch, name)
				return err
			}); err == nil {
				vals[name] = v
			}
		}
	}
	r := &s.result
	r.CallID = c.ID
	r.Status = vals[astconf.FaxVarStatus]
	r.Success = r.Status == "SUCCESS"
	r.Error = vals[astconf.FaxVarError]
	if r.Success {
		r.Error = ""
	} else if r.Error == "" {
		r.Error = "HANGUP"
	}
	r.Pages, _ = strconv.Atoi(vals[astconf.FaxVarPages])
	r.RateBPS, _ = strconv.Atoi(vals[astconf.FaxVarRate])
	r.RemoteStationID = strings.TrimSpace(vals[astconf.FaxVarRemoteID])
	r.ECM = vals[astconf.FaxVarECMUsed] == "yes"
	r.T38 = strings.EqualFold(vals[astconf.FaxVarMode], "T38")
}

// faxGoneWait is how long a fax whose channel hung up waits for the
// result its hangup handler sets, which comes before ChannelDestroyed.
const faxGoneWait = 3 * time.Second

// gone handles the fax's channel hanging up during the fax: it reports
// true once the result can be read (the channel is destroyed), and
// otherwise keeps the call open for faxGoneWait.
func (s *faxSession) gone(c *Call) bool {
	if s.leg.Destroyed {
		return true
	}
	if !c.keepOpen {
		c.keepOpen = true
		c.After("fax-gone", faxGoneWait)
	}
	return false
}

func (s *faxSession) settle(c *Call) {
	if s.settled {
		return
	}
	s.settled = true
	if s.result.CallID == "" {
		s.result.CallID = c.ID
	}
	if s.done != nil {
		s.done(s.result)
	}
}

func faxSegmentResult(r FaxResult) string {
	if r.Success {
		return "fax_done"
	}
	return "fax_failed"
}

// FaxReceiveSpec says where a received fax goes.
type FaxReceiveSpec struct {
	// File is the TIFF Asterisk writes the pages to.
	File     string
	Settings FaxSettings
	// Done gets the result once, in the engine's loop: it must not block.
	Done func(FaxResult)
}

// FaxReceive answers a call and receives a fax on it.
type FaxReceive struct {
	spec FaxReceiveSpec
	s    *faxSession
}

// NewFaxReceive returns the application that receives a fax: what a
// resolver of DestinationFax returns.
func NewFaxReceive(spec FaxReceiveSpec) *FaxReceive { return &FaxReceive{spec: spec} }

// Name returns "fax_receive".
func (a *FaxReceive) Name() string { return "fax_receive" }

// Enter answers the caller and hands it to the receive helper.
func (a *FaxReceive) Enter(c *Call) {
	a.s = &faxSession{leg: c.caller, done: a.spec.Done}
	vars, err := faxVars(a.spec.File, a.spec.Settings, false)
	if err != nil {
		c.Logger().Error("fax settings refused", "err", err)
		a.s.result = FaxResult{Status: "FAILED", Error: "SETTINGS", Outcome: OutcomeFailed}
		a.s.settle(c)
		c.End(OutcomeFailed, EndedBySystem, asterisk.CauseFailure)
		return
	}
	if err := c.Answer(); err != nil {
		a.s.result = FaxResult{Status: "FAILED", Error: "ANSWER", Outcome: OutcomeFailed}
		a.s.settle(c)
		c.End(OutcomeFailed, EndedBySystem, asterisk.CauseFailure)
		return
	}
	if c.rec.AnsweredAt.IsZero() {
		c.rec.AnsweredAt = c.e.now()
	}
	c.state = CallTalking
	c.openSegment(SegmentFax, "", "")
	c.publish(LiveCallAnswered)
	if err := c.handOff(c.caller, astconf.FaxReceiveContext, vars); err != nil {
		a.s.result = FaxResult{Status: "FAILED", Error: "HANDOFF", Outcome: OutcomeAnswered}
		a.s.settle(c)
		c.End(OutcomeFailed, EndedBySystem, asterisk.CauseFailure)
		return
	}
	c.After("fax", maxFaxDuration(a.spec.Settings))
	c.save()
}

func maxFaxDuration(s FaxSettings) time.Duration {
	if s.MaxDuration > 0 {
		return s.MaxDuration
	}
	return time.Hour
}

// Event takes the result when the helper hands the call back, or when the
// caller hangs up during the fax.
func (a *FaxReceive) Event(c *Call, leg *Leg, ev asterisk.Event) {
	if leg != c.caller {
		return
	}
	a.s.noteVarset(ev)
	switch {
	case isArg(ev, astconf.FaxDoneArg):
		leg.expectLeave = false
		a.finish(c, EndedBySystem)
	case leg.Gone && a.s.gone(c):
		a.finish(c, EndedByCaller)
	}
}

func (a *FaxReceive) finish(c *Call, by EndedBy) {
	c.keepOpen = false
	a.s.read(c)
	a.s.result.Outcome = OutcomeAnswered
	c.closeSegment(faxSegmentResult(a.s.result))
	a.s.settle(c)
	c.End(OutcomeAnswered, by, asterisk.CauseNormal)
}

// Timer ends a fax that runs too long, or one whose caller hung up and
// whose result did not come.
func (a *FaxReceive) Timer(c *Call, name string) {
	if name == "fax-gone" {
		a.finish(c, EndedByCaller)
		return
	}
	if name == "fax" {
		c.Logger().Warn("the fax ran too long")
		a.s.vars = mergeVars(a.s.vars, map[string]string{astconf.FaxVarStatus: "FAILED", astconf.FaxVarError: "TIMEOUT"})
		a.finish(c, EndedBySystem)
	}
}

// Leave settles a fax that did not finish.
func (a *FaxReceive) Leave(c *Call) {
	if a.s != nil && !a.s.settled {
		a.s.read(c)
		a.s.result.Outcome = OutcomeAnswered
		a.s.settle(c)
	}
}

func mergeVars(a, b map[string]string) map[string]string {
	if a == nil {
		a = map[string]string{}
	}
	for k, v := range b {
		if _, ok := a[k]; !ok {
			a[k] = v
		}
	}
	return a
}

// FaxDetect listens for a fax machine on a call for a voice number: it
// answers, lets the caller hear ringing and turns on fax detection for a
// few seconds. A fax machine's calling tone sends the call to the fax
// destination; silence or a voice sends it to the voice destination when
// the time is up. The call is answered from the start, so the voice
// destination's ringing is heard in-band.
type FaxDetect struct {
	voice, fax Ref
	seconds    int
	// refuse is the cause a call without the tone ends with when there is
	// no voice destination.
	refuse   asterisk.Cause
	playback asterisk.PlaybackID
	done     bool
}

// NewFaxDetect returns the application that tells fax from voice.
func NewFaxDetect(voice, fax Ref, seconds int) *FaxDetect {
	if seconds <= 0 {
		seconds = 5
	}
	return &FaxDetect{voice: voice, fax: fax, seconds: seconds}
}

// Name returns "fax_detect".
func (a *FaxDetect) Name() string { return "fax_detect" }

// Enter answers and turns detection on.
func (a *FaxDetect) Enter(c *Call) {
	if err := c.Answer(); err != nil {
		c.End(OutcomeFailed, EndedBySystem, asterisk.CauseFailure)
		return
	}
	c.OpenSegment(SegmentFaxDetect, a.fax)
	ch := c.caller.Channel
	value := fmt.Sprintf("cng,%d", a.seconds)
	if err := c.Do("fax detect", func(ctx context.Context, p asterisk.Port) error {
		return p.SetVariable(ctx, ch, "FAXOPT(faxdetect)", value)
	}); err != nil {
		// No detection: the call goes where a voice call goes.
		a.toVoice(c)
		return
	}
	// Fax detection jumps out of Stasis to the "fax" extension, which
	// brings the call back with FaxDetectedArg.
	c.caller.expectLeave = true
	a.playback, _ = c.Play(c.caller, "tone:ring")
	c.After("detect", time.Duration(a.seconds)*time.Second+500*time.Millisecond)
}

// Event sends the call to the fax destination when detection heard a fax.
func (a *FaxDetect) Event(c *Call, leg *Leg, ev asterisk.Event) {
	if leg != c.caller || a.done {
		return
	}
	if isArg(ev, astconf.FaxDetectedArg) {
		a.done = true
		leg.expectLeave = false
		c.Logger().Info("fax machine detected")
		c.CloseSegmentWith("fax", "")
		c.sendTo(a.fax)
		return
	}
	if leg.Gone {
		c.CloseSegmentWith("hung_up", "")
		c.End(OutcomeCancelled, EndedByCaller, asterisk.CauseNormal)
	}
}

// Timer sends the call to the voice destination.
func (a *FaxDetect) Timer(c *Call, name string) {
	if name == "detect" && !a.done {
		a.toVoice(c)
	}
}

func (a *FaxDetect) toVoice(c *Call) {
	a.done = true
	c.CloseSegmentWith("none", "")
	c.caller.expectLeave = false
	ch := c.caller.Channel
	c.Do("fax detect off", func(ctx context.Context, p asterisk.Port) error {
		return p.SetVariable(ctx, ch, "FAXOPT(faxdetect)", "no")
	})
	if a.voice.IsZero() {
		refuse := a.refuse
		if refuse == 0 {
			refuse = asterisk.CauseUnallocated
		}
		c.End(OutcomeUnknownNumber, EndedBySystem, refuse)
		return
	}
	c.sendTo(a.voice)
}

// Leave stops the ringing tone.
func (a *FaxDetect) Leave(c *Call) {
	if a.playback != "" {
		id := a.playback
		a.playback = ""
		c.Do("stop ringing tone", func(ctx context.Context, p asterisk.Port) error { return p.StopPlayback(ctx, id) })
	}
}

// FaxSendRequest asks the engine to send a fax for an extension: the
// number is routed as if the extension dialled it, with its rights and
// caller ID, and the far end gets the pages of File.
type FaxSendRequest struct {
	ExtensionID string
	Number      string
	// CallerID is the number the fax goes out from (E.164), the fax box's;
	// empty uses the extension's outbound caller ID. As for every call it
	// goes out only when it is a number of the trunk.
	CallerID string
	File     string
	Settings FaxSettings
	// Done gets the result once, in the engine's loop: it must not block.
	Done func(FaxResult)
}

// The errors of SendFax for numbers a fax cannot go to.
var (
	ErrFaxEmergency = errors.New("engine: a fax cannot go to an emergency number")
	ErrFaxInternal  = errors.New("engine: a fax goes to an outside number")
)

// FaxRefusedError is a number the routing refuses for the extension:
// barred, blocked, refused, no route, unknown.
type FaxRefusedError struct{ Kind DecisionKind }

func (e *FaxRefusedError) Error() string { return "engine: fax refused: " + string(e.Kind) }

// SendFax starts a fax call and returns its id once the first trunk is
// dialled. The result comes through req.Done.
func (e *Engine) SendFax(ctx context.Context, req FaxSendRequest) (string, error) {
	type result struct {
		id  string
		err error
	}
	out := make(chan result, 1)
	if !e.post(func() {
		id, err := e.sendFax(req)
		out <- result{id, err}
	}) {
		return "", ErrStopped
	}
	select {
	case r := <-out:
		return r.id, r.err
	case <-ctx.Done():
		return "", ctx.Err()
	case <-e.done:
		return "", ErrStopped
	}
}

// CheckFax runs the routing of a fax without dialling: the error SendFax
// would refuse the number with, or nil when it would dial. Channels that
// take faxes from outside the console (mail to fax) answer the sender
// with it before the fax is queued.
func (e *Engine) CheckFax(ctx context.Context, extensionID, number string) error {
	out := make(chan error, 1)
	if !e.post(func() {
		cctx, cancel := e.command()
		defer cancel()
		u, err := e.cfg.Directory.Extension(cctx, extensionID)
		if err != nil {
			out <- err
			return
		}
		_, err = e.faxDecision(cctx, u, number)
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

// faxDecision decides a fax's number for an extension, refusing what a
// fax may not dial.
func (e *Engine) faxDecision(ctx context.Context, u Extension, number string) (Decision, error) {
	routing, err := e.routing(ctx)
	if err != nil {
		return Decision{}, err
	}
	d, err := Decide(ctx, e.cfg.Directory, routing, u, Device{ExtensionID: u.ID}, number, false)
	if err != nil {
		return d, err
	}
	switch d.Kind {
	case DecideOutbound:
		return d, nil
	case DecideEmergency:
		return d, ErrFaxEmergency
	case DecideInternal:
		return d, ErrFaxInternal
	}
	return d, &FaxRefusedError{Kind: d.Kind}
}

func (e *Engine) sendFax(req FaxSendRequest) (string, error) {
	vars, err := faxVars(req.File, req.Settings, true)
	if err != nil {
		return "", err
	}
	ctx, cancel := e.command()
	defer cancel()
	u, err := e.cfg.Directory.Extension(ctx, req.ExtensionID)
	if err != nil {
		return "", err
	}
	if req.CallerID != "" {
		u.OutboundCallerID = req.CallerID
	}
	d, err := e.faxDecision(ctx, u, req.Number)
	if err != nil {
		return "", err
	}
	now := e.now()
	c := &Call{ID: e.cfg.NewID(), e: e, state: CallRouting, timers: map[string]*timer{}, segment: -1}
	c.rec = CallRecord{ID: c.ID, StartedAt: now, Direction: DirectionOutbound, DepartmentID: u.DepartmentID,
		From: Party{ExtensionID: u.ID, Extension: u.Number, Name: u.Name}, To: Party{Number: d.Number}, OutboundRuleID: d.RuleID}
	c.precall = true
	e.calls[c.ID] = c
	e.order = append(e.order, c)
	app := &faxSend{d: d, vars: vars, req: req}
	c.app = app
	app.tryNext(c)
	if c.ended {
		return c.ID, nil
	}
	c.publish(LiveCallStarted)
	c.save()
	return c.ID, nil
}

// faxSend dials the trunks of a decision in turn, like OutboundDial; each
// leg runs the send helper once answered. Its first trunk leg stands in as
// the call's caller.
type faxSend struct {
	d    Decision
	vars map[string]string
	req  FaxSendRequest
	next int
	leg  *Leg
	s    *faxSession
}

func (a *faxSend) Name() string { return "fax_send" }

func (a *faxSend) Enter(c *Call) {}

func (a *faxSend) tryNext(c *Call) {
	for a.next < len(a.d.Trunks) {
		choice := a.d.Trunks[a.next]
		a.next++
		if choice.Skipped != "" {
			continue
		}
		if reason := c.e.trunkUnusable(c, choice.TrunkID, false); reason != "" {
			c.e.noteTrunkFailure(choice.TrunkID, reason)
			continue
		}
		// The leg runs the send helper as soon as the far end answers: a
		// channel the application made could not continue into the
		// dialplan.
		leg, err := c.dialTrunk(choice, false, &asterisk.DialplanTarget{Context: astconf.FaxSendContext, Extension: "s", Priority: 1}, a.vars)
		if err != nil {
			c.e.noteTrunkFailure(choice.TrunkID, "dial_failed")
			if c.caller == nil {
				c.caller = leg
			}
			continue
		}
		a.leg = leg
		c.caller = leg
		c.rec.TrunkID = choice.TrunkID
		c.rec.CallerIDPresented = choice.CallerIDE164
		c.dirty = true
		return
	}
	outcome := OutcomeTrunksFailed
	if len(a.d.Trunks) == 0 {
		outcome = OutcomeNoRoute
	}
	a.fail(c, outcome, asterisk.CauseCongestion)
}

// fail ends a fax that never reached a fax machine.
func (a *faxSend) fail(c *Call, outcome Outcome, cause asterisk.Cause) {
	a.settle(c, FaxResult{Status: "FAILED", Error: strings.ToUpper(string(outcome)), Outcome: outcome, Cause: cause})
	if c.caller == nil {
		// Nothing was dialled: a caller record keeps the call's journal
		// complete.
		c.caller = &Leg{Channel: asterisk.ChannelID(c.ID + "-0"), Role: RoleCaller, Gone: true, Destroyed: true, StartedAt: c.e.now(), EndedAt: c.e.now(), Result: LegFailed}
		c.addLeg(c.caller)
	}
	c.precall = false
	c.End(outcome, EndedBySystem, cause)
}

func (a *faxSend) settle(c *Call, r FaxResult) {
	if a.s == nil {
		a.s = &faxSession{done: a.req.Done}
	}
	if !a.s.settled {
		r.CallID = c.ID
		r.TrunkID = c.rec.TrunkID
		a.s.result = r
		a.s.settle(c)
	}
}

func (a *faxSend) Event(c *Call, leg *Leg, ev asterisk.Event) {
	if leg == nil || leg != a.leg {
		return
	}
	if a.s != nil && a.s.leg == leg {
		// The fax runs on the answered leg.
		a.s.noteVarset(ev)
		switch {
		case isArg(ev, astconf.FaxDoneArg):
			leg.expectLeave = false
			a.finish(c, EndedBySystem)
		case leg.Gone && a.s.gone(c):
			a.finish(c, EndedByCallee)
		}
		return
	}
	if leg.State == LegUp && !leg.Gone {
		a.answered(c, leg)
		return
	}
	if !leg.Gone && leg.DialStatus.Final() && leg.DialStatus != asterisk.DialAnswer {
		c.Hangup(leg, asterisk.CauseNormal, resultFor(leg))
	}
	if !leg.Gone {
		if leg.State == LegRinging && c.state != CallRinging {
			c.SetRinging("")
			c.rec.Segments[c.segment].TrunkID = leg.Trunk
		}
		return
	}
	a.leg = nil
	c.trunk, c.trunkDept = "", ""
	if failover(leg.Cause, leg.DialStatus) {
		c.e.noteTrunkFailure(leg.Trunk, fmt.Sprintf("cause_%d", leg.Cause))
		a.tryNext(c)
		return
	}
	switch leg.Result {
	case LegBusy, LegRejected:
		a.fail(c, OutcomeBusy, leg.Cause)
	case LegNoAnswer:
		a.fail(c, OutcomeNoAnswer, asterisk.CauseNoAnswer)
	default:
		cause := leg.Cause
		if cause == 0 {
			cause = asterisk.CauseNormal
		}
		a.fail(c, OutcomeUnavailable, cause)
	}
}

// answered hands the answered leg to the send helper.
func (a *faxSend) answered(c *Call, leg *Leg) {
	c.Cancel("outbound")
	c.precall = false
	leg.Result = LegAnswered
	c.syncLeg(leg)
	c.closeSegment("answered")
	now := c.e.now()
	c.rec.AnsweredAt = now
	c.rec.AnsweredBy = &Party{TrunkID: leg.Trunk, Number: leg.Number}
	c.state = CallTalking
	c.openSegment(SegmentFax, "", "")
	c.rec.Segments[c.segment].TrunkID = leg.Trunk
	c.publish(LiveCallAnswered)
	// The leg is in the send helper already; it comes back into the
	// application when the fax is done.
	a.s = &faxSession{leg: leg, done: a.req.Done}
	leg.expectLeave = true
	leg.left = true
	c.After("fax", maxFaxDuration(a.req.Settings))
	c.save()
}

func (a *faxSend) finish(c *Call, by EndedBy) {
	c.keepOpen = false
	a.s.read(c)
	a.s.result.Outcome = OutcomeAnswered
	a.s.result.TrunkID = c.rec.TrunkID
	c.closeSegment(faxSegmentResult(a.s.result))
	a.s.settle(c)
	c.End(OutcomeAnswered, by, asterisk.CauseNormal)
}

func (a *faxSend) Timer(c *Call, name string) {
	switch name {
	case "fax-gone":
		a.finish(c, EndedByCallee)
	case "outbound":
		if a.s == nil || a.s.leg == nil {
			a.fail(c, OutcomeNoAnswer, asterisk.CauseNoAnswer)
		}
	case "fax":
		if a.s != nil && a.s.leg != nil {
			a.s.vars = mergeVars(a.s.vars, map[string]string{astconf.FaxVarStatus: "FAILED", astconf.FaxVarError: "TIMEOUT"})
			a.finish(c, EndedBySystem)
		}
	}
}

func (a *faxSend) Leave(c *Call) {
	if a.leg != nil && !a.leg.Gone && a.leg.State != LegUp {
		c.Hangup(a.leg, asterisk.CauseNormal, LegCancelled)
	}
	if a.s == nil || !a.s.settled {
		if a.s != nil && a.s.leg != nil {
			a.s.read(c)
			a.s.result.Outcome = OutcomeAnswered
			a.settle(c, a.s.result)
			return
		}
		a.settle(c, FaxResult{Status: "FAILED", Error: "CANCELLED", Outcome: OutcomeCancelled})
	}
}
