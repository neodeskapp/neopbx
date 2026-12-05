package calling

import (
	"context"
	"fmt"
	"strings"
	"sync"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/housekeeping"
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/logging"
)

// Journal is the engine's call journal in the store. Save never waits
// for the database: it keeps the newest version of each call and a writer
// stores them in batches (Run). A call saved several times between two
// batches is written once.
type Journal struct {
	db *store.DB

	mu      sync.Mutex
	pending map[string]queued
	order   []string
	version int64
	wake    chan struct{}
	// MaxPending bounds the calls waiting; above it the oldest versions
	// still wait but Save logs that the database falls behind.
	maxPending int
}

var _ engine.Journal = (*Journal)(nil)

// queued is a record waiting to be written, with the version Save gave
// it, so a write does not drop a newer version that came in meanwhile.
type queued struct {
	rec     engine.CallRecord
	version int64
}

// NewJournal returns the journal of the store.
func NewJournal(db *store.DB) *Journal {
	return &Journal{db: db, pending: map[string]queued{}, wake: make(chan struct{}, 1), maxPending: 10000}
}

// Save queues the call's current record.
func (j *Journal) Save(_ context.Context, rec engine.CallRecord) error {
	j.mu.Lock()
	if _, ok := j.pending[rec.ID]; !ok {
		j.order = append(j.order, rec.ID)
	}
	j.version++
	j.pending[rec.ID] = queued{rec: rec, version: j.version}
	n := len(j.order)
	j.mu.Unlock()
	if n == j.maxPending {
		logging.Logf("calling", "WARN: %d call records wait for the database", n)
	}
	select {
	case j.wake <- struct{}{}:
	default:
	}
	return nil
}

// batchSize is how many calls one transaction writes.
const batchSize = 200

// Run writes queued records until ctx ends, then writes what is left.
func (j *Journal) Run(ctx context.Context) {
	tick := time.NewTicker(250 * time.Millisecond)
	defer tick.Stop()
	for {
		select {
		case <-ctx.Done():
			flush, cancel := context.WithTimeout(context.Background(), 10*time.Second)
			_ = j.Flush(flush)
			cancel()
			return
		case <-j.wake:
		case <-tick.C:
		}
		if err := j.Flush(ctx); err != nil && ctx.Err() == nil {
			logging.Logf("calling", "WARN: call records not written yet: %v", err)
		}
	}
}

// Flush writes every queued record now.
func (j *Journal) Flush(ctx context.Context) error {
	for {
		j.mu.Lock()
		n := min(len(j.order), batchSize)
		ids := append([]string(nil), j.order[:n]...)
		batch := make([]queued, 0, n)
		for _, id := range ids {
			batch = append(batch, j.pending[id])
		}
		j.mu.Unlock()
		if n == 0 {
			return nil
		}
		if err := j.db.InTx(ctx, func(tx *store.Tx) error {
			for _, q := range batch {
				if err := writeCall(ctx, tx, q.rec); err != nil {
					return fmt.Errorf("call %s: %w", q.rec.ID, err)
				}
			}
			return nil
		}); err != nil {
			return err
		}
		j.mu.Lock()
		for i, id := range ids {
			// A newer version that came in meanwhile stays queued.
			if j.pending[id].version == batch[i].version {
				delete(j.pending, id)
			}
		}
		kept := j.order[:0]
		for _, id := range j.order {
			if _, ok := j.pending[id]; ok && !contains(kept, id) {
				kept = append(kept, id)
			}
		}
		j.order = kept
		j.mu.Unlock()
	}
}

func contains(list []string, s string) bool {
	for _, v := range list {
		if v == s {
			return true
		}
	}
	return false
}

func timeOrNil(t time.Time) any {
	if t.IsZero() {
		return nil
	}
	return store.TimeValue(t)
}

func deptID(s string) int64 {
	id, _ := parseID(s)
	return id
}

