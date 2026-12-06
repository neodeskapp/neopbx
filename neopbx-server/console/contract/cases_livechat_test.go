//go:build contract

package contract_test

import (
	"net/url"

	"github.com/neodeskapp/neopbx/neopbx-server/console/contract"
)

// Live chat widgets (docs/live-chat.md). The seed gives Fernhill IT two
// widgets and three visitors. Each role tries the console's routes on a
// widget the owner makes for its turn; the owner then plays a visitor on
// the public routes of that widget, which has no challenge so a case can
// open a session, and from an origin the widget lists. The test stack has
// no chat, so a visitor's message is refused as unavailable. No case
// blocks an address: the block would shut the suite's own client out.
func init() {
	owner := contract.Roles("owner")
	origin := "https://contract.fernhill.example"
	site := map[string]string{"Origin": origin}
	key := []string{"data.public_key"}
	other := map[string]string{"Origin": "https://evil.example"}
	visitor := func(c contract.Case) contract.Case {
		c.Roles, c.NoSession, c.NoCookies, c.NoCSRF = owner, true, true, true
		if c.Headers == nil {
			c.Headers = site
		}
		if c.Method == "POST" && c.RawBody != "" && c.ContentType == "" {
			c.ContentType = "text/plain;charset=UTF-8"
		}
		return c
	}
	contract.Group("live-chat",
		contract.Case{Name: "list", Path: "/api/live-chat/widgets", Query: url.Values{"limit": {"10"}}, Volatile: []string{"data.items[*].public_key"}},
		contract.Case{
			Name: "setup", Method: "POST", Path: "/api/live-chat/widgets", As: "owner",
			Body: map[string]any{"name": "Contract widget", "allowed_origins": []string{origin}, "challenge": "off",
				"prechat": map[string]any{"name": "required", "email": "optional", "phone": "off"}},
			Capture: map[string]string{"widget": "data.id", "key": "data.public_key"}, Volatile: key,
		},
		contract.Case{
			Name: "create-bad-origin", Method: "POST", Path: "/api/live-chat/widgets",
			Body: map[string]any{"name": "Shop", "allowed_origins": []string{"http://shop.fernhill.example"}},
		},
		contract.Case{
			Name: "create", Method: "POST", Path: "/api/live-chat/widgets",
			Body:    map[string]any{"name": "Second site", "allowed_origins": []string{"https://second.fernhill.example"}},
			Capture: map[string]string{"second": "data.id"}, Volatile: key,
		},
		contract.Case{Name: "read", Path: "/api/live-chat/widgets/{widget}", Volatile: key},
		contract.Case{Name: "missing", Path: "/api/live-chat/widgets/999999999", Roles: owner},
		contract.Case{
			Name: "change", Method: "PATCH", Path: "/api/live-chat/widgets/{second}", Volatile: key,
			Body: map[string]any{"look": map[string]any{"color": "#2e7d32", "position": "start", "style": "bar", "theme": "dark",
				"show_on_mobile": false, "agent_display": "default", "agent_name": "Fernhill"},
				"texts": map[string]any{"de": map[string]any{"title": "Hallo", "greeting_online": "", "greeting_offline": "", "privacy_notice": ""}}},
		},
		contract.Case{
			Name: "change-bad-limits", Method: "PATCH", Path: "/api/live-chat/widgets/{second}", Roles: owner,
			Body: map[string]any{"limits": map[string]any{"sessions_per_hour": 0, "messages_per_minute": 20, "calls_per_hour": 3,
				"calls_at_once": 5, "max_call_seconds": 1800}},
			BadBody: "no new chats an hour",
		},
		contract.Case{Name: "embed", Path: "/api/live-chat/widgets/{widget}/embed", Volatile: []string{"data.snippet", "data.public_key"}},
		contract.Case{Name: "new-key", Method: "POST", Path: "/api/live-chat/widgets/{second}/key", Volatile: []string{"data.public_key"}},
		contract.Case{Name: "delete", Method: "DELETE", Path: "/api/live-chat/widgets/{second}"},
		contract.Case{Name: "delete-left", Method: "DELETE", Path: "/api/live-chat/widgets/{second}", As: "owner"},

		// The owner as a visitor on the website.
		visitor(contract.Case{Name: "script", Path: "/widget/v1/widget.js", Headers: map[string]string{}}),
		visitor(contract.Case{Name: "call-script", Path: "/widget/v1/call.js", Headers: map[string]string{}}),
		visitor(contract.Case{Name: "texts", Path: "/widget/v1/lang/de.json", Headers: map[string]string{}}),
		visitor(contract.Case{Name: "texts-unknown", Path: "/widget/v1/lang/xx.json", Headers: map[string]string{}}),
		visitor(contract.Case{Name: "config", Path: "/widget/v1/w/{key}/config", Query: url.Values{"lang": {"de"}}}),
		visitor(contract.Case{Name: "config-other-origin", Path: "/widget/v1/w/{key}/config", Headers: other}),
		visitor(contract.Case{Name: "config-no-origin", Path: "/widget/v1/w/{key}/config", Headers: map[string]string{}}),
		visitor(contract.Case{Name: "challenge", Method: "POST", Path: "/widget/v1/w/{key}/challenge", RawBody: `{}`,
			Volatile: []string{"data.token"}}),
		visitor(contract.Case{Name: "start-without-name", Method: "POST", Path: "/widget/v1/w/{key}/sessions",
			RawBody: `{"language":"de"}`}),
		visitor(contract.Case{Name: "start-unknown-member", Method: "POST", Path: "/widget/v1/w/{key}/sessions",
			Body: map[string]any{"name": "Pia", "admin": true}, BadBody: "a member the route does not know"}),
		visitor(contract.Case{Name: "start", Method: "POST", Path: "/widget/v1/w/{key}/sessions",
			Body:          map[string]any{"name": "Pia <b>Brandt</b>", "language": "de", "page_url": origin + "/pricing", "page_title": "Pricing"},
			CaptureSecret: map[string]string{"visitor_token": "data.token"}}),
		visitor(contract.Case{Name: "poll-bad-after-id", Method: "POST", Path: "/widget/v1/w/{key}/poll",
			Body: map[string]any{"token": "{secret:visitor_token}", "after_id": "0"}}),
		visitor(contract.Case{Name: "poll-guessed-token", Method: "POST", Path: "/widget/v1/w/{key}/poll",
			Body: map[string]any{"token": "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA", "after_id": "0"}}),
		visitor(contract.Case{Name: "send-without-chat", Method: "POST", Path: "/widget/v1/w/{key}/messages",
			Body: map[string]any{"token": "{secret:visitor_token}", "text": "<script>alert(1)</script>"}}),
		visitor(contract.Case{Name: "call-off", Method: "POST", Path: "/widget/v1/w/{key}/call",
			Body: map[string]any{"token": "{secret:visitor_token}"}}),
		visitor(contract.Case{Name: "transcript-before-answer", Method: "POST", Path: "/widget/v1/w/{key}/transcript",
			Body: map[string]any{"token": "{secret:visitor_token}", "email": "pia@example.com", "language": "de"}}),
		visitor(contract.Case{Name: "end", Method: "POST", Path: "/widget/v1/w/{key}/end",
			Body: map[string]any{"token": "{secret:visitor_token}"}}),
		visitor(contract.Case{Name: "rating-without-agent", Method: "POST", Path: "/widget/v1/w/{key}/rating",
			Body: map[string]any{"token": "{secret:visitor_token}", "rating": "good", "comment": "Quick"}}),
		visitor(contract.Case{Name: "offline", Method: "POST", Path: "/widget/v1/w/{key}/offline",
			Body: map[string]any{"name": "Jonas", "email": "jonas@example.com", "text": "Please call me back.", "language": "en"}}),
		visitor(contract.Case{Name: "offline-other-origin", Method: "POST", Path: "/widget/v1/w/{key}/offline", Headers: other,
			Body: map[string]any{"name": "Jonas", "email": "jonas@example.com", "text": "Please call me back."}}),

		// What agents see of the visitors.
		contract.Case{Name: "visitors", Path: "/api/live-chat/visitors", Query: url.Values{"widget_id": {"{widget}"}},
			Capture: map[string]string{"visitor": "data.items[0].id"}, Volatile: []string{"data.items[*].active", "data.items[*].last_seen_at"}},
		contract.Case{Name: "visitors-seeded", Path: "/api/live-chat/visitors", Query: url.Values{"limit": {"10"}},
			Volatile: []string{"data.items", "data.total"}},
		contract.Case{Name: "visitor", Path: "/api/live-chat/visitors/{visitor}", Volatile: []string{"data.active", "data.last_seen_at"}},
		contract.Case{Name: "visitor-missing", Path: "/api/live-chat/visitors/999999999", Roles: owner},
		contract.Case{Name: "conversation-visitor-missing", Path: "/api/live-chat/conversations/999999999/visitor"},
		contract.Case{Name: "end-visitor-ended", Method: "POST", Path: "/api/live-chat/visitors/{visitor}/end", Volatile: []string{"data.active"}},
		contract.Case{Name: "block-bad-hours", Method: "POST", Path: "/api/live-chat/visitors/{visitor}/block",
			Body: map[string]any{"hours": 0, "reason": "spam"}, BadBody: "a block of no hours"},
		contract.Case{Name: "teardown", Method: "DELETE", Path: "/api/live-chat/widgets/{widget}", As: "owner"},
	)
}
