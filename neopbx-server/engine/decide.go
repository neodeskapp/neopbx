package engine

import (
	"context"
	"errors"
)

// DecisionKind says what the engine does with a dialled number.
type DecisionKind string

// The kinds of decision.
const (
	// DecideInternal: the number is an internal number.
	DecideInternal DecisionKind = "internal"
	// DecideOutbound: the number goes out through the listed trunks.
	DecideOutbound DecisionKind = "outbound"
	// DecideEmergency: an emergency number; it goes out whatever else
	// holds.
	DecideEmergency DecisionKind = "emergency"
	// DecideBlocked: the number is on a block list.
	DecideBlocked DecisionKind = "blocked"
	// DecideRefused: the number lies in a refused range.
	DecideRefused DecisionKind = "refused"
	// DecideBarred: the extension may not call such numbers.
	DecideBarred DecisionKind = "barred"
	// DecideNoRoute: no outbound rule takes the number, or none of its
	// trunks may be used.
	DecideNoRoute DecisionKind = "no_route"
	// DecideUnknown: the number is neither internal nor a phone number.
	DecideUnknown DecisionKind = "unknown_number"
)

// The reasons a trunk of a rule is not tried.
const (
	SkipDisabled    = "disabled"
	SkipOutboundOff = "outbound_off"
	SkipNotAssigned = "not_assigned"
	SkipUnknown     = "unknown_trunk"
)

// TrunkChoice is one trunk a call would try, in order.
type TrunkChoice struct {
	TrunkID string
	// Number is the dialled number as this trunk's provider wants it.
	Number string
	// CallerID is the caller's number as presented on this trunk, in
	// the provider's format. An anonymous call carries it too, restricted.
	CallerID string
	// CallerIDE164 is the same number in E.164.
	CallerIDE164 string
	// Skipped says why the trunk is not tried; "" when it is.
	Skipped string
}

// Decision is what happens to a number one extension dials.
type Decision struct {
	Kind DecisionKind
	// Dialled is the number as dialled, without an anonymous prefix.
	Dialled string
	// Number is the E.164 number, or the emergency number that goes out.
	Number string
	// Destination is set for an internal number.
	Destination Destination
	// RuleID is the outbound rule that took the number.
	RuleID    string
	Anonymous bool
	// Trunks are tried in order, skipping those with a reason.
	Trunks []TrunkChoice
}