// writeCall replaces a call's rows with the record.
func writeCall(ctx context.Context, tx *store.Tx, r engine.CallRecord) error {
	answered := engine.Party{}
	if r.AnsweredBy != nil {
		answered = *r.AnsweredBy
	}
	presented := r.CallerIDPresented
	if _, err := tx.Exec(ctx, `DELETE FROM call_legs WHERE call_id = ?`, r.ID); err != nil {
		return err
	}
	if _, err := tx.Exec(ctx, `DELETE FROM call_segments WHERE call_id = ?`, r.ID); err != nil {
		return err
	}
	args := []any{r.ID, deptID(r.DepartmentID), string(r.Direction), r.From.Number, r.From.Name, r.From.ExtensionID, r.From.DeviceID,
		r.To.Number, r.To.Name, r.To.ExtensionID, answered.ExtensionID, answered.DeviceID, r.TrunkID, r.DID, r.OutboundRuleID,
		r.CallerIDReceived, presented, boolInt(r.Anonymous), boolInt(r.Emergency), store.TimeValue(r.StartedAt),
		timeOrNil(r.AnsweredAt), timeOrNil(r.EndedAt), r.RingDuration().Milliseconds(), r.TalkDuration().Milliseconds(),
		string(r.Outcome), string(r.EndedBy), int(r.Cause)}
	if _, err := tx.Exec(ctx, `INSERT INTO calls (id, department_id, direction, from_number, from_name, from_extension_id,
		from_device_id, to_number, to_name, to_extension_id, answered_extension_id, answered_device_id, trunk_id, did,
		outbound_rule_id, caller_id_received, caller_id_presented, anonymous, emergency, started_at, answered_at, ended_at,
		ring_ms, talk_ms, outcome, ended_by, cause) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
		ON CONFLICT (id) DO UPDATE SET department_id = excluded.department_id, direction = excluded.direction,
		from_number = excluded.from_number, from_name = excluded.from_name, from_extension_id = excluded.from_extension_id,
		from_device_id = excluded.from_device_id, to_number = excluded.to_number, to_name = excluded.to_name,
		to_extension_id = excluded.to_extension_id, answered_extension_id = excluded.answered_extension_id,
		answered_device_id = excluded.answered_device_id, trunk_id = excluded.trunk_id, did = excluded.did,
		outbound_rule_id = excluded.outbound_rule_id, caller_id_received = excluded.caller_id_received,
		caller_id_presented = excluded.caller_id_presented, anonymous = excluded.anonymous, emergency = excluded.emergency,
		started_at = excluded.started_at, answered_at = excluded.answered_at, ended_at = excluded.ended_at,
		ring_ms = excluded.ring_ms, talk_ms = excluded.talk_ms, outcome = excluded.outcome, ended_by = excluded.ended_by,
		cause = excluded.cause`, args...); err != nil {
		return err
	}
	for i, l := range r.Legs {
		if _, err := tx.Exec(ctx, `INSERT INTO call_legs (call_id, position, channel_id, role, extension_id, device_id, trunk_id,
			number, started_at, ringing_at, answered_at, ended_at, result, cause) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
			r.ID, i, string(l.Channel), string(l.Role), l.ExtensionID, l.DeviceID, l.TrunkID, l.Number, store.TimeValue(l.StartedAt),
			timeOrNil(l.RingingAt), timeOrNil(l.AnsweredAt), timeOrNil(l.EndedAt), string(l.Result), int(l.Cause)); err != nil {
			return err
		}
	}
	for i, s := range r.Segments {
		var ms int64
		if !s.EndedAt.IsZero() {
			ms = s.EndedAt.Sub(s.StartedAt).Milliseconds()
		}
		if _, err := tx.Exec(ctx, `INSERT INTO call_segments (call_id, position, kind, extension_id, device_id, trunk_id,
			target_kind, target_id, started_at, ended_at, duration_ms, result, detail) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
			r.ID, i, s.Kind, s.ExtensionID, s.DeviceID, s.TrunkID, string(s.Target.Kind), s.Target.ID, store.TimeValue(s.StartedAt),
			timeOrNil(s.EndedAt), ms, s.Result, s.Detail); err != nil {
			return err
		}
	}
	return nil
}

// Call is a call of the journal as the API answers it.
type Call struct {
	ID                  string        `json:"id"`
	DepartmentID        string        `json:"department_id"`
	Direction           string        `json:"direction"`
	FromNumber          string        `json:"from_number"`
	FromName            string        `json:"from_name"`
	FromExtensionID     string        `json:"from_extension_id"`
	FromDeviceID        string        `json:"from_device_id"`
	ToNumber            string        `json:"to_number"`
	ToName              string        `json:"to_name"`
	ToExtensionID       string        `json:"to_extension_id"`
	AnsweredExtensionID string        `json:"answered_extension_id"`
	AnsweredDeviceID    string        `json:"answered_device_id"`
	TrunkID             string        `json:"trunk_id"`
	DID                 string        `json:"did"`
	OutboundRuleID      string        `json:"outbound_rule_id"`
	CallerIDReceived    string        `json:"caller_id_received"`
	CallerIDPresented   string        `json:"caller_id_presented"`
	Anonymous           bool          `json:"anonymous"`
	Emergency           bool          `json:"emergency"`
	StartedAt           httpx.Time    `json:"started_at"`
	AnsweredAt          *httpx.Time   `json:"answered_at"`
	EndedAt             *httpx.Time   `json:"ended_at"`
	RingMS              int64         `json:"ring_ms"`
	TalkMS              int64         `json:"talk_ms"`
	Outcome             string        `json:"outcome"`
	EndedBy             string        `json:"ended_by"`
	Cause               int           `json:"cause"`
	Legs                []CallLeg     `json:"legs,omitempty"`
	Segments            []CallSegment `json:"segments,omitempty"`
}

