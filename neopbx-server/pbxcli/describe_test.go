package pbxcli

import (
	"encoding/json"
	"strings"
	"testing"
)

// describe prints every command with its route, arguments, flags and
// permission, as JSON and as Markdown, from the same table.
func TestDescribeHoldsEveryCommand(t *testing.T) {
	for _, tab := range []*Table{mustLoad(t), testTable(t)} {
		c := cliRun{table: tab}
		code, out, stderr := c.run(t, "describe")
		if code != 0 {
			t.Fatalf("describe: %d %s", code, stderr)
		}
		var d Description
		if err := json.Unmarshal([]byte(out), &d); err != nil {
			t.Fatalf("describe is no JSON: %v", err)
		}
		n := 0
		for _, g := range d.Groups {
			for _, cd := range g.Commands {
				n++
				cmd := tab.Find(g.Name, cd.Action)
				if cmd == nil || cd.Method+" "+cd.Path != cmd.Route || cd.Permission == "" || !strings.HasPrefix(cd.Usage, "neopbx "+cmd.Name) ||
					cd.Destructive != cmd.Destructive || cd.List != cmd.List || cd.Public != cmd.Public || cd.AsksFirst != cmd.AsksFirst() {
					t.Errorf("%s: %+v", cd.Name, cd)
				}
			}
		}
		if n != len(tab.Commands) || d.Counts["commands"] != n || len(d.Excluded) != len(tab.Excluded) || len(d.ExitCodes) != len(exitCodes) || len(d.Environment) != len(Variables()) {
			t.Errorf("describe has %d commands of %d, %d exclusions of %d", n, len(tab.Commands), len(d.Excluded), len(tab.Excluded))
		}

		code, md, _ := c.run(t, "describe", "--format", "markdown")
		if code != 0 {
			t.Fatalf("describe markdown: %d", code)
		}
		for _, cmd := range tab.Commands {
			if !strings.Contains(md, "### neopbx "+cmd.Name+"\n") || !strings.Contains(md, "Calls `"+cmd.Route+"`.") {
				t.Errorf("the Markdown lacks %s", cmd.Name)
			}
		}
		for _, e := range tab.Excluded {
			if !strings.Contains(md, "- `"+e.Route+"`") || !strings.Contains(md, e.Reason) {
				t.Errorf("the Markdown lacks the excluded %s", e.Route)
			}
		}
		if strings.Contains(md, "—") || strings.Contains(md, " · ") {
			t.Error("the Markdown has an em dash or a dot triad")
		}
	}
	c := cliRun{table: testTable(t)}
	code, one, _ := c.run(t, "describe", "users", "--format=markdown")
	if code != 0 || !strings.HasPrefix(one, "## users") || strings.Contains(one, "## extensions") {
		t.Errorf("describe users: %d %.80q", code, one)
	}
	if code, _, _ := c.run(t, "describe", "nope"); code != ExitUsage {
		t.Errorf("describe nope: %d", code)
	}
	if code, _, _ := c.run(t, "describe", "--format", "xml"); code != ExitUsage {
		t.Errorf("describe xml: %d", code)
	}
}

// cells splits a Markdown table row into its cells: a | that a backslash
// escapes belongs to the cell.
func cells(row string) []string {
	row = strings.TrimSpace(row)
	row = strings.TrimSuffix(strings.TrimPrefix(row, "|"), "|")
	var out []string
	var cur strings.Builder
	for i := 0; i < len(row); i++ {
		switch {
		case row[i] == '\\' && i+1 < len(row) && row[i+1] == '|':
			cur.WriteString(`\|`)
			i++
		case row[i] == '|':
			out = append(out, cur.String())
			cur.Reset()
		default:
			cur.WriteByte(row[i])
		}
	}
	return append(out, cur.String())
}

// Every row of the reference's tables has the cells of its header: a |
// in a cell, as in the choices of a flag, is escaped.
func TestTheReferenceTablesKeepTheirCells(t *testing.T) {
	for _, tab := range []*Table{mustLoad(t), testTable(t)} {
		var b strings.Builder
		WriteMarkdown(&b, tab.Describe("test"))
		width := 0
		for i, line := range strings.Split(b.String(), "\n") {
			if !strings.HasPrefix(line, "|") {
				width = 0
				continue
			}
			n := len(cells(line))
			if width == 0 {
				width = n
				continue
			}
			if n != width {
				t.Errorf("line %d has %d cells, its table %d: %s", i+1, n, width, line)
			}
		}
	}
	var b strings.Builder
	WriteMarkdown(&b, testTable(t).Describe("test"))
	if !strings.Contains(b.String(), "| `--status available\\|away\\|dnd` |") {
		t.Error("the choices of extensions list --status are not in the reference as one cell")
	}
}