// Decide works out what happens when u dials a number from dev. The call
// engine routes every call from a device with it, and the API answers its
// dry run with it, so both always agree. anonymous asks to hide the
// caller's number for this call; an anonymous prefix of the country (#31#)
// does the same. What only shows when the call is placed (a trunk's
// registration, its call limit, a provider that fails) is up to the
// engine.
func Decide(ctx context.Context, dir Directory, r *Routing, u Extension, dev Device, dialled string, anonymous bool) (Decision, error) {
	d := Decision{Dialled: dialled, Anonymous: anonymous}
	if r != nil && r.Plan != nil {
		if rest, ok := r.Plan.StripAnonymous(dialled); ok {
			d.Dialled, d.Anonymous = rest, true
		}
		// Emergency numbers come first: from any device, in any state,
		// past every rule, block and barring.
		if n, ok := r.Plan.Emergency(d.Dialled); ok {
			return emergencyDecision(r, u, dev, d, n), nil
		}
	}
	dest, err := dir.ResolveNumber(ctx, d.Dialled)
	switch {
	case err == nil:
		d.Kind, d.Destination, d.Number = DecideInternal, dest, d.Dialled
		return d, nil
	case !errors.Is(err, ErrUnknown):
		return d, err
	}
	if r == nil || r.Plan == nil {
		d.Kind = DecideUnknown
		return d, nil
	}
	e164, err := r.Plan.Dialled(d.Dialled, r.AreaCode)
	if err != nil {
		d.Kind = DecideUnknown
		return d, nil
	}
	d.Number = e164
	d.Kind = DecideNoRoute
	for _, rule := range r.Outbound {
		if !rule.matches(d.Dialled, u) {
			continue
		}
		d.RuleID = rule.ID
		number := e164
		if rule.StripDigits > 0 || rule.Prepend != "" {
			rewritten := rule.Prepend
			if rule.StripDigits < len(d.Dialled) {
				rewritten += d.Dialled[rule.StripDigits:]
			}
			n, err := r.Plan.Dialled(rewritten, r.AreaCode)
			if err != nil {
				return d, nil
			}
			number = n
			d.Number = n
		}
		// Barring, blocks and refused ranges look at the number that goes
		// out: a rule that strips an outside-line 0 or prepends a country
		// must not open what they close.
		if k := r.screen(number, u); k != "" {
			d.Kind = k
			return d, nil
		}
		usable := 0
		for _, id := range rule.TrunkIDs {
			c := TrunkChoice{TrunkID: id}
			t, ok := r.Trunks[id]
			switch {
			case !ok:
				c.Skipped = SkipUnknown
			case !t.Enabled:
				c.Skipped = SkipDisabled
			case !t.Outbound:
				c.Skipped = SkipOutboundOff
			case !r.usable(t, u.DepartmentID):
				c.Skipped = SkipNotAssigned
			default:
				usable++
				c.Number = r.Plan.Format(number, t.DialFormat)
				// An anonymous call still carries the number for the
				// network, marked as not to be shown (Privacy: id).
				c.CallerIDE164 = presentedNumber(t, u)
				c.CallerID = r.Plan.Format(c.CallerIDE164, t.CallerIDFormat)
			}
			d.Trunks = append(d.Trunks, c)
		}
		if usable > 0 {
			d.Kind = DecideOutbound
		}
		return d, nil
	}
	if k := r.screen(e164, u); k != "" {
		d.Kind = k
	}
	return d, nil
}

// screen says whether u may call an outside number (E.164): "" when it
// may, else barred, blocked or refused.
func (r *Routing) screen(e164 string, u Extension) DecisionKind {
	switch {
	case u.OutboundCalls == OutboundInternal, u.OutboundCalls == OutboundNational && !r.Plan.Domestic(e164):
		return DecideBarred
	case r.blocked(e164, "outbound", u.DepartmentID):
		return DecideBlocked
	case r.refused(e164):
		return DecideRefused
	}
	return ""
}

// presentedNumber is the number an outside call of u presents on t: the
// extension's own outbound caller ID when it is one of the trunk's numbers,
// else the trunk's main number.
func presentedNumber(t Trunk, u Extension) string {
	if u.OutboundCallerID != "" {
		if u.OutboundCallerID == t.MainNumber {
			return u.OutboundCallerID
		}
		for _, n := range t.Numbers {
			if n == u.OutboundCallerID {
				return n
			}
		}
	}
	return t.MainNumber
}

// emergencyDecision routes an emergency number: the department's
// emergency trunk, then the server's, then every other trunk that is on,
// with the emergency caller ID of the device, else the extension, else the
// department, else the server. It is never anonymous.
func emergencyDecision(r *Routing, u Extension, dev Device, d Decision, number string) Decision {
	d.Kind, d.Number, d.Anonymous = DecideEmergency, number, false
	route := r.emergencyRoute(u.DepartmentID)
	callerID := dev.EmergencyCallerID
	if callerID == "" {
		callerID = u.EmergencyCallerID
	}
	if callerID == "" {
		callerID = route.CallerID
	}
	seen := map[string]bool{}
	add := func(id string) {
		t, ok := r.Trunks[id]
		if id == "" || seen[id] || !ok || !t.Enabled {
			return
		}
		seen[id] = true
		cid := callerID
		if cid == "" {
			cid = t.MainNumber
		}
		d.Trunks = append(d.Trunks, TrunkChoice{TrunkID: id, Number: number, CallerIDE164: cid, CallerID: r.Plan.Format(cid, t.CallerIDFormat)})
	}
	add(route.TrunkID)
	add(r.Emergency.TrunkID)
	for _, id := range sortedKeys(r.Trunks) {
		add(id)
	}
	return d
}
