package conferences

import (
	"context"
	"strconv"

	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/events"
)

// EventChanged is the bus event after someone joined or left a room,
// started or stopped talking, or a moderator changed the room. Data:
// room_id, department_id, participants (how many are in it), locked
// ("true" or "false") and talking (the call ids of who speaks, separated
// by commas).
const EventChanged events.Type = "conference_changed"

// Engine is the engine's conference rooms: the rooms, the PIN check, the
// prompts and the bus event.
func (s *Store) Engine(bus *events.Bus, speak engine.Speaker) *engine.Conferences {
	return &engine.Conferences{
		Source: s,
		Speak:  speak,
		OnChange: func(st engine.ConferenceState) {
			if bus == nil {
				return
			}
			talking := ""
			for _, m := range st.Members {
				if m.Talking {
					if talking != "" {
						talking += ","
					}
					talking += m.CallID
				}
			}
			bus.Publish(events.Event{Type: EventChanged, Data: map[string]string{
				"room_id": st.RoomID, "department_id": st.DepartmentID, "participants": strconv.Itoa(len(st.Members)),
				"locked": strconv.FormatBool(st.Locked), "talking": talking,
			}})
		},
	}
}

type directory struct {
	engine.Directory
	s *Store
}

// Directory wraps the engine's directory: a room's number resolves to the
// room.
func (s *Store) Directory(inner engine.Directory) engine.Directory {
	return directory{Directory: inner, s: s}
}

func (d directory) ResolveNumber(ctx context.Context, number string) (engine.Destination, error) {
	if rooms, err := d.s.load(ctx); err == nil {
		for _, r := range rooms {
			if r.Number == number {
				return engine.Destination{Kind: engine.DestinationConferenceRoom, ID: r.ID, Number: number}, nil
			}
		}
	}
	return d.Directory.ResolveNumber(ctx, number)
}
