package console

import (
	"testing"
	"testing/fstest"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/console/webui"
)

// The navigation of the bootstrap names only pages the web app's build
// has. A page that is planned but not built would answer "Page not found".
func TestTheNavigationNamesOnlyBuiltPages(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		routes := `[
	{"id": "/(console)/admin", "pattern": "^\\/admin\\/?$"},
	{"id": "/(console)/admin/people", "pattern": "^\\/admin\\/people\\/?$"},
	{"id": "/(console)/admin/settings/server", "pattern": "^\\/admin\\/settings\\/server\\/?$"},
	{"id": "/(console)/admin/settings/backup", "pattern": "^\\/admin\\/settings\\/backup\\/?$"},
	{"id": "/(caller)/phone", "pattern": "^\\/phone\\/?$"}
]`
		s := newServerWith(t, db, nil, func(o *Options) {
			o.WebUI = webui.NewFS(fstest.MapFS{
				"index.html":  {Data: []byte("<html>app</html>")},
				"routes.json": {Data: []byte(routes)},
			}, false)
		})
		owner := s.setup()
		hrefs := map[string]bool{}
		for _, area := range owner.do("GET", "/api/console/bootstrap", nil).data()["nav"].([]any) {
			entries := area.(map[string]any)["entries"].([]any)
			if len(entries) == 0 {
				t.Errorf("area %v is shown without an entry", area.(map[string]any)["id"])
			}
			for _, e := range entries {
				em := e.(map[string]any)
				hrefs[em["href"].(string)] = true
				for _, tab := range em["tabs"].([]any) {
					hrefs[tab.(map[string]any)["href"].(string)] = true
				}
			}
		}
		for _, want := range []string{"/phone", "/admin", "/admin/people", "/admin/settings/server", "/admin/settings/backup"} {
			if !hrefs[want] {
				t.Errorf("the navigation lacks %s, whose page is built", want)
			}
		}
		for _, not := range []string{"/admin/incoming-calls/ring-groups", "/admin/incoming-calls/queues", "/phone/meetings", "/admin/people/departments", "/supervisor/live"} {
			if hrefs[not] {
				t.Errorf("the navigation names %s, which the build has no page for", not)
			}
		}
	})
}
