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
	{"id": "/(console)", "pattern": "^\\/$"},
	{"id": "/(console)/users", "pattern": "^\\/users\\/?$"},
	{"id": "/(console)/settings", "pattern": "^\\/settings\\/?$"}
]`
		s := newServerWith(t, db, nil, func(o *Options) {
			o.WebUI = webui.NewFS(fstest.MapFS{
				"index.html":  {Data: []byte("<html>app</html>")},
				"routes.json": {Data: []byte(routes)},
			}, false)
		})
		owner := s.setup()
		hrefs := map[string]bool{}
		for _, section := range owner.do("GET", "/api/console/bootstrap", nil).data()["nav"].([]any) {
			pages := section.(map[string]any)["pages"].([]any)
			if len(pages) == 0 {
				t.Errorf("section %v is shown without a page", section.(map[string]any)["id"])
			}
			for _, p := range pages {
				hrefs[p.(map[string]any)["href"].(string)] = true
			}
		}
		for _, want := range []string{"/", "/users", "/settings", "/settings?tab=backups", "https://neopbx.org/docs"} {
			if !hrefs[want] {
				t.Errorf("the navigation lacks %s, whose page is built (or which leads to another site)", want)
			}
		}
		for _, not := range []string{"/ring-groups", "/queues", "/chat", "/meetings", "/departments"} {
			if hrefs[not] {
				t.Errorf("the navigation names %s, which the build has no page for", not)
			}
		}
	})
}
