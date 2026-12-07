package access

import (
	"strings"

	"github.com/neodeskapp/neopbx/neopbx-server/auth"
)

// section is a console section of panel access: the permission its read
// level stands for and the one its write level stands for. Every
// permission names its section in auth.Permissions.
type section struct {
	Key, Read, Write string
}

// sections is the catalog of panel access, in the console's order.
var sections = []section{
	{"users", "account.view", "account.edit"},
	{"departments", "department.view", "department.edit"},
	{"roles", "role.view", "role.edit"},
	{"extensions", "extension.view", "extension.edit"},
	{"phones", "device.view", "device.edit"},
	{"office_hours", "officehours.view", "officehours.edit"},
	{"ring_groups", "ringgroup.view", "ringgroup.edit"},
	{"queues", "queue.view", "queue.edit"},
	{"receptionists", "ivr.view", "ivr.edit"},
	{"call_flows", "callflow.view", "callflow.edit"},
	{"prompts", "prompt.view", "prompt.edit"},
	{"phonebook", "phonebook.view", "phonebook.edit"},
	{"trunks", "trunk.view", "trunk.edit"},
	{"numbers", "number.view", "number.edit"},
	{"call_rules", "route.view", "route.edit"},
	{"parking", "parking.view", "parking.edit"},
	{"conferences", "conference.view", "conference.edit"},
	{"live_calls", "call.view", "call.control"},
	{"recordings", "recording.view", "recording.delete"},
	{"voicemail", "voicemail.view", "voicemail.edit"},
	{"fax", "fax.view", "fax.send"},
	{"reports", "report.view", "report.schedule"},
	{"chat", "chat.view", "chat.edit"},
	{"meetings", "meeting.view", "meeting.edit"},
	{"integrations", "integration.view", "integration.edit"},
	{"tokens", "token.create", "token.create"},
	{"audit", "audit.view", ""},
	{"logs", "log.view", ""},
	{"backup", "backup.view", "backup.run"},
	{"settings", "server.config", "server.config"},
}

var sectionByKey = func() map[string]section {
	m := map[string]section{}
	for _, s := range sections {
		m[s.Key] = s
	}
	return m
}()

// ValidSection reports whether key is a section of panel access.
func ValidSection(key string) bool {
	_, ok := sectionByKey[key]
	return ok
}

// SectionKeys lists the sections in order.
func SectionKeys() []string {
	out := make([]string, len(sections))
	for i, s := range sections {
		out[i] = s.Key
	}
	return out
}

// navSection is a section of the navigation.
type navSection struct {
	id, icon string
	pages    []navPage
}

// navPage is a page of the navigation. permission "" is a page everyone
// signed in sees (their own calls, voicemail, chat). panel is the panel
// access section that may hide it.
type navPage struct {
	page, href, group, icon string
	core, external, bottom  bool
	permission, panel       string
}

