package conferences

import (
	"context"
	"strconv"

	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/events"
	"github.com/neodeskapp/neopbx/neopbx-server/live"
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
			speakers := []string{}
			for _, m := range st.Members {
				if m.Talking {
					if talking != "" {
						talking += ","
					}
					talking += m.CallID
					speakers = append(speakers, m.CallID)
				}
			}
			bus.Publish(events.Event{Type: EventChanged, Data: map[string]string{
				"room_id": st.RoomID, "department_id": st.DepartmentID, "participants": strconv.Itoa(len(st.Members)),
				"locked": strconv.FormatBool(st.Locked), "talking": talking,
			}})
			live.PublishConference(bus, live.ConferenceRoom{ID: st.RoomID, DepartmentID: st.DepartmentID,
				Participants: len(st.Members), Locked: st.Locked, Talking: speakers}, s.moderators(st.RoomID))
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

// moderators are the moderator extensions of a room as last loaded. It
// reads no database: OnChange runs in the engine's loop.
func (s *Store) moderators(roomID string) []string {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.rooms[roomID].ModeratorExtensionIDs
}
