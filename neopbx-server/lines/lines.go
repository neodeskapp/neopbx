// Package lines answers what state a line to a provider (a trunk) is in,
// in the words the console uses: up (registered, or reached when it does
// not register), off, down with the reason, or not known yet, each with
// since when and its calls now. A trunk's status, the Lines pages and the
// admin home read it from here, so they say the same thing; GET
// /api/incoming-paths calls a number's line off by RefusesIncoming.
// docs/lines.md describes the words.
package lines

import (
	"strconv"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/live"
	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
)

// The states of a line.
const (
	// StateUp: the provider took the line's sign-in, or, for a line that
	// does not sign in, answers.
	StateUp = "up"
	// StateDown: the sign-in failed or the provider does not answer.
	StateDown = "down"
	// StateOff: the line is turned off; it carries no calls.
	StateOff = "off"
	// StateWaiting: the phone engine has said nothing about the line yet.
	StateWaiting = "waiting"
	// StateNoEngine: the phone engine is off or not connected, so nothing
	// is known.
	StateNoEngine = "no_engine"
)

// The reasons of a state.
const (
	// Up
	ReasonRegistered = "registered"
	ReasonReached    = "reached"
	// Down
	ReasonRejected      = "rejected"
	ReasonNotRegistered = "not_registered"
	ReasonUnreachable   = "unreachable"
	// No engine
	ReasonEngineOff  = "engine_off"
	ReasonEngineLost = "engine_lost"
)

// State is a line's state now.
type State struct {
	TrunkID string `json:"trunk_id"`
	State   string `json:"state"`
	Reason  string `json:"reason"`
	// Since is when the server first saw the line in this state since it
	// started; nil for off, waiting and no engine.
	Since *httpx.Time `json:"since"`
	// CallsUp counts the live calls on the line.
	CallsUp int `json:"calls_up"`
}

// Engine is how the phone engine stands.
type Engine int

const (
	EngineConnected Engine = iota
	// EngineOff: NEOPBX_ASTERISK is off.
	EngineOff
	// EngineLost: the link to Asterisk is down.
	EngineLost
)

// Decide works out a line's state from whether it is on, how the engine
// stands and what the live state knows of it (known is false when Asterisk
// said nothing yet).
func Decide(trunkID string, enabled bool, eng Engine, lt live.Trunk, known bool) State {
	s := State{TrunkID: trunkID}
	if known {
		s.CallsUp = lt.CallsUp
	}
	switch {
	case !enabled:
		s.State = StateOff
		return s
	case eng == EngineOff:
		s.State, s.Reason = StateNoEngine, ReasonEngineOff
		return s
	case eng == EngineLost:
		s.State, s.Reason = StateNoEngine, ReasonEngineLost
		return s
	case !known || lt.State == live.TrunkUnknown:
		s.State = StateWaiting
		return s
	}
	s.Since = lt.Since
	switch lt.State {
	case live.TrunkUp:
		s.State, s.Reason = StateUp, ReasonReached
		if lt.Registration == "Registered" {
			s.Reason = ReasonRegistered
		}
	default:
		s.State = StateDown
		// Asterisk says Rejected also when it gave up on a provider that
		// never answered or whose name does not resolve, so a provider
		// that does not answer the line's checks is unreachable first.
		switch {
		case lt.Reachable != nil && !*lt.Reachable:
			s.Reason = ReasonUnreachable
		case lt.Registration == "Rejected":
			s.Reason = ReasonRejected
		case lt.Registration == "Unregistered":
			s.Reason = ReasonNotRegistered
		default:
			s.Reason = ReasonUnreachable
		}
	}
	return s
}

// Reader reads the states of lines from the running server.
type Reader struct {
	// PBX is nil when the phone engine is off.
	PBX  *pbx.Service
	Live *live.Hub
}

// Engine says how the phone engine stands.
func (r Reader) Engine() Engine {
	if r.PBX == nil {
		return EngineOff
	}
	if !r.PBX.Connected() {
		return EngineLost
	}
	return EngineConnected
}

// Of returns a trunk's state.
func (r Reader) Of(t calling.Trunk) State {
	return r.of(t, r.Engine())
}

// All returns the states of trunks, in their order.
func (r Reader) All(trunks []calling.Trunk) []State {
	eng := r.Engine()
	out := make([]State, 0, len(trunks))
	for _, t := range trunks {
		out = append(out, r.of(t, eng))
	}
	return out
}

func (r Reader) of(t calling.Trunk, eng Engine) State {
	id := strconv.FormatInt(t.ID, 10)
	lt, known := r.Live.TrunkOf(id)
	return Decide(id, t.Enabled, eng, lt, known)
}

// RefusesIncoming says whether the numbers of a line refuse their calls
// because of the line: it is gone, off or carries no incoming calls.
// GET /api/incoming-paths shows such a number as "line off".
func RefusesIncoming(t engine.Trunk, ok bool) bool {
	return !ok || !t.Enabled || !t.Inbound
}

// The gaps of the server's emergency route, as EmergencyGap names them.
const (
	// EmergencyNoLine: no line is on, so an emergency call goes nowhere.
	EmergencyNoLine = "none"
	// EmergencyNotChosen: no line is chosen for emergency calls; they go
	// out on the lines that are on, in the engine's order.
	EmergencyNotChosen = "no_trunk_set"
	// EmergencyChosenOff: the chosen line is off or gone; the other lines
	// that are on take emergency calls.
	EmergencyChosenOff = "trunk_off"
)

// EmergencyGap says what is missing from the server's emergency route, ""
// when the chosen line is the first an emergency call tries. It reads
// the engine's own order (engine.Routing.EmergencyOrder), so it says what
// a call does.
func EmergencyGap(r *engine.Routing) string {
	order := r.EmergencyOrder("")
	switch {
	case len(order) == 0:
		return EmergencyNoLine
	case r.Emergency.TrunkID == "":
		return EmergencyNotChosen
	case order[0] != r.Emergency.TrunkID:
		return EmergencyChosenOff
	}
	return ""
}
