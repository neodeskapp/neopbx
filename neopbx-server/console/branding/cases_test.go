package branding

import (
	"encoding/json"
	"flag"
	"os"
	"path/filepath"
	"reflect"
	"sort"
	"testing"
)

var update = flag.Bool("update", false, "write testdata/contrast-cases.json from the Go check")

// contrastCase is a palette and the pairs the check finds in it. The web
// app's contrast module (web-ui/src/lib/settings/contrast.ts) reads the
// same file, so the browser warns where the server refuses.
type contrastCase struct {
	Name     string   `json:"name"`
	Theme    string   `json:"theme"`
	Palette  Palette  `json:"palette"`
	Accent   string   `json:"accent"`
	Problems []string `json:"problems"`
}

func caseInputs(t *testing.T) []contrastCase {
	base := builtIn(t)
	with := func(theme string, changes map[string]string) Palette {
		p := base.Of(theme).Editable()
		for k, v := range changes {
			p[k] = v
		}
		return p
	}
	return []contrastCase{
		{Name: "built-in light", Theme: "light", Palette: with("light", nil)},
		{Name: "built-in dark", Theme: "dark", Palette: with("dark", nil)},
		{Name: "pale secondary text", Theme: "light", Palette: with("light", map[string]string{"textSecondary": "#9aa3a6"})},
		{Name: "faint borders", Theme: "light", Palette: with("light", map[string]string{"borderPrimary": "#d0d4d6"})},
		{Name: "dark red on dark", Theme: "dark", Palette: with("dark", map[string]string{"accentRed": "#7a2a22"})},
		{Name: "grey panels on dark", Theme: "dark", Palette: with("dark", map[string]string{"bgSecondary": "#5a6060"})},
		{Name: "pale accent", Theme: "light", Palette: with("light", nil), Accent: "#7fb2ff"},
		{Name: "deep green accent", Theme: "light", Palette: with("light", nil), Accent: "#0b5c2e"},
		{Name: "navy accent on dark", Theme: "dark", Palette: with("dark", nil), Accent: "#1b2a4a"},
		{Name: "warm light theme", Theme: "light", Palette: with("light", map[string]string{
			"bgPrimary": "#fffdf8", "bgSecondary": "#f6f1e7", "bgTertiary": "#ece5d8", "bgElevated": "#ffffff", "accentBlue": "#8a3b12",
		})},
	}
}

func (c contrastCase) found() []string {
	p := c.Palette.Derive(c.Theme == "dark").WithAccent(c.Accent, c.Theme == "dark")
	out := []string{}
	for _, pr := range Check(c.Theme, p) {
		out = append(out, pr.Front+" on "+pr.Back)
	}
	sort.Strings(out)
	return out
}

func TestContrastCasesFile(t *testing.T) {
	path := filepath.Join("testdata", "contrast-cases.json")
	cases := caseInputs(t)
	for i := range cases {
		cases[i].Problems = cases[i].found()
	}
	if *update {
		raw, _ := json.MarshalIndent(cases, "", "  ")
		if err := os.WriteFile(path, append(raw, '\n'), 0o644); err != nil {
			t.Fatal(err)
		}
	}
	raw, err := os.ReadFile(path)
	if err != nil {
		t.Fatal(err)
	}
	var stored []contrastCase
	if err := json.Unmarshal(raw, &stored); err != nil {
		t.Fatal(err)
	}
	if len(stored) != len(cases) {
		t.Fatalf("%d cases in the file, %d here: go test -run TestContrastCasesFile -update", len(stored), len(cases))
	}
	for i, c := range stored {
		if got := c.found(); !reflect.DeepEqual(got, c.Problems) {
			t.Errorf("%s: the check finds %v, the file says %v", c.Name, got, c.Problems)
		}
		if !reflect.DeepEqual(c.Problems, cases[i].Problems) {
			t.Errorf("%s: the file is not current: go test -run TestContrastCasesFile -update", c.Name)
		}
	}
	// The cases cover both ends: palettes that pass and that fail
	pass, fail := 0, 0
	for _, c := range stored {
		if len(c.Problems) == 0 {
			pass++
		} else {
			fail++
		}
	}
	if pass < 2 || fail < 4 {
		t.Errorf("%d passing and %d failing cases", pass, fail)
	}
}