// The reference clidocs writes from the command table documents every
// command on its group's page, with its route, and every route the command
// line leaves out. The website makes its pages from it; the repository
// keeps no copy.
func TestTheReferenceDocumentsEveryCommand(t *testing.T) {
	tab := mustLoad(t)
	files, err := tab.Reference("")
	if err != nil {
		t.Fatal(err)
	}
	for _, c := range tab.Commands {
		page := string(files[c.Group()+".md"])
		at := strings.Index(page, "\n### neopbx "+c.Name+"\n")
		if at < 0 {
			t.Errorf("%s is not on the page %s.md", c.Name, c.Group())
			continue
		}
		next := strings.Index(page[at+1:], "\n### ")
		if next < 0 {
			next = len(page) - at - 1
		}
		if section := page[at : at+1+next]; !strings.Contains(section, c.Summary) || !strings.Contains(section, strings.SplitN(c.Route, " ", 2)[1]) {
			t.Errorf("the section of %s lacks its summary or its route:\n%s", c.Name, section)
		}
	}
	for _, e := range tab.Excluded {
		if !strings.Contains(string(files["excluded.md"]), strings.SplitN(e.Route, " ", 2)[1]) {
			t.Errorf("excluded.md lacks %s", e.Route)
		}
	}
	if want := len(tab.Groups) + 3; len(files) != want {
		t.Errorf("the reference has %d files, want %d: index.md, excluded.md, commands.json and one per group", len(files), want)
	}
}

// The reference has the pages and headings the website's cli-reference.ts
// reads: index.md with the anchor #flags-for-every-command, a page per
// group whose commands start with "### ", excluded.md, and commands.json
// with the version, the groups and the counts.
func TestTheReferenceHasWhatTheWebsiteReads(t *testing.T) {
	tab := testTable(t)
	files, err := tab.Reference("1.2.3")
	if err != nil {
		t.Fatal(err)
	}
	index := string(files["index.md"])
	if !strings.HasPrefix(index, "# The neopbx command line\n\n") || !strings.Contains(index, "\n## Flags for every command\n") ||
		!strings.Contains(index, "[extensions](extensions.md)") || !strings.Contains(index, "[excluded.md](excluded.md)") {
		t.Errorf("index.md:\n%s", index)
	}
	for _, g := range tab.Groups {
		page := string(files[g.Name+".md"])
		if !strings.HasPrefix(page, "## "+g.Name+"\n") || !strings.Contains(page, "\n### neopbx "+g.Name+" ") {
			t.Errorf("%s.md:\n%s", g.Name, page)
		}
	}
	if !strings.HasPrefix(string(files["excluded.md"]), "## Routes the command line leaves out\n") {
		t.Errorf("excluded.md: %s", files["excluded.md"])
	}
	var d struct {
		Version string `json:"version"`
		Groups  []struct {
			Name     string `json:"name"`
			Summary  string `json:"summary"`
			Commands []any  `json:"commands"`
		} `json:"groups"`
		Excluded []any          `json:"excluded"`
		Counts   map[string]int `json:"counts"`
	}
	if err := json.Unmarshal(files["commands.json"], &d); err != nil || d.Version != "1.2.3" || len(d.Groups) != 3 || d.Counts["commands"] != len(tab.Commands) || d.Counts["groups"] != 3 || len(d.Excluded) != 1 {
		t.Errorf("commands.json: %+v %v", d, err)
	}
	if _, err := mustParse(t, `{"groups":[{"name":"index","summary":"s"}],"commands":[{"name":"index a","summary":"s.","route":"GET /x"}]}`).Reference(""); err == nil {
		t.Error("a group named index would overwrite index.md")
	}
}

func mustParse(t *testing.T, s string) *Table {
	t.Helper()
	tab, err := Parse([]byte(s))
	if err != nil {
		t.Fatal(err)
	}
	return tab
}
