package console

import (
	"os"
	"path/filepath"
	"regexp"
	"sort"
	"strings"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/openapi"
	"github.com/neodeskapp/neopbx/neopbx-server/pbxcli"
)

// consoleCall is a request the web app makes, found in its source.
type consoleCall struct {
	method, path, where string
}

var (
	// apiLiteral is a string or template literal that starts an API path.
	apiLiteral = regexp.MustCompile("['`\"](/api/[^'`\"\\s]*)")
	// methodOption is the method of a request's options.
	methodOption = regexp.MustCompile(`method:\s*['"]([A-Z]+)['"]`)
	placeholder  = regexp.MustCompile(`\$\{[^{}]*(\{[^{}]*\}[^{}]*)*\}`)
)

// consoleCalls scans the web app's source (src/lib and src/routes) for
// the API requests it makes: each literal path with the method of the
// call's options, GET when it names none.
func consoleCalls(t *testing.T) []consoleCall {
	t.Helper()
	root := filepath.Join("..", "..", "web-ui", "src")
	var out []consoleCall
	err := filepath.WalkDir(root, func(path string, d os.DirEntry, err error) error {
		if err != nil {
			return err
		}
		if d.IsDir() || !(strings.HasSuffix(path, ".ts") || strings.HasSuffix(path, ".svelte")) {
			return nil
		}
		b, err := os.ReadFile(path)
		if err != nil {
			return err
		}
		code := string(b)
		for _, m := range apiLiteral.FindAllStringSubmatchIndex(code, -1) {
			raw := code[m[2]:m[3]]
			// the call's options follow the path up to the end of the
			// statement
			rest := code[m[3]:]
			if end := strings.IndexAny(rest, ";\n\n"); end >= 0 && end < 400 {
				if semi := strings.Index(rest, ";"); semi >= 0 && semi < 400 {
					rest = rest[:semi]
				}
			} else if len(rest) > 400 {
				rest = rest[:400]
			}
			method := "GET"
			if mm := methodOption.FindStringSubmatch(rest); mm != nil {
				method = mm[1]
			}
			p := placeholder.ReplaceAllString(raw, "{}")
			p, _, _ = strings.Cut(p, "?")
			// a placeholder that holds a template of its own ends the path
			p, _, _ = strings.Cut(p, "${")
			// a placeholder glued to a word is a query string built in place
			segs := strings.Split(p, "/")
			for i, s := range segs {
				if s != "{}" {
					segs[i] = strings.TrimSuffix(s, "{}")
				}
			}
			p = strings.TrimSuffix(strings.Join(segs, "/"), "/")
			rel, _ := filepath.Rel(root, path)
			out = append(out, consoleCall{method: method, path: p, where: rel})
		}
		return nil
	})
	if err != nil {
		t.Fatal(err)
	}
	return out
}

// The plan's audit (phase 9): every action a console page can take is a
// route of openapi.json, and the command line has a command for it or a
// reason in pbxcli/commands.json why not. A console call to a route the
// file does not describe fails here, and the coverage of the command
// table follows from TestEveryRouteHasACommandOrAReason.
func TestEveryConsoleActionHasARouteAndACommand(t *testing.T) {
	ops, err := openapi.Operations()
	if err != nil {
		t.Fatal(err)
	}
	inSpec := map[string]bool{}
	for _, op := range ops {
		inSpec[pbxcli.RouteKey(op.Method+" "+op.Path)] = true
	}
	table, err := pbxcli.Load()
	if err != nil {
		t.Fatal(err)
	}
	calls := consoleCalls(t)
	if len(calls) < 150 {
		t.Fatalf("the scan found only %d calls; it no longer reads the web app", len(calls))
	}
	var missing, uncovered []string
	seen := map[string]bool{}
	for _, c := range calls {
		route := c.method + " " + c.path
		key := pbxcli.RouteKey(route)
		if seen[key] {
			continue
		}
		seen[key] = true
		if !inSpec[key] {
			missing = append(missing, route+" ("+c.where+")")
			continue
		}
		if cov := table.Cover([]string{route}); len(cov.Uncovered) > 0 {
			uncovered = append(uncovered, route+" ("+c.where+")")
		}
	}
	sort.Strings(missing)
	sort.Strings(uncovered)
	for _, m := range missing {
		t.Errorf("the console calls %s, which openapi.json does not describe", m)
	}
	for _, u := range uncovered {
		t.Errorf("the console calls %s, which has no command and no reason in pbxcli/commands.json", u)
	}
}

// The scan reads the forms the web app writes its calls in.
func TestTheConsoleScanReadsTheCallForms(t *testing.T) {
	calls := consoleCalls(t)
	want := map[string]bool{
		"GET /api/audit-log":                     false,
		"PATCH /api/settings/appearance":         false,
		"DELETE /api/settings/oidc/providers/{}": false,
	}
	for _, c := range calls {
		if _, ok := want[c.method+" "+c.path]; ok {
			want[c.method+" "+c.path] = true
		}
	}
	for k, found := range want {
		if !found {
			t.Errorf("the scan did not find %s", k)
		}
	}
}
