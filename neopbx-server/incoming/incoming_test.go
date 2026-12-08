package incoming

import (
	"context"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/forwarding"
	"github.com/neodeskapp/neopbx/neopbx-server/ivr"
	"github.com/neodeskapp/neopbx/neopbx-server/queues/queuestore"
	"github.com/neodeskapp/neopbx/neopbx-server/ringgroups"
	"github.com/neodeskapp/neopbx/neopbx-server/voicemail"
)

// What a path says happens when nobody answers, from the settings of the
// destination's own part.

type records struct {
	groups map[int64]ringgroups.RingGroup
	queues map[int64]queuestore.Queue
	exts   map[int64]calling.Extension
	boxes  map[int64]voicemail.Box
}

func (records) Menu(context.Context, int64) (ivr.Menu, error) { return ivr.Menu{}, ivr.ErrNotFound }
func (r records) RingGroup(_ context.Context, id int64) (ringgroups.RingGroup, error) {
	if g, ok := r.groups[id]; ok {
		return g, nil
	}
	return ringgroups.RingGroup{}, ringgroups.ErrRingGroupNotFound
}
func (r records) Queue(_ context.Context, id int64) (queuestore.Queue, error) {
	if q, ok := r.queues[id]; ok {
		return q, nil
	}
	return queuestore.Queue{}, queuestore.ErrQueueNotFound
}
func (r records) Extension(_ context.Context, id int64) (calling.Extension, error) {
	if x, ok := r.exts[id]; ok {
		return x, nil
	}
	return calling.Extension{}, calling.ErrExtensionNotFound
}
func (r records) Box(_ context.Context, id int64) (voicemail.Box, error) {
	if b, ok := r.boxes[id]; ok {
		return b, nil
	}
	return voicemail.Box{}, voicemail.ErrNoBox
}

func TestTheStepAfterTheFirstFollowsTheDestinationsSettings(t *testing.T) {
	members := []ringgroups.Member{{ExtensionID: 1}, {ExtensionID: 2}, {ExtensionID: 3}}
	rec := records{
		groups: map[int64]ringgroups.RingGroup{
			1: {ID: 1, Strategy: ringgroups.StrategyRingAll, RingSeconds: 25, Members: members,
				NoAnswer: &calling.Destination{Kind: "voicemail", ID: "9"}},
			2: {ID: 2, Strategy: ringgroups.StrategyHunt, RingSeconds: 10, Members: members},
		},
		queues: map[int64]queuestore.Queue{
			1: {ID: 1, MaxWaitSeconds: 90, TimeoutDestination: &calling.Destination{Kind: "voicemail", ID: "9"}, Strategy: "ring_all"},
			2: {ID: 2, Strategy: "ring_all"},
		},
		exts: map[int64]calling.Extension{
			1: {ID: 1, Number: "201", Name: "Jonas Weber", RingSeconds: 20},
			2: {ID: 2, Number: "202", Name: "Lea Brandt"},
			3: {ID: 3, Number: "203", Name: "Lukas Meyer"},
		},
		boxes: map[int64]voicemail.Box{
			1: {ID: 11, Enabled: true, TakeUnanswered: true},
			3: {ID: 13, Enabled: true, TakeUnanswered: true},
		},
	}
	trunk := engine.Trunk{ID: "1", Enabled: true, Inbound: true}
	r := &engine.Routing{Trunks: map[string]engine.Trunk{"1": trunk}, DIDs: map[string]engine.DID{}}
	var dids []calling.DID
	add := func(number, kind, id string) {
		r.DIDs[number] = engine.DID{Number: number, TrunkID: "1", Destination: engine.Ref{Kind: engine.DestinationKind(kind), ID: id}}
		dids = append(dids, calling.DID{ID: int64(len(dids) + 1), Number: number, TrunkID: 1})
	}
	add("+493023125600", ringgroups.KindRingGroup, "1")
	add("+493023125601", ringgroups.KindRingGroup, "2")
	add("+493023125700", "queue", "1")
	add("+493023125701", "queue", "2")
	add("+493023125201", calling.KindExtension, "1")
	add("+493023125202", calling.KindExtension, "2")
	add("+493023125203", calling.KindExtension, "3")

	now := time.Date(2026, 12, 7, 10, 0, 0, 0, time.UTC)
	states := map[string]forwarding.State{
		// Lea is on do not disturb and sends callers to her mobile.
		"2": {ExtensionID: "2", Status: forwarding.DND, Profiles: map[forwarding.Status]forwarding.Profile{
			forwarding.DND: {Status: forwarding.DND, Forward: forwarding.Rules{NoAnswer: forwarding.Rule{
				External: &forwarding.Target{Kind: forwarding.KindMyMobile}}}}}},
	}
	s := Sources{Routing: r, Records: rec, Now: now,
		Statuses: func(_ context.Context, id string) (forwarding.State, error) {
			if st, ok := states[id]; ok {
				return st, nil
			}
			return forwarding.DefaultState(id), nil
		},
		// Lukas has no device online.
		Online: func(id, _ int64) (int, bool) {
			if id == 3 {
				return 0, true
			}
			return 1, true
		},
	}
	paths, err := Paths(context.Background(), s, dids)
	if err != nil {
		t.Fatal(err)
	}
	type want struct {
		kind, id, when string
		after          int
	}
	cases := []want{
		{"voicemail", "9", WhenNoAnswer, 25}, // ring all: the group's ring time
		{KindEnd, "", WhenNoAnswer, 30},      // hunt: ten seconds for each of three
		{"voicemail", "9", WhenNoAnswer, 90}, // the queue's maximum wait
		{},                                   // a queue without one: the caller waits
		{KindPersonalVoicemail, "11", WhenNoAnswer, 20}, // Jonas's ring time, then his box
		{forwarding.KindMyMobile, "2", WhenAtOnce, 0},   // do not disturb rings nothing
		{KindPersonalVoicemail, "13", WhenAtOnce, 0},    // no device online
	}
	for i, w := range cases {
		p := paths[i]
		if w.kind == "" {
			if len(p.Open) != 1 {
				t.Errorf("%s: %+v", p.Number, p.Open)
			}
			continue
		}
		if len(p.Open) != 2 {
			t.Errorf("%s: %+v", p.Number, p.Open)
			continue
		}
		got := p.Open[1]
		if got.Kind != w.kind || got.ID != w.id || got.When != w.when || got.AfterSeconds != w.after {
			t.Errorf("%s: next %+v, want %+v", p.Number, got, w)
		}
	}
	if !paths[6].Open[0].Offline || paths[4].Open[0].Offline {
		t.Errorf("offline: %+v %+v", paths[6].Open[0], paths[4].Open[0])
	}
	if paths[0].Closed != nil || paths[0].Schedule != nil {
		t.Errorf("a number without office hours: %+v", paths[0])
	}
}

func TestAPathOnALineThatIsOffRefusesCalls(t *testing.T) {
	r := &engine.Routing{Trunks: map[string]engine.Trunk{"1": {ID: "1", Enabled: false, Inbound: true}},
		DIDs: map[string]engine.DID{"+493023125100": {Number: "+493023125100", TrunkID: "1",
			Destination: engine.Ref{Kind: engine.DestinationExtension, ID: "1"}}}}
	paths, err := Paths(context.Background(), Sources{Routing: r, Records: records{}}, []calling.DID{{ID: 1, Number: "+493023125100", TrunkID: 1}})
	if err != nil {
		t.Fatal(err)
	}
	if got := paths[0].Open; len(got) != 1 || got[0].Kind != KindRefuse || got[0].Reason != ReasonLineOff {
		t.Errorf("path %+v", got)
	}
}
