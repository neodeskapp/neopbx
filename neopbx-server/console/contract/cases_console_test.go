//go:build contract

package contract_test

import (
	"net/url"

	"github.com/neodeskapp/neopbx/neopbx-server/console/contract"
)

// What the console's shell asks around every page: the bootstrap, the
// language and accessibility settings, notifications, search, avatars and
// the files the page loads first.
func init() {
	defaults := map[string]any{
		"reduce_motion": "system", "more_contrast": "system", "underline_links": false,
		"readable_font": false, "no_single_key_shortcuts": false, "pause_live_updates": false,
	}
	contract.Group("console",
		contract.Case{Name: "bootstrap", Path: "/api/console/bootstrap", Volatile: []string{"data.lang.strings_url"}},
		// Earlier case groups add audit entries that can push a department
		// admin's home answer across the 1 KB gzip threshold; ask for identity
		// so the headers stay independent of case order and host disk state.
		contract.Case{
			Name: "home", Path: "/api/console/home",
			Headers:  map[string]string{"Accept-Encoding": "identity"},
			Volatile: []string{"data.attention", "data.figures.version.current", "data.recent_activity"},
		},
		contract.Case{
			Name: "home-head", Method: "HEAD", Path: "/api/console/home",
			Headers: map[string]string{"Accept-Encoding": "identity"},
			Roles:   contract.Roles("owner"),
		},
		// The texts are the language files; a golden of them would only
		// repeat those. The schema check still reads every answer.
		contract.Case{Name: "strings", Path: "/api/console/strings/de", Volatile: []string{"$"}},
		contract.Case{Name: "strings-unknown", Path: "/api/console/strings/xx", Volatile: []string{"$"}},
		contract.Case{Name: "language", Method: "PUT", Path: "/api/console/language", Body: map[string]any{"code": "de"}},
		contract.Case{Name: "language-unknown", Method: "PUT", Path: "/api/console/language", Body: map[string]any{"code": "xx"}},
		contract.Case{Name: "language-back", Method: "PUT", Path: "/api/console/language", Body: map[string]any{"code": "en"}},
		contract.Case{
			Name: "accessibility", Method: "PUT", Path: "/api/accessibility",
			Body: map[string]any{
				"reduce_motion": "on", "more_contrast": "off", "underline_links": true,
				"readable_font": true, "no_single_key_shortcuts": false, "pause_live_updates": true,
			},
		},
		contract.Case{
			Name: "accessibility-unknown", Method: "PUT", Path: "/api/accessibility",
			Body: map[string]any{"reduce_motion": "sometimes"}, BadBody: "reduce_motion is system, on or off",
			Roles: contract.Roles("user"),
		},
		contract.Case{Name: "accessibility-back", Method: "PUT", Path: "/api/accessibility", Body: defaults},
		contract.Case{Name: "notifications", Path: "/api/notifications", Query: url.Values{"limit": {"5"}}},
		contract.Case{Name: "notification-missing", Method: "POST", Path: "/api/notifications/999999999/read"},
		contract.Case{Name: "notifications-read-all", Method: "POST", Path: "/api/notifications/read-all"},
		contract.Case{Name: "search", Path: "/api/search", Query: url.Values{"q": {"fern"}, "limit": {"5"}}},
		contract.Case{Name: "search-empty", Path: "/api/search", Query: url.Values{"q": {""}}},
		contract.Case{
			Name: "me-for-avatar", Path: "/api/me",
			Capture: map[string]string{"me": "data.id"},
		},
		contract.Case{Name: "avatars", Path: "/api/users/avatars"},
		contract.Case{Name: "avatar-none", Path: "/api/users/{me}/avatar"},
		contract.Case{Name: "boot-script", Path: "/console-boot.js", Roles: contract.Roles("signed-out", "owner"), Volatile: []string{"$"}},
		contract.Case{Name: "branding-css", Path: "/css/branding.css", Roles: contract.Roles("signed-out", "owner")},
		contract.Case{Name: "favicon", Path: "/branding/favicon.svg", Roles: contract.Roles("signed-out", "owner")},
	)
}
