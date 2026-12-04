package astconf

import (
	"strings"
	"testing"
)

// confLine is one option as Asterisk's parser sees it.
type confLine struct {
	Section string
	Name    string
	Value   string
}

// parseConf reads a file the way Asterisk's config parser (main/config.c)
// does, for the parts that matter to injection: ";" starts a comment unless
// a backslash comes right before it (the backslash is dropped), white space
// around names and values is stripped, "[name]" starts a section, a line
// starting with "#" is a directive, and an option splits at the first "=",
// with a ">" right after it ignored. Directives come back with Name "#".
func parseConf(t *testing.T, b []byte) []confLine {
	t.Helper()
	var out []confLine
	section := ""
	for _, raw := range strings.Split(string(b), "\n") {
		line := stripComment(raw)
		line = strings.TrimSpace(line)
		if line == "" {
			continue
		}
		switch {
		case line[0] == '[':
			end := strings.IndexByte(line, ']')
			if end < 0 {
				t.Fatalf("section without ]: %q", raw)
			}
			section = line[1:end]
			out = append(out, confLine{Section: section, Name: "[]"})
		case line[0] == '#':
			out = append(out, confLine{Section: section, Name: "#", Value: line})
		default:
			eq := strings.IndexByte(line, '=')
			if eq < 0 {
				t.Fatalf("line without =: %q", raw)
			}
			name := strings.TrimSpace(line[:eq])
			value := line[eq+1:]
			if strings.HasPrefix(value, ">") {
				value = value[1:]
			}
			out = append(out, confLine{Section: section, Name: name, Value: strings.TrimSpace(value)})
		}
	}
	return out
}

func stripComment(s string) string {
	var b strings.Builder
	for i := 0; i < len(s); i++ {
		if s[i] == ';' {
			if i > 0 && s[i-1] == '\\' {
				// Escaped: drop the backslash written before it.
				str := b.String()
				b.Reset()
				b.WriteString(str[:len(str)-1])
				b.WriteByte(';')
				continue
			}
			break
		}
		b.WriteByte(s[i])
	}
	return b.String()
}

func TestParseConfFollowsAsterisk(t *testing.T) {
	got := parseConf(t, []byte("; head\n[a]\nx = 1 ; note\ny => a\\;b\nz=c\\\\;d\n#include f.conf\n"))
	want := []confLine{
		{Section: "a", Name: "[]"},
		{Section: "a", Name: "x", Value: "1"},
		{Section: "a", Name: "y", Value: "a;b"},
		{Section: "a", Name: "z", Value: `c\;d`},
		{Section: "a", Name: "#", Value: "#include f.conf"},
	}
	if len(got) != len(want) {
		t.Fatalf("got %v", got)
	}
	for i := range want {
		if got[i] != want[i] {
			t.Errorf("line %d: got %+v, want %+v", i, got[i], want[i])
		}
	}
}
