//go:build contract

package contract_test

import (
	"net/url"

	"github.com/neodeskapp/neopbx/neopbx-server/console/contract"
)

// What the console's extension pages read on top of core calling: the
// list's filters, a bulk request checked without making anything, the
// registration state of devices, a department's number space and the DIDs
// of one extension. Nothing here changes the server.
func init() {
	owner := contract.Role("owner")
	contract.Group("extension-pages",
		contract.Case{
			Name: "seed-extension", Path: "/api/extensions", Query: url.Values{"q": {"200"}}, As: owner,
			Capture: map[string]string{"ext200": "data.items[0].id", "account200": "data.items[0].account_id"},
		},
		contract.Case{Name: "extensions-without-account", Path: "/api/extensions", Query: url.Values{"linked": {"false"}, "limit": {"3"}}},
		contract.Case{Name: "extensions-switched-off", Path: "/api/extensions", Query: url.Values{"enabled": {"false"}, "limit": {"3"}}},
		contract.Case{Name: "extension-of-account", Path: "/api/extensions", Query: url.Values{"account_id": {"{account200}"}}},
		contract.Case{Name: "extensions-bad-filter", Path: "/api/extensions", Query: url.Values{"linked": {"perhaps"}}, Roles: contract.Roles("owner")},
		contract.Case{
			Name: "bulk-check", Method: "POST", Path: "/api/extensions/bulk/check",
			Body: map[string]any{"items": []any{
				map[string]any{"number": "260", "name": "Meeting room"},
				map[string]any{"number": "260", "name": "Twin"},
				map[string]any{"number": "200", "name": "Taken"},
				map[string]any{"number": "112", "name": "Emergency"},
			}},
		},
		contract.Case{Name: "registrations", Path: "/api/devices/registrations", Query: url.Values{"extension_id": {"{ext200}"}}},
		contract.Case{Name: "space", Path: "/api/numbers/space"},
		contract.Case{Name: "numbers-search", Path: "/api/numbers", Query: url.Values{"q": {"20"}, "kind": {"extension"}}},
		contract.Case{
			Name: "dids-of-extension", Path: "/api/dids",
			Query: url.Values{"destination_kind": {"extension"}, "destination_id": {"{ext200}"}},
		},
	)
}
