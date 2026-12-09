package access

import (
	"encoding/json"
	"os"
	"path/filepath"
	"slices"
	"testing"
)

// The fixture server of the web app's browser tests answers the bootstrap
// from web-ui/tests/fixtures/bootstrap.json. It holds a part of the
// navigation; each area, entry and tab it holds must be the server's, as an
// owner sees it, so the tests click through the menu the product has. Like
// the shell (routes/shell, HasPage), a tab whose page the web app does not
// have yet is left out.
func TestFixtureBootstrapNavFollowsTheServer(t *testing.T) {
	webUI := filepath.Join("..", "..", "..", "web-ui")
	raw, err := os.ReadFile(filepath.Join(webUI, "tests", "fixtures", "bootstrap.json"))
	if err != nil {
		t.Fatal(err)
	}
	type tab struct {
		ID   string `json:"id"`
		Href string `json:"href"`
	}
	type entry struct {
		ID   string `json:"id"`
		Href string `json:"href"`
		Tabs []tab  `json:"tabs"`
	}
	type area struct {
		ID      string  `json:"id"`
		Entries []entry `json:"entries"`
	}
	var fixture struct {
		Data struct {
			Nav []area `json:"nav"`
		} `json:"data"`
	}
	if err := json.Unmarshal(raw, &fixture); err != nil {
		t.Fatal(err)
	}
	if len(fixture.Data.Nav) == 0 {
		t.Fatal("the fixture has no navigation")
	}
	server := Nav(&Grants{Owner: true}, func(k string) string { return k })
	for _, fa := range fixture.Data.Nav {
		i := slices.IndexFunc(server, func(a NavArea) bool { return a.ID == fa.ID })
		if i < 0 {
			t.Errorf("area %s: the server has no such area", fa.ID)
			continue
		}
		for _, fe := range fa.Entries {
			j := slices.IndexFunc(server[i].Entries, func(e NavEntry) bool { return e.ID == fe.ID })
			if j < 0 {
				t.Errorf("%s > %s: the server has no such entry", fa.ID, fe.ID)
				continue
			}
			se := server[i].Entries[j]
			if fe.Href != se.Href {
				t.Errorf("%s > %s: href %q, the server's is %q", fa.ID, fe.ID, fe.Href, se.Href)
			}
			var got, want []string
			for _, ft := range fe.Tabs {
				got = append(got, ft.ID+" "+ft.Href)
			}
			for _, st := range se.Tabs {
				page := filepath.Join(webUI, "src", "routes", "(console)", filepath.FromSlash(st.Href), "+page.svelte")
				if _, err := os.Stat(page); err != nil {
					continue
				}
				want = append(want, st.ID+" "+st.Href)
			}
			if !slices.Equal(got, want) {
				t.Errorf("%s > %s: tabs %v, the server's are %v", fa.ID, fe.ID, got, want)
			}
		}
	}
}
