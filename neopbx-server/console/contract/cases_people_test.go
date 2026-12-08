//go:build contract

package contract_test

import (
	"net/url"

	"github.com/neodeskapp/neopbx/neopbx-server/console/contract"
)

// People: the accounts with their extension and reach, as the People page
// reads them. Each role lists what its scope reaches and reads one person
// it found; a role without account.view shows its refusal.
func init() {
	contract.Group("people",
		contract.Case{Name: "list", Path: "/api/people", Query: url.Values{"limit": {"3"}}},
		contract.Case{
			Name: "list-filtered", Path: "/api/people", Query: url.Values{"q": {"schulz"}},
			Capture: map[string]string{"person": "data.items[0].user.id"},
		},
		contract.Case{Name: "list-no-device", Path: "/api/people", Query: url.Values{"reach": {"no_device"}, "limit": {"3"}}},
		contract.Case{Name: "list-bad-reach", Path: "/api/people", Query: url.Values{"reach": {"lost"}}, Roles: contract.Roles("owner")},
		contract.Case{Name: "read", Path: "/api/people/{person}"},
		contract.Case{Name: "read-missing", Path: "/api/people/999999999", Roles: contract.Roles("owner")},
	)
}
