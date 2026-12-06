//go:build contract

package contract_test

import (
	"net/url"

	"github.com/neodeskapp/neopbx/neopbx-server/console/contract"
)

// The routes the console pages of trunks, numbers and call rules use
// besides the records: the destinations to pick from, DIDs by range and
// by filter, the order of the outbound rules, a new REGISTER and the
// countries. Each turn makes a trunk that is off, adds a range of three
// DIDs to it and removes both again. The stack runs without Asterisk, so
// the REGISTER answers that.
func init() {
	owner := contract.Role("owner")
	contract.Group("callingpages",
		contract.Case{Name: "destinations", Path: "/api/destinations", Query: url.Values{"limit": {"3"}}},
		contract.Case{Name: "destinations-search", Path: "/api/destinations", Query: url.Values{"q": {"200"}, "kind": {"extension"}}},
		contract.Case{Name: "destinations-bad-ref", Path: "/api/destinations", Query: url.Values{"ref": {"nothing"}}, Roles: contract.Roles("owner")},
		contract.Case{Name: "countries", Path: "/api/calling/countries"},
		contract.Case{Name: "dids-search", Path: "/api/dids", Query: url.Values{"q": {"23125000"}}},
		contract.Case{
			Name: "trunk", Method: "POST", Path: "/api/trunks", As: owner,
			Body: map[string]any{"name": "Contract range carrier", "template_id": "generic", "transport": "udp", "enabled": false,
				"settings": map[string]any{"mode": "address", "host": "192.0.2.20"}},
			Capture: map[string]string{"trunk": "data.id"},
		},
		contract.Case{Name: "trunk-register", Method: "POST", Path: "/api/trunks/{trunk}/register"},
		contract.Case{
			Name: "did-range", Method: "POST", Path: "/api/dids/range",
			Body:    map[string]any{"first": "+493023125700", "last": "+493023125702", "trunk_id": "{trunk}", "name": "Contract block"},
			Capture: map[string]string{"r0": "data.items[0].id", "r1": "data.items[1].id", "r2": "data.items[2].id"},
		},
		contract.Case{
			Name: "did-range-backwards", Method: "POST", Path: "/api/dids/range", Roles: contract.Roles("owner"),
			Body: map[string]any{"first": "+493023125799", "last": "+493023125790", "trunk_id": "{trunk}"},
		},
		contract.Case{Name: "dids-of-trunk", Path: "/api/dids", Query: url.Values{"trunk_id": {"{trunk}"}, "q": {"contract"}}},
		contract.Case{
			Name: "outbound-order-stale", Method: "PUT", Path: "/api/outbound-rules/order",
			Body: map[string]any{"ids": []string{"999999999"}},
		},
		// Clean up as the owner, whoever made the numbers.
		contract.Case{Name: "range-left-0", Method: "DELETE", Path: "/api/dids/{r0}", As: owner},
		contract.Case{Name: "range-left-1", Method: "DELETE", Path: "/api/dids/{r1}", As: owner},
		contract.Case{Name: "range-left-2", Method: "DELETE", Path: "/api/dids/{r2}", As: owner},
		contract.Case{Name: "trunk-left", Method: "DELETE", Path: "/api/trunks/{trunk}", As: owner},
	)
}
