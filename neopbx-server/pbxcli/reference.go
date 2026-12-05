package pbxcli

import (
	"bytes"
	"encoding/json"
	"fmt"
	"sort"
)

// Reference is the command reference as files, by name: index.md (usage,
// sign-in, the groups, the flags every command has, the environment, the
// exit statuses), one <group>.md per group with every command,
// excluded.md with the routes the command line leaves out and why, and
// commands.json, what `neopbx describe` prints. cmd/clidocs writes them;
// the website's cli-reference.ts turns them into docs pages, and the
// repository keeps a copy in docs/cli-reference.
func (t *Table) Reference(version string) (map[string][]byte, error) {
	d := t.Describe(version)
	files := map[string]*bytes.Buffer{}
	page := func(name string) *bytes.Buffer {
		b := &bytes.Buffer{}
		files[name] = b
		return b
	}
	index := page("index.md")
	WriteIndexMarkdown(index, d, "")
	fmt.Fprintf(index, "\nThe routes the command line leaves out are in [excluded.md](excluded.md).\n")
	for _, g := range d.Groups {
		if g.Name == "index" || g.Name == "excluded" || g.Name == "commands" {
			return nil, fmt.Errorf("the group %q would overwrite a page of the reference", g.Name)
		}
		WriteGroupMarkdown(page(g.Name+".md"), g)
	}
	WriteExcludedMarkdown(page("excluded.md"), d.Excluded)
	raw, err := json.MarshalIndent(d, "", "  ")
	if err != nil {
		return nil, err
	}
	page("commands.json").Write(append(raw, '\n'))
	out := make(map[string][]byte, len(files))
	for name, b := range files {
		out[name] = b.Bytes()
	}
	return out, nil
}

// ReferenceNames are the names of the reference's files, in order.
func ReferenceNames(files map[string][]byte) []string {
	names := make([]string, 0, len(files))
	for n := range files {
		names = append(names, n)
	}
	sort.Strings(names)
	return names
}
