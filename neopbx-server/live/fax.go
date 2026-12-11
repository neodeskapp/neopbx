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

// FaxReaders are who read a box without a permission: the accounts of a
// person's box or a team's box, and the members of a department's box.
type FaxReaders struct {
	Accounts    []int64
	Departments []int64
}

// PublishFax puts a fax event on the bus. It reaches everyone who may
// read the fax over HTTP: the box's readers, and accounts holding
// fax.view or fax.edit in the box's department.
func PublishFax(bus *events.Bus, f Fax, readers FaxReaders) {
	publish(bus, &Message{
		Type: TypeFax,
		Fax:  &f,
		Audience: Audience{
			Permission:        "fax.view",
			Permissions:       []string{"fax.edit"},
			Department:        parseID(f.DepartmentID),
			Accounts:          readers.Accounts,
			MemberDepartments: readers.Departments,
		},
	})
}
