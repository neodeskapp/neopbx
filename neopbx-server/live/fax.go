package live

import "github.com/neodeskapp/neopbx/neopbx-server/events"

// TypeFax is a change of a fax: it arrived or was queued, its sending
// went on, it was read, marked unread or deleted. The web caller's Fax
// tab loads its list and its count again.
const TypeFax = "fax.changed"

// Fax is a change of a fax in a box.
type Fax struct {
	ID           string `json:"id"`
	BoxID        string `json:"box_id"`
	DepartmentID string `json:"department_id"`
	Direction    string `json:"direction"`
	Status       string `json:"status"`
	// Event says what happened: received, queued, sending, sent, failed,
	// retry_scheduled, cancelled, read, unread or deleted.
	Event string `json:"event"`
}

// PublishFax puts a fax event on the bus for whoever may read the fax
// over HTTP: the accounts that read its box themselves, and the accounts
// whose permissions reach the box (reach, the fax package's rule).
func PublishFax(bus *events.Bus, f Fax, readers []int64, reach func(Granter) bool) {
	publish(bus, &Message{Type: TypeFax, Fax: &f, Audience: Audience{Accounts: readers, Reach: reach}})
}
