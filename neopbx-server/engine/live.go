package engine

import (
	"sync"
	"time"
)

// CallState is where a live call is.
type CallState string

// The call states.
const (
	// CallRouting: the engine works out where the call goes.
	CallRouting CallState = "routing"
	// CallRinging: devices ring and the caller hears ringing.
	CallRinging CallState = "ringing"
	// CallTalking: the call is answered and bridged.
	CallTalking CallState = "talking"
	// CallEnded: the call is over.
	CallEnded CallState = "ended"
)

// CallSnapshot is a live call as the live call list and the event sink
// see it.
type CallSnapshot struct {
	ID           string
	State        CallState
	Direction    Direction
	DepartmentID string
	TrunkID      string
	Emergency    bool
	From         Party
	To           Party
	AnsweredBy   *Party
	// Ringing lists the ids of the devices that ring now.
	Ringing []string
	// Held lists the ids of the devices whose phone holds the call now.
	Held       []string
	StartedAt  time.Time
	AnsweredAt time.Time
	EndedAt    time.Time
	Outcome    Outcome
}

// LiveEventType names a live event.
type LiveEventType string

// The live events.
const (
	LiveCallStarted  LiveEventType = "call.started"
	LiveCallRinging  LiveEventType = "call.ringing"
	LiveCallAnswered LiveEventType = "call.answered"
	LiveCallEnded    LiveEventType = "call.ended"
	// LiveCallHeld and LiveCallResumed: a phone of the call put it on hold
	// or took it back.
	LiveCallHeld    LiveEventType = "call.held"
	LiveCallResumed LiveEventType = "call.resumed"
	// LiveAsteriskLost and LiveAsteriskRestored carry no call.
	LiveAsteriskLost     LiveEventType = "asterisk.lost"
	LiveAsteriskRestored LiveEventType = "asterisk.restored"
)

// LiveEvent is one change of live state.
type LiveEvent struct {
	Type LiveEventType
	At   time.Time
	Call *CallSnapshot
}

// Sink receives live state changes, for the event bus and the browsers.
// The engine calls Publish from its loop: it must not block.
type Sink interface {
	Publish(LiveEvent)
}

// MemorySink keeps every live event. It is safe for use from several
// goroutines.
type MemorySink struct {
	mu     sync.Mutex
	events []LiveEvent
}

var _ Sink = (*MemorySink)(nil)

// Publish stores the event.
func (s *MemorySink) Publish(ev LiveEvent) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.events = append(s.events, ev)
}

// Events returns the events so far.
func (s *MemorySink) Events() []LiveEvent {
	s.mu.Lock()
	defer s.mu.Unlock()
	return append([]LiveEvent(nil), s.events...)
}

// Types returns the types of the events so far, optionally only for one
// call.
func (s *MemorySink) Types(callID string) []LiveEventType {
	var out []LiveEventType
	for _, ev := range s.Events() {
		if callID == "" || (ev.Call != nil && ev.Call.ID == callID) {
			out = append(out, ev.Type)
		}
	}
	return out
}

type discardSink struct{}

func (discardSink) Publish(LiveEvent) {}
