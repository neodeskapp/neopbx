//go:build contract

package contract_test

import (
	"net/url"

	"github.com/neodeskapp/neopbx/neopbx-server/console/contract"
)

// Call recording: each role's turn lists the rules, makes a rule of the
// whole server, reads, changes and deletes it, then lists and plays the
// seeded recordings it may see (devseed's recordings step: 5eed...01 is a
// Support call of Mira Novak, ...03 one of Ben Schulz with Mira), reads
// the settings and asks for the recording of a call that does not run.
// The manager of Support deletes the failed recording ...05.
func init() {
	contract.Group("recordings",
		contract.Case{Name: "rules", Path: "/api/recording-rules", Query: url.Values{"limit": {"3"}}},
		contract.Case{Name: "rules-of-extensions", Path: "/api/recording-rules", Query: url.Values{"applies_to": {"extension"}}},
		contract.Case{
			Name: "rule-create", Method: "POST", Path: "/api/recording-rules",
			Body: map[string]any{"name": "Night line", "applies_to": "server", "direction": "inbound", "mode": "on_demand",
				"announcement": "notice", "retention_days": 14},
			Capture: map[string]string{"rule": "data.id"},
		},
		contract.Case{
			Name: "rule-create-bad-mode", Method: "POST", Path: "/api/recording-rules", Roles: contract.Roles("owner"),
			Body: map[string]any{"name": "Odd", "applies_to": "server", "mode": "sometimes"}, BadBody: "mode is not one of the modes",
		},
		contract.Case{
			Name: "rule-create-unknown-extension", Method: "POST", Path: "/api/recording-rules", Roles: contract.Roles("owner"),
			Body: map[string]any{"name": "Nobody", "applies_to": "extension", "target_id": "999999", "mode": "always"},
		},
		contract.Case{Name: "rule-read", Path: "/api/recording-rules/{rule}"},
		contract.Case{Name: "rule-update", Method: "PATCH", Path: "/api/recording-rules/{rule}", Body: map[string]any{"enabled": false, "position": 9}},
		contract.Case{Name: "rule-delete", Method: "DELETE", Path: "/api/recording-rules/{rule}"},
		contract.Case{Name: "list", Path: "/api/recordings", Query: url.Values{"limit": {"2"}}, Volatile: []string{"data.items[*].sha256"}},
		contract.Case{Name: "list-inbound", Path: "/api/recordings", Query: url.Values{"direction": {"inbound"}, "state": {"ready"}},
			Volatile: []string{"data.items[*].sha256"}},
		contract.Case{Name: "list-bad-time", Path: "/api/recordings", Query: url.Values{"from": {"yesterday"}}, Roles: contract.Roles("owner")},
		contract.Case{Name: "read", Path: "/api/recordings/5eed000000000001"},
		contract.Case{Name: "read-own", Path: "/api/recordings/5eed000000000003"},
		contract.Case{Name: "play-part", Path: "/api/recordings/5eed000000000003/audio", Headers: map[string]string{"Range": "bytes=0-99"}},
		contract.Case{Name: "download", Path: "/api/recordings/5eed000000000002/download"},
		contract.Case{Name: "settings", Path: "/api/recordings/settings", Volatile: []string{"data.storage.free_bytes"}},
		contract.Case{
			Name: "settings-bad-code", Method: "PATCH", Path: "/api/recordings/settings", Roles: contract.Roles("owner"),
			Body: map[string]any{"pause_code": "12"},
		},
		contract.Case{
			Name: "settings-save", Method: "PATCH", Path: "/api/recordings/settings", Roles: contract.Roles("owner"),
			Body: map[string]any{"retention_days": 90, "stereo": true}, Volatile: []string{"data.storage.free_bytes"},
		},
		contract.Case{Name: "call-state", Path: "/api/calls/nope/recording"},
		contract.Case{Name: "call-start", Method: "POST", Path: "/api/calls/nope/recording", Body: map[string]any{"action": "start"}},
		contract.Case{Name: "delete", Method: "DELETE", Path: "/api/recordings/5eed000000000005"},
	)
}
