package engine

import (
	"context"
	"encoding/json"
	"sync"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
)

// Outcome is how a call ended.
type Outcome string

// The outcomes.
const (
	// OutcomeAnswered: someone answered; the call ended after talking.
	OutcomeAnswered Outcome = "answered"
	// OutcomeCancelled: the caller hung up before anyone answered.
	OutcomeCancelled Outcome = "cancelled"
	// OutcomeNoAnswer: nobody answered within the ring time.
	OutcomeNoAnswer Outcome = "no_answer"
	// OutcomeBusy: every device that could take the call was busy or
	// declined.
	OutcomeBusy Outcome = "busy"
	// OutcomeUnavailable: the callee has no device that could ring.
	OutcomeUnavailable Outcome = "unavailable"
	// OutcomeUnknownNumber: the dialled number leads nowhere.
	OutcomeUnknownNumber Outcome = "unknown_number"
	// OutcomeSelfCall: the caller dialled their own extension.
	OutcomeSelfCall Outcome = "self_call"
	// OutcomeNoRoute: the engine has no way to handle this kind of call
	// yet.
	OutcomeNoRoute Outcome = "no_route"
	// OutcomeFailed: Asterisk refused or the engine could not go on.
	OutcomeFailed Outcome = "failed"
)

// EndedBy says who ended a call.
type EndedBy string

// Who ends calls.
const (
	EndedByCaller EndedBy = "caller"
	EndedByCallee EndedBy = "callee"
	EndedBySystem EndedBy = "system"
)

// LegResult is how one leg ended.
type LegResult string

// The leg results.
const (
	LegAnswered          LegResult = "answered"
	LegAnsweredElsewhere LegResult = "answered_elsewhere"
	LegBusy              LegResult = "busy"
	LegRejected          LegResult = "rejected"
	LegNoAnswer          LegResult = "no_answer"
	LegUnavailable       LegResult = "unavailable"
	LegCancelled         LegResult = "cancelled"
	LegFailed            LegResult = "failed"
	LegHungUp            LegResult = "hung_up"
	// LegTransferUnsupported: the leg's phone transferred the call, which
	// the engine does not do yet; the call ended there.
	LegTransferUnsupported LegResult = "transfer_unsupported"
)

// Party is one side of a call in the journal.
type Party struct {
	UserID    string `json:"user_id,omitempty"`
	Extension string `json:"extension,omitempty"`
	Name      string `json:"name,omitempty"`
	DeviceID  string `json:"device_id,omitempty"`
	// Number is the number as shown (caller) or dialled (callee).
	Number string `json:"number,omitempty"`
}

// CallRecord is one call as the journal keeps it. The engine saves it
// when the call starts, at each change and when it ends.
type CallRecord struct {
	ID         string
	From       Party
	To         Party
	AnsweredBy *Party
	StartedAt  time.Time
	AnsweredAt time.Time // zero while nobody answered
	EndedAt    time.Time // zero while the call goes on
	Outcome    Outcome   // empty while the call goes on
	EndedBy    EndedBy
	Cause      asterisk.Cause
	Legs       []LegRecord
	Segments   []Segment
}

// LegRecord is one channel of a call.
type LegRecord struct {
	Channel    asterisk.ChannelID
	Role       LegRole
	UserID     string
	DeviceID   string
	StartedAt  time.Time
	RingingAt  time.Time
	AnsweredAt time.Time
	EndedAt    time.Time
	Result     LegResult
	Cause      asterisk.Cause
}

// Segment is one stretch of a call: ringing a user, talking to a device,
// and later waiting in a queue or listening to a menu.
type Segment struct {
	Kind      string // ring, talk
	UserID    string
	DeviceID  string
	StartedAt time.Time
	EndedAt   time.Time
	Result    string
}

// Ended reports whether the call is over.
func (r CallRecord) Ended() bool { return !r.EndedAt.IsZero() }

// RingDuration is how long the caller waited: from the start to the
// answer, or to the end when nobody answered.
func (r CallRecord) RingDuration() time.Duration {
	switch {
	case !r.AnsweredAt.IsZero():
		return r.AnsweredAt.Sub(r.StartedAt)
	case !r.EndedAt.IsZero():
		return r.EndedAt.Sub(r.StartedAt)
	}
	return 0
}

// TalkDuration is how long the call was answered.
func (r CallRecord) TalkDuration() time.Duration {
	if r.AnsweredAt.IsZero() || r.EndedAt.IsZero() {
		return 0
	}
	return r.EndedAt.Sub(r.AnsweredAt)
}

// clone returns a deep copy.
func (r CallRecord) clone() CallRecord {
	c := r
	if r.AnsweredBy != nil {
		p := *r.AnsweredBy
		c.AnsweredBy = &p
	}
	c.Legs = append([]LegRecord(nil), r.Legs...)
	c.Segments = append([]Segment(nil), r.Segments...)
	return c
}

// FormatTime writes a time the way NeoPBX writes every timestamp: RFC
// 3339 in UTC with milliseconds and Z. The zero time gives "".
func FormatTime(t time.Time) string {
	if t.IsZero() {
		return ""
	}
	return t.UTC().Format("2006-01-02T15:04:05.000Z")
}