// navigation is NeoPBX's console, section by section. A page's text is
// server.nav.<page id with _ for ->, a group's server.nav.group_<group>,
// a section's server.nav.section_<id>.
var navigation = []navSection{
	{"phone", "call_split", []navPage{
		{page: "home", href: "/", icon: "home", core: true, bottom: true},
		{page: "my-status", href: "/status", icon: "do_not_disturb_on", core: true},
		{page: "click-to-call", href: "/click-to-call", icon: "call_made"},
		{page: "statuses", href: "/statuses", icon: "support_agent", permission: "presence.view"},
		{page: "extensions", href: "/extensions", icon: "person", core: true, bottom: true, permission: "extension.view", panel: "extensions"},
		{page: "ring-groups", href: "/ring-groups", icon: "group", core: true, permission: "ringgroup.view", panel: "ring_groups"},
		{page: "paging-groups", href: "/paging-groups", icon: "cell_tower", permission: "ringgroup.view", panel: "ring_groups"},
		{page: "queues", href: "/queues", icon: "support_agent", core: true, permission: "queue.view", panel: "queues"},
		{page: "receptionists", href: "/receptionists", icon: "dialpad", group: "routing", permission: "ivr.view", panel: "receptionists"},
		{page: "call-flows", href: "/call-flows", icon: "account_tree", group: "routing", permission: "callflow.view", panel: "call_flows"},
		{page: "office-hours", href: "/office-hours", icon: "schedule", group: "routing", permission: "officehours.view", panel: "office_hours"},
		{page: "phonebook", href: "/phonebook", icon: "contacts", permission: "phonebook.view", panel: "phonebook"},
		{page: "phones", href: "/phones", icon: "deskphone", group: "devices", permission: "device.view", panel: "phones"},
		{page: "hot-desking", href: "/hot-desking", icon: "desk", group: "devices", permission: "device.view", panel: "phones"},
		{page: "prompts", href: "/prompts", icon: "record_voice_over", group: "devices", permission: "prompt.view", panel: "prompts"},
		{page: "music-on-hold", href: "/music-on-hold", icon: "music_note", group: "devices", permission: "prompt.view", panel: "prompts"},
	}},
	{"lines", "router", []navPage{
		{page: "trunks", href: "/trunks", icon: "router", core: true, permission: "trunk.view", panel: "trunks"},
		{page: "bridges", href: "/bridges", icon: "swap_horiz", permission: "trunk.view", panel: "trunks"},
		{page: "sites", href: "/sites", icon: "business", permission: "trunk.view", panel: "trunks"},
		{page: "numbers", href: "/numbers", icon: "pin", core: true, permission: "number.view", panel: "numbers"},
		{page: "call-rules", href: "/call-rules", icon: "alt_route", core: true, permission: "route.view", panel: "call_rules"},
	}},
	{"calls", "call", []navPage{
		{page: "call-log", href: "/calls", icon: "history", core: true, bottom: true},
		{page: "my-queues", href: "/my-queues", icon: "support_agent"},
		{page: "voicemail", href: "/voicemail", icon: "voicemail", core: true, bottom: true},
		{page: "voicemail-boxes", href: "/voicemail/boxes", icon: "voicemail", group: "records", permission: "voicemail.view", panel: "voicemail"},
		{page: "live-calls", href: "/calls/live", icon: "phone_in_talk", core: true, permission: "call.view", panel: "live_calls"},
		{page: "parking", href: "/parking", icon: "local_parking", permission: "parking.view", panel: "parking"},
		{page: "conference-rooms", href: "/conference-rooms", icon: "groups", permission: "conference.view", panel: "conferences"},
		{page: "chat", href: "/chat", icon: "chat", core: true},
		{page: "live-chat", href: "/live-chat", icon: "forum", permission: "chat.edit", panel: "chat"},
		{page: "chat-settings", href: "/chat/settings", icon: "forum", group: "records", permission: "chat.edit", panel: "chat"},
		{page: "meetings", href: "/meetings", icon: "videocam"},
		// Everyone has the page: the recordings of their own calls need no
		// permission; recording.view adds the departments it reaches.
		{page: "recordings", href: "/recordings", icon: "mic", group: "records"},
		{page: "recording-rules", href: "/recording-rules", icon: "fact_check", group: "records", permission: "recording.edit", panel: "recordings"},
		// Everyone has the page: it searches what the person may listen to.
		{page: "transcripts", href: "/transcripts", icon: "summarize", group: "records"},
		{page: "fax", href: "/fax", icon: "fax", group: "records"},
		{page: "reports", href: "/reports", icon: "bar_chart", group: "records", permission: "report.view", panel: "reports"},
		{page: "wallboard", href: "/wallboard", icon: "monitoring", group: "records", permission: "queue.view", panel: "queues"},
		{page: "queue-monitor", href: "/queue-monitor", icon: "dashboard", permission: "queue.view", panel: "queues"},
		{page: "switchboard", href: "/switchboard", icon: "swap_horiz", permission: "presence.view"},
	}},
	{"people", "groups", []navPage{
		{page: "users", href: "/users", icon: "badge", core: true, permission: "account.view", panel: "users"},
		{page: "departments", href: "/departments", icon: "apartment", core: true, permission: "department.view", panel: "departments"},
		{page: "roles", href: "/roles", icon: "admin_panel_settings", core: true, permission: "role.view", panel: "roles"},
	}},
	{"system", "settings", []navPage{
		{page: "settings", href: "/settings", icon: "settings", core: true, permission: "server.config", panel: "settings"},
		{page: "phone-system", href: "/phone-system", icon: "dns", core: true, permission: "server.config", panel: "settings"},
		{page: "security", href: "/security", icon: "shield", core: true, permission: "server.config", panel: "settings"},
		{page: "system", href: "/system", icon: "system_update", core: true, permission: "server.config", panel: "settings"},
		{page: "integrations", href: "/integrations", icon: "hub", permission: "integration.view", panel: "integrations"},
		{page: "lookup-providers", href: "/lookup-providers", icon: "contact_phone", permission: "integration.view", panel: "integrations"},
		{page: "tokens", href: "/tokens", icon: "key", permission: "token.create", panel: "tokens"},
		{page: "api", href: "/developer", icon: "code"},
		{page: "audit", href: "/audit", icon: "policy", group: "logs", permission: "audit.view", panel: "audit"},
		{page: "logs", href: "/logs", icon: "receipt_long", group: "logs", permission: "log.view", panel: "logs"},
		{page: "backup", href: "/settings?tab=backups", icon: "backup", permission: "backup.view", panel: "backup"},
		{page: "docs", href: "https://neopbx.org/docs", icon: "menu_book", external: true},
	}},
}

