//go:build contract

package contract_test

import (
	"github.com/neodeskapp/neopbx/neopbx-server/console/contract"
)

// The server's own administration (docs/system.md): updates, storage,
// system notifications, mail templates, the advanced settings and the
// standby server. Every route needs server.config (the standby's changes
// backup.restore), so the turns are signed out, a manager (refused), a
// system admin and the owner. Writes go with a token the system admin
// makes and revokes, so no step-up reaches the groups after this one, and
// every change is put back in the same turn. The test stack points the
// release source at a closed port, so a check fails the same way every
// time and never leaves the machine.
func init() {
	admins := contract.Roles("signed-out", "manager", "system_admin")
	admin := contract.Roles("system_admin")
	bearer := map[string]string{"Authorization": "Bearer {secret:sysadmin_token}"}
	write := func(c contract.Case) contract.Case {
		c.Roles, c.Headers, c.NoCookies = admin, bearer, true
		return c
	}
	cases := []contract.Case{
		{Name: "token", Method: "POST", Path: "/api/tokens", Roles: admin,
			Body:          map[string]any{"name": "System script", "permissions": []string{"server.config"}},
			Capture:       map[string]string{"sysadmin_token_id": "data.item.id"},
			CaptureSecret: map[string]string{"sysadmin_token": "data.token"}},

		// Updates
		{Name: "updates", Path: "/api/system/updates", Roles: admins},
		{Name: "updates-install-without-step-up", Method: "POST", Path: "/api/system/updates/install", Roles: admins},
		write(contract.Case{Name: "updates-check", Method: "POST", Path: "/api/system/updates/check", Volatile: []string{"data.checked_at"}}),
		write(contract.Case{Name: "updates-install-nothing", Method: "POST", Path: "/api/system/updates/install"}),
		write(contract.Case{Name: "updates-cancel-nothing", Method: "DELETE", Path: "/api/system/updates/request"}),
		{Name: "update-settings", Path: "/api/settings/updates", Roles: admins},
		write(contract.Case{Name: "update-settings-bad", Method: "PUT", Path: "/api/settings/updates", Body: map[string]any{"channel": "nightly"},
			BadBody: "the channel is not one of the two"}),
		write(contract.Case{Name: "update-settings-save", Method: "PUT", Path: "/api/settings/updates", Body: map[string]any{"channel": "prerelease"}}),
		write(contract.Case{Name: "update-settings-back", Method: "PUT", Path: "/api/settings/updates", Body: map[string]any{"channel": "stable"}}),

		// Storage: the sizes and the disks differ on every machine
		{Name: "storage", Path: "/api/system/storage", Roles: admins, Volatile: []string{"data.measured_at", "data.disks", "data.areas"}},
		write(contract.Case{Name: "storage-measure", Method: "POST", Path: "/api/system/storage/measure",
			Volatile: []string{"data.measured_at", "data.disks", "data.areas"}}),
		{Name: "storage-settings", Path: "/api/settings/storage", Roles: admins},
		write(contract.Case{Name: "storage-settings-bad", Method: "PUT", Path: "/api/settings/storage", Body: map[string]any{"low_free_percent": 4}}),
		write(contract.Case{Name: "storage-settings-save", Method: "PUT", Path: "/api/settings/storage", Body: map[string]any{"low_free_percent": 20}}),
		write(contract.Case{Name: "storage-settings-back", Method: "PUT", Path: "/api/settings/storage", Body: map[string]any{"low_free_percent": 15}}),

		// System notifications
		{Name: "alerts", Path: "/api/settings/alerts", Roles: admins},
		write(contract.Case{Name: "alerts-bad-address", Method: "PUT", Path: "/api/settings/alerts", Body: map[string]any{"addresses": []string{"no address"}}}),
		write(contract.Case{Name: "alerts-save", Method: "PUT", Path: "/api/settings/alerts",
			Body: map[string]any{"addresses": []string{"oncall@fernhill-it.example"}, "topics": map[string]any{"attack": true}, "interval_minutes": 15}}),
		write(contract.Case{Name: "alerts-test", Method: "POST", Path: "/api/settings/alerts/test"}),
		write(contract.Case{Name: "alerts-back", Method: "PUT", Path: "/api/settings/alerts",
			Body: map[string]any{"addresses": []string{}, "topics": map[string]any{"attack": false}, "interval_minutes": 60}}),
	}
	cases = append(cases, contract.Case{Name: "token-revoke", Method: "DELETE", Path: "/api/tokens/{sysadmin_token_id}", Roles: admin})
	contract.Group("sysadmin", cases...)
}
