//go:build contract

package contract_test

import (
	"encoding/base64"

	"github.com/neodeskapp/neopbx/neopbx-server/console/contract"
)

// The settings pages: General, Network and Appearance. Every route needs
// server.config, so the turns are signed out, a manager (refused) and a
// system admin. Each change is put back in the same turn, so the next
// turn and the groups after this one see the seeded server.
func init() {
	admins := contract.Roles("signed-out", "manager", "system_admin")
	light := map[string]any{
		"bgPrimary": "#ffffff", "bgSecondary": "#f3f4f4", "bgTertiary": "#e8ebeb", "bgElevated": "#ffffff",
		"textPrimary": "#1b1e1f", "textSecondary": "#566064", "borderPrimary": "#7e888b", "borderSecondary": "#dde1e2",
		"accentBlue": "#1b62cf", "accentGreen": "#1c793b", "accentRed": "#b3261e", "accentYellow": "#875b00",
		"accentPurple": "#4a5a62",
	}
	dark := map[string]any{
		"bgPrimary": "#141616", "bgSecondary": "#1b1e1e", "bgTertiary": "#262a2a", "bgElevated": "#1f2323",
		"textPrimary": "#e4e7e7", "textSecondary": "#a3abad", "borderPrimary": "#6a7474", "borderSecondary": "#2c3131",
		"accentBlue": "#58a6ff", "accentGreen": "#72c98c", "accentRed": "#ff8f80", "accentYellow": "#e3b85a",
		"accentPurple": "#a9bcc4",
	}
	svg := func(markup string) map[string]any {
		return map[string]any{"content_type": "image/svg+xml", "data_base64": base64.StdEncoding.EncodeToString([]byte(markup))}
	}
	contract.Group("settings",
		// General
		contract.Case{Name: "general", Path: "/api/settings/general", Roles: admins},
		contract.Case{
			Name: "general-save", Method: "PATCH", Path: "/api/settings/general",
			Body: map[string]any{"server_name": "Fernhill IT test bench", "default_clock": "24h"}, Roles: admins,
		},
		contract.Case{
			Name: "general-back", Method: "PATCH", Path: "/api/settings/general",
			Body: map[string]any{"server_name": "Fernhill IT head office", "default_clock": ""}, Roles: admins,
		},
		contract.Case{
			Name: "general-bad-zone", Method: "PATCH", Path: "/api/settings/general",
			Body: map[string]any{"time_zone": "Mars/Base"}, Roles: contract.Roles("system_admin"),
		},
		// Network: the stack runs without Asterisk, so a save applies nothing
		contract.Case{Name: "network", Path: "/api/settings/network", Roles: admins},
		contract.Case{
			Name: "network-save", Method: "PATCH", Path: "/api/settings/network",
			Body: map[string]any{"rtp_port_end": 11999}, Roles: admins,
		},
		contract.Case{
			Name: "network-back", Method: "PATCH", Path: "/api/settings/network",
			Body: map[string]any{"rtp_port_end": 10999}, Roles: admins,
		},
		contract.Case{
			Name: "network-sip-in-audio-range", Method: "PATCH", Path: "/api/settings/network",
			Body: map[string]any{"sip_port": 10500}, Roles: contract.Roles("system_admin"),
		},
		// Appearance
		contract.Case{Name: "appearance", Path: "/api/settings/appearance", Roles: admins},
		contract.Case{
			Name: "appearance-save", Method: "PATCH", Path: "/api/settings/appearance",
			Body: map[string]any{"footer_text": "Run by Fernhill IT"}, Roles: admins,
		},
		contract.Case{
			Name: "appearance-back", Method: "PATCH", Path: "/api/settings/appearance",
			Body: map[string]any{"footer_text": ""}, Roles: admins,
		},
		contract.Case{
			Name: "appearance-pale-accent", Method: "PATCH", Path: "/api/settings/appearance",
			Body: map[string]any{"accent_light": "#9ec5ff"}, Roles: contract.Roles("system_admin"),
		},
		contract.Case{
			Name: "theme-create", Method: "POST", Path: "/api/settings/appearance/themes",
			Body:    map[string]any{"name": "Contract sand", "light": light, "dark": dark},
			Capture: map[string]string{"theme_id": "data.id"}, Roles: admins,
		},
		contract.Case{
			Name: "theme-rename", Method: "PATCH", Path: "/api/settings/appearance/themes/{theme_id}",
			Body: map[string]any{"name": "Contract dune"}, Roles: admins,
		},
		contract.Case{
			Name: "theme-delete", Method: "DELETE", Path: "/api/settings/appearance/themes/{theme_id}", Roles: admins,
		},
		contract.Case{
			Name: "favicon-upload", Method: "PUT", Path: "/api/settings/appearance/files/favicon",
			Body:  svg(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16"><circle cx="8" cy="8" r="8" fill="#0b5c2e"/></svg>`),
			Roles: admins,
		},
		contract.Case{Name: "favicon", Path: "/branding/favicon.svg", Roles: contract.Roles("signed-out")},
		contract.Case{
			Name: "favicon-remove", Method: "DELETE", Path: "/api/settings/appearance/files/favicon", Roles: admins,
		},
		contract.Case{
			Name: "logo-with-script", Method: "PUT", Path: "/api/settings/appearance/files/logo",
			Body:  svg(`<svg xmlns="http://www.w3.org/2000/svg"><script>alert(1)</script></svg>`),
			Roles: contract.Roles("system_admin"),
		},
		contract.Case{Name: "logo-none", Path: "/branding/logo", Roles: contract.Roles("signed-out")},
		contract.Case{Name: "logo-dark-none", Path: "/branding/logo-dark", Roles: contract.Roles("signed-out")},
	)
}