// NavSection is a section of the navigation as the bootstrap answers it.
type NavSection struct {
	ID    string    `json:"id"`
	Icon  string    `json:"icon"`
	Text  string    `json:"text"`
	Pages []NavPage `json:"pages"`
}

// NavPage is a page of the navigation as the bootstrap answers it
// (web-ui/API-NEEDS.md).
type NavPage struct {
	Page     string `json:"page"`
	Href     string `json:"href"`
	Text     string `json:"text"`
	Group    string `json:"group"`
	Core     bool   `json:"core"`
	Keywords string `json:"keywords"`
	External bool   `json:"external"`
	Icon     string `json:"icon"`
	Bottom   bool   `json:"bottom"`
}

// Translate gives a text of the person's language for a key.
type Translate func(key string) string

// Nav builds the navigation the account sees: each page whose permission
// it holds and whose panel section it may read, each section that keeps a
// page. Texts come from t.
func Nav(g *Grants, t Translate) []NavSection {
	out := []NavSection{}
	for _, s := range navigation {
		ns := NavSection{ID: s.id, Icon: s.icon, Text: t("server.nav.section_" + s.id), Pages: []NavPage{}}
		for _, p := range s.pages {
			if !pageVisible(g, p) {
				continue
			}
			group := ""
			if p.group != "" {
				group = t("server.nav.group_" + p.group)
			}
			ns.Pages = append(ns.Pages, NavPage{
				Page: p.page, Href: p.href, Text: t("server.nav." + strings.ReplaceAll(p.page, "-", "_")),
				Group: group, Core: p.core, External: p.external, Icon: p.icon, Bottom: p.bottom,
			})
		}
		if len(ns.Pages) > 0 {
			out = append(out, ns)
		}
	}
	return out
}

func pageVisible(g *Grants, p navPage) bool {
	if p.permission != "" && !g.Has(p.permission) {
		return false
	}
	if p.panel != "" && g.PanelLevel(p.panel) == LevelNone {
		return false
	}
	return true
}

// NavKeys lists every language key Nav uses, for the language file test.
func NavKeys() []string {
	seen := map[string]bool{}
	var out []string
	add := func(k string) {
		if !seen[k] {
			seen[k] = true
			out = append(out, k)
		}
	}
	for _, s := range navigation {
		add("server.nav.section_" + s.id)
		for _, p := range s.pages {
			add("server.nav." + strings.ReplaceAll(p.page, "-", "_"))
			if p.group != "" {
				add("server.nav.group_" + p.group)
			}
		}
	}
	return out
}

// PanelPolicy is the panel access policy as the bootstrap answers it.
type PanelPolicy struct {
	Sections map[string]Level `json:"sections"`
	Pages    []PanelPage      `json:"pages"`
	Catalog  []CatalogEntry   `json:"catalog"`
}

// PanelPage ties a console address to its section: Path exact or Prefix
// with its sub-pages.
type PanelPage struct {
	Path    string `json:"path,omitempty"`
	Prefix  string `json:"prefix,omitempty"`
	Section string `json:"section"`
}

// CatalogEntry is a section with the permissions its levels stand for.
type CatalogEntry struct {
	Key   string  `json:"key"`
	Read  *string `json:"read"`
	Write *string `json:"write"`
}

// Panel is the account's panel access policy.
func Panel(g *Grants) PanelPolicy {
	p := PanelPolicy{Sections: map[string]Level{}}
	for _, s := range sections {
		p.Sections[s.Key] = g.PanelLevel(s.Key)
		e := CatalogEntry{Key: s.Key}
		if s.Read != "" {
			r := s.Read
			e.Read = &r
		}
		if s.Write != "" {
			w := s.Write
			e.Write = &w
		}
		p.Catalog = append(p.Catalog, e)
	}
	for _, ns := range navigation {
		for _, page := range ns.pages {
			if page.panel == "" || page.external {
				continue
			}
			p.Pages = append(p.Pages, PanelPage{Prefix: page.href, Section: page.panel})
		}
	}
	return p
}

// SectionOf is the section of a permission, "" for none.
func SectionOf(permission string) string {
	p, _ := auth.Lookup(permission)
	return p.Section
}