// CallLeg is one channel of a call.
type CallLeg struct {
	ChannelID   string      `json:"channel_id"`
	Role        string      `json:"role"`
	ExtensionID string      `json:"extension_id"`
	DeviceID    string      `json:"device_id"`
	TrunkID     string      `json:"trunk_id"`
	Number      string      `json:"number"`
	StartedAt   httpx.Time  `json:"started_at"`
	RingingAt   *httpx.Time `json:"ringing_at"`
	AnsweredAt  *httpx.Time `json:"answered_at"`
	EndedAt     *httpx.Time `json:"ended_at"`
	Result      string      `json:"result"`
	Cause       int         `json:"cause"`
}

// CallSegment is one stretch of a call.
type CallSegment struct {
	Kind        string `json:"kind"`
	ExtensionID string `json:"extension_id"`
	DeviceID    string `json:"device_id"`
	TrunkID     string `json:"trunk_id"`
	// TargetKind and TargetID name what the stretch was about: the IVR
	// menu, the schedule of an office hours check.
	TargetKind string      `json:"target_kind"`
	TargetID   string      `json:"target_id"`
	StartedAt  httpx.Time  `json:"started_at"`
	EndedAt    *httpx.Time `json:"ended_at"`
	DurationMS int64       `json:"duration_ms"`
	Result     string      `json:"result"`
	// Detail is what happened there, such as the keys pressed in a menu.
	Detail string `json:"detail"`
}

// CallFilter narrows the call journal.
type CallFilter struct {
	// ExtensionID matches calls from, to or answered by the extension.
	ExtensionID string
	Direction   string
	Outcome     string
	TrunkID     string
	// Number matches the caller's or the called number.
	Number string
	From   time.Time
	To     time.Time
	// Own adds the calls of this extension to the scope: a person's own
	// calls need no permission.
	Own string
}

const callColumns = `c.id, c.department_id, c.direction, c.from_number, c.from_name, c.from_extension_id, c.from_device_id,
	c.to_number, c.to_name, c.to_extension_id, c.answered_extension_id, c.answered_device_id, c.trunk_id, c.did,
	c.outbound_rule_id, c.caller_id_received, c.caller_id_presented, c.anonymous, c.emergency, c.started_at,
	c.answered_at, c.ended_at, c.ring_ms, c.talk_ms, c.outcome, c.ended_by, c.cause`

func scanCall(s interface{ Scan(...any) error }) (Call, error) {
	var c Call
	var dept int64
	var anon, emerg int
	var answered, ended httpx.Time
	err := s.Scan(&c.ID, &dept, &c.Direction, &c.FromNumber, &c.FromName, &c.FromExtensionID, &c.FromDeviceID,
		&c.ToNumber, &c.ToName, &c.ToExtensionID, &c.AnsweredExtensionID, &c.AnsweredDeviceID, &c.TrunkID, &c.DID,
		&c.OutboundRuleID, &c.CallerIDReceived, &c.CallerIDPresented, &anon, &emerg, &c.StartedAt, &answered, &ended,
		&c.RingMS, &c.TalkMS, &c.Outcome, &c.EndedBy, &c.Cause)
	c.DepartmentID = idText(dept)
	if dept == 0 {
		c.DepartmentID = ""
	}
	c.Anonymous, c.Emergency = anon == 1, emerg == 1
	if !answered.IsZero() {
		c.AnsweredAt = &answered
	}
	if !ended.IsZero() {
		c.EndedAt = &ended
	}
	return c, err
}

