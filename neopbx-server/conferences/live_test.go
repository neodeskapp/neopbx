package conferences

import (
	"slices"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store/storetest"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/events"
	"github.com/neodeskapp/neopbx/neopbx-server/live"
)

func TestAChangeOfARoomReachesItsModeratorsSockets(t *testing.T) {
	f := newFixture(t, storetest.SQLite(t))
	var ext int64
	if err := f.try(func(tx *store.Tx) error {
		var err error
		ext, err = f.calls.CreateExtension(f.ctx, tx, calling.Extension{Number: "201", DepartmentID: f.main, Name: "Alice", Enabled: true})
		return err
	}); err != nil {
		t.Fatal(err)
	}
	id, err := f.create(Input{Number: str("800"), Name: str("Weekly call"), ModeratorExtensionIDs: &[]string{idText(ext)}})
	if err != nil {
		t.Fatal(err)
	}
	room := idText(id)
	// The engine reads the room before anyone joins it.
	if _, ok, err := f.s.ConferenceRoom(f.ctx, room); !ok || err != nil {
		t.Fatalf("room %v %v", ok, err)
	}
	bus := events.NewBus()
	sub := bus.SubscribeBuffered(live.BusType, 4)
	f.s.Engine(bus, nil).OnChange(engine.ConferenceState{RoomID: room, DepartmentID: idText(f.main), Locked: true,
		Members: []engine.ConferenceMember{{CallID: "c1", Talking: true}, {CallID: "c2"}}})
	select {
	case ev := <-sub.Ch:
		m := ev.Payload.(*live.Message)
		if m.Type != live.TypeConference || m.Conference == nil || m.Conference.Participants != 2 || !m.Conference.Locked ||
			!slices.Equal(m.Conference.Talking, []string{"c1"}) {
			t.Fatalf("message %+v %+v", m, m.Conference)
		}
		if m.Audience.Permission != "conference.view" || m.Audience.Department != f.main || !slices.Equal(m.Audience.Extensions, []string{idText(ext)}) {
			t.Errorf("audience %+v", m.Audience)
		}
	default:
		t.Fatal("no live message")
	}
}
