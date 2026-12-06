package live

import (
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/events"
)

// Queue is a queue's live numbers as the queue engine publishes them
// after every change: who waits and what its agents do. The counters of
// the day are not in it; a page that shows them reads them again from its
// route when the message comes (the wallboard, the queue's live view).
type Queue struct {
	ID                  string      `json:"id"`
	DepartmentID        string      `json:"department_id"`
	Waiting             int         `json:"waiting"`
	LongestWaitingSince *httpx.Time `json:"longest_waiting_since"`
	Agents              QueueAgents `json:"agents"`
}

// QueueAgents counts a queue's agents by state.
type QueueAgents struct {
	Available int `json:"available"`
	Ringing   int `json:"ringing"`
	Busy      int `json:"busy"`
	WrapUp    int `json:"wrap_up"`
	OnBreak   int `json:"on_break"`
	LoggedOut int `json:"logged_out"`
}

// PublishQueue puts a queue message on the bus. It reaches queue.view in
// the queue's department and the queue's supervisors (their extensions).
func PublishQueue(bus *events.Bus, q Queue, at httpx.Time, supervisors []string) {
	if bus == nil {
		return
	}
	m := &Message{Type: TypeQueue, At: at, Queue: &q,
		Audience: Audience{Permission: "queue.view", Department: parseID(q.DepartmentID), Extensions: supervisors}}
	bus.Publish(events.Event{Type: BusType, Payload: m})
}