// ListCalls lists the journal's calls, newest first.
func ListCalls(ctx context.Context, q store.Querier, scope access.Scope, f CallFilter, limit, offset int) ([]Call, int, error) {
	cond, args := scope.SQL("c.department_id")
	if f.Own != "" {
		cond = "(" + cond + " OR c.from_extension_id = ? OR c.to_extension_id = ? OR c.answered_extension_id = ?)"
		args = append(args, f.Own, f.Own, f.Own)
	}
	add := func(c string, v ...any) {
		cond += " AND " + c
		args = append(args, v...)
	}
	if f.ExtensionID != "" {
		add("(c.from_extension_id = ? OR c.to_extension_id = ? OR c.answered_extension_id = ?)", f.ExtensionID, f.ExtensionID, f.ExtensionID)
	}
	if f.Direction != "" {
		add("c.direction = ?", f.Direction)
	}
	if f.Outcome != "" {
		add("c.outcome = ?", f.Outcome)
	}
	if f.TrunkID != "" {
		add("c.trunk_id = ?", f.TrunkID)
	}
	if f.Number != "" {
		like := "%" + store.EscapeLike(strings.TrimSpace(f.Number)) + "%"
		add(`(c.from_number LIKE ? ESCAPE '\' OR c.to_number LIKE ? ESCAPE '\')`, like, like)
	}
	if !f.From.IsZero() {
		add("c.started_at >= ?", store.TimeValue(f.From))
	}
	if !f.To.IsZero() {
		add("c.started_at < ?", store.TimeValue(f.To))
	}
	total, err := count(ctx, q, `SELECT COUNT(*) FROM calls c WHERE `+cond, args...)
	if err != nil {
		return nil, 0, fmt.Errorf("count calls: %w", err)
	}
	rows, err := q.Query(ctx, `SELECT `+callColumns+` FROM calls c WHERE `+cond+` ORDER BY c.started_at DESC, c.id LIMIT ? OFFSET ?`,
		append(args, limit, offset)...)
	if err != nil {
		return nil, 0, fmt.Errorf("list calls: %w", err)
	}
	defer rows.Close()
	out := []Call{}
	for rows.Next() {
		c, err := scanCall(rows)
		if err != nil {
			return nil, 0, err
		}
		out = append(out, c)
	}
	return out, total, rows.Err()
}

// GetCall reads one call with its legs and segments.
func GetCall(ctx context.Context, q store.Querier, id string) (Call, bool, error) {
	c, err := scanCall(q.QueryRow(ctx, `SELECT `+callColumns+` FROM calls c WHERE c.id = ?`, id))
	if isNoRows(err) {
		return c, false, nil
	}
	if err != nil {
		return c, false, err
	}
	rows, err := q.Query(ctx, `SELECT channel_id, role, extension_id, device_id, trunk_id, number, started_at, ringing_at,
		answered_at, ended_at, result, cause FROM call_legs WHERE call_id = ? ORDER BY position`, id)
	if err != nil {
		return c, false, err
	}
	c.Legs = []CallLeg{}
	for rows.Next() {
		var l CallLeg
		var ringing, answered, ended httpx.Time
		if err := rows.Scan(&l.ChannelID, &l.Role, &l.ExtensionID, &l.DeviceID, &l.TrunkID, &l.Number, &l.StartedAt,
			&ringing, &answered, &ended, &l.Result, &l.Cause); err != nil {
			rows.Close()
			return c, false, err
		}
		l.RingingAt, l.AnsweredAt, l.EndedAt = optional(ringing), optional(answered), optional(ended)
		c.Legs = append(c.Legs, l)
	}
	rows.Close()
	if err := rows.Err(); err != nil {
		return c, false, err
	}
	rows, err = q.Query(ctx, `SELECT kind, extension_id, device_id, trunk_id, target_kind, target_id, started_at, ended_at,
		duration_ms, result, detail FROM call_segments WHERE call_id = ? ORDER BY position`, id)
	if err != nil {
		return c, false, err
	}
	defer rows.Close()
	c.Segments = []CallSegment{}
	for rows.Next() {
		var s CallSegment
		var ended httpx.Time
		if err := rows.Scan(&s.Kind, &s.ExtensionID, &s.DeviceID, &s.TrunkID, &s.TargetKind, &s.TargetID, &s.StartedAt, &ended,
			&s.DurationMS, &s.Result, &s.Detail); err != nil {
			return c, false, err
		}
		s.EndedAt = optional(ended)
		c.Segments = append(c.Segments, s)
	}
	return c, true, rows.Err()
}

func optional(t httpx.Time) *httpx.Time {
	if t.IsZero() {
		return nil
	}
	return &t
}

// RetentionDays is how many days the journal keeps a call: the saved
// setting, else DefaultRetentionDays; 0 keeps every call.
func RetentionDays(ctx context.Context, q store.Querier) int {
	v, err := config(ctx, q, KeyRetentionDays)
	if err != nil || v == "" {
		return DefaultRetentionDays
	}
	var n int
	if _, err := fmt.Sscan(v, &n); err != nil || n < 0 {
		return DefaultRetentionDays
	}
	return n
}

// JournalRule is the housekeeping rule of the call journal: calls older
// than the retention setting go, with their legs and segments.
func JournalRule(db *store.DB) housekeeping.Rule {
	return housekeeping.Rule{Name: "call journal", Table: "calls", Column: "started_at", Key: "id",
		Keep: func(ctx context.Context) time.Duration {
			return time.Duration(RetentionDays(ctx, db)) * 24 * time.Hour
		}}
}

// WriteCalls stores call records in the caller's transaction, as the
// journal does; the sample data uses it.
func WriteCalls(ctx context.Context, tx *store.Tx, recs []engine.CallRecord) error {
	for _, r := range recs {
		if err := writeCall(ctx, tx, r); err != nil {
			return err
		}
	}
	return nil
}