type callJSON struct {
	ID         string        `json:"id"`
	From       Party         `json:"from"`
	To         Party         `json:"to"`
	AnsweredBy *Party        `json:"answered_by"`
	StartedAt  string        `json:"started_at"`
	AnsweredAt *string       `json:"answered_at"`
	EndedAt    *string       `json:"ended_at"`
	RingMS     int64         `json:"ring_ms"`
	TalkMS     int64         `json:"talk_ms"`
	Outcome    *Outcome      `json:"outcome"`
	EndedBy    *EndedBy      `json:"ended_by"`
	Cause      int           `json:"cause"`
	Legs       []legJSON     `json:"legs"`
	Segments   []segmentJSON `json:"segments"`
}

type legJSON struct {
	Channel    string  `json:"channel_id"`
	Role       string  `json:"role"`
	UserID     string  `json:"user_id,omitempty"`
	DeviceID   string  `json:"device_id,omitempty"`
	StartedAt  string  `json:"started_at"`
	RingingAt  *string `json:"ringing_at"`
	AnsweredAt *string `json:"answered_at"`
	EndedAt    *string `json:"ended_at"`
	Result     string  `json:"result,omitempty"`
	Cause      int     `json:"cause"`
}

type segmentJSON struct {
	Kind      string  `json:"kind"`
	UserID    string  `json:"user_id,omitempty"`
	DeviceID  string  `json:"device_id,omitempty"`
	StartedAt string  `json:"started_at"`
	EndedAt   *string `json:"ended_at"`
	Result    string  `json:"result,omitempty"`
}

func optTime(t time.Time) *string {
	if t.IsZero() {
		return nil
	}
	s := FormatTime(t)
	return &s
}

// MarshalJSON writes the record with NeoPBX's formats: snake_case names,
// timestamps from FormatTime, null for what has not happened, durations
// in whole milliseconds.
func (r CallRecord) MarshalJSON() ([]byte, error) {
	j := callJSON{
		ID:         r.ID,
		From:       r.From,
		To:         r.To,
		AnsweredBy: r.AnsweredBy,
		StartedAt:  FormatTime(r.StartedAt),
		AnsweredAt: optTime(r.AnsweredAt),
		EndedAt:    optTime(r.EndedAt),
		RingMS:     r.RingDuration().Milliseconds(),
		TalkMS:     r.TalkDuration().Milliseconds(),
		Cause:      int(r.Cause),
		Legs:       []legJSON{},
		Segments:   []segmentJSON{},
	}
	if r.Outcome != "" {
		o := r.Outcome
		j.Outcome = &o
	}
	if r.EndedBy != "" {
		e := r.EndedBy
		j.EndedBy = &e
	}
	for _, l := range r.Legs {
		j.Legs = append(j.Legs, legJSON{
			Channel: string(l.Channel), Role: string(l.Role), UserID: l.UserID, DeviceID: l.DeviceID,
			StartedAt: FormatTime(l.StartedAt), RingingAt: optTime(l.RingingAt),
			AnsweredAt: optTime(l.AnsweredAt), EndedAt: optTime(l.EndedAt),
			Result: string(l.Result), Cause: int(l.Cause),
		})
	}
	for _, s := range r.Segments {
		j.Segments = append(j.Segments, segmentJSON{
			Kind: s.Kind, UserID: s.UserID, DeviceID: s.DeviceID,
			StartedAt: FormatTime(s.StartedAt), EndedAt: optTime(s.EndedAt), Result: s.Result,
		})
	}
	return json.Marshal(j)
}

// Journal keeps the call records. Save is called from the engine's loop
// with the whole current record each time; it replaces the earlier
// version of the same call. It must be quick.
type Journal interface {
	Save(ctx context.Context, rec CallRecord) error
}

// MemoryJournal is a Journal in memory. It is safe for use from several
// goroutines.
type MemoryJournal struct {
	mu    sync.Mutex
	order []string
	calls map[string]CallRecord
	saves int
}

// NewMemoryJournal returns an empty journal.
func NewMemoryJournal() *MemoryJournal {
	return &MemoryJournal{calls: map[string]CallRecord{}}
}

var _ Journal = (*MemoryJournal)(nil)

// Save stores a copy of the record.
func (j *MemoryJournal) Save(_ context.Context, rec CallRecord) error {
	j.mu.Lock()
	defer j.mu.Unlock()
	if _, ok := j.calls[rec.ID]; !ok {
		j.order = append(j.order, rec.ID)
	}
	j.calls[rec.ID] = rec.clone()
	j.saves++
	return nil
}

// Get returns the latest version of a call.
func (j *MemoryJournal) Get(id string) (CallRecord, bool) {
	j.mu.Lock()
	defer j.mu.Unlock()
	r, ok := j.calls[id]
	return r.clone(), ok
}

// All returns every call in the order they started.
func (j *MemoryJournal) All() []CallRecord {
	j.mu.Lock()
	defer j.mu.Unlock()
	out := make([]CallRecord, 0, len(j.order))
	for _, id := range j.order {
		out = append(out, j.calls[id].clone())
	}
	return out
}
