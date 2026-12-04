// Package envfile reads and extends the env file NEOPBX_ENV_FILE names:
// lines of KEY=value, comments starting with "#", blank lines.
//
// Values are read as dotenv files are read: 'single quotes' keep the text
// as it is, "double quotes" read \n, \r, \t, \" and \\, and an unquoted
// value ends at " #" (a comment after it) and loses the space around it.
// A line may start with "export ". A line that is no KEY=value pair is
// kept as it is and ignored.
package envfile

import (
	"fmt"
	"os"
	"regexp"
	"strings"
)

// Kind is what a line of an env file is.
type Kind int

// The kinds of lines.
const (
	Other Kind = iota // blank, a comment, or a line that is no pair
	Pair              // KEY=value
)

// Line is one line of an env file.
type Line struct {
	Kind  Kind
	Key   string
	Value string
	// Raw is the line as written, without its line end.
	Raw string
}

var keyPattern = regexp.MustCompile(`^[A-Za-z_][A-Za-z0-9_]*$`)

// Parse reads the lines of an env file.
func Parse(text string) []Line {
	text = strings.TrimPrefix(text, "\ufeff")
	var out []Line
	for _, raw := range strings.Split(strings.ReplaceAll(text, "\r\n", "\n"), "\n") {
		out = append(out, parseLine(raw))
	}
	if len(out) > 0 && out[len(out)-1].Raw == "" {
		out = out[:len(out)-1]
	}
	return out
}

func parseLine(raw string) Line {
	line := Line{Raw: raw}
	s := strings.TrimSpace(raw)
	if s == "" || strings.HasPrefix(s, "#") {
		return line
	}
	s = strings.TrimPrefix(s, "export ")
	key, value, ok := strings.Cut(s, "=")
	key = strings.TrimSpace(key)
	if !ok || !keyPattern.MatchString(key) {
		return line
	}
	line.Kind, line.Key, line.Value = Pair, key, readValue(strings.TrimSpace(value))
	return line
}

// readValue reads a value after the "=" with the dotenv rules.
func readValue(v string) string {
	if v == "" {
		return ""
	}
	switch v[0] {
	case '\'':
		if end := strings.IndexByte(v[1:], '\''); end >= 0 {
			return v[1 : 1+end]
		}
	case '"':
		var b strings.Builder
		for i := 1; i < len(v); i++ {
			c := v[i]
			if c == '"' {
				return b.String()
			}
			if c == '\\' && i+1 < len(v) {
				i++
				switch v[i] {
				case 'n':
					b.WriteByte('\n')
				case 'r':
					b.WriteByte('\r')
				case 't':
					b.WriteByte('\t')
				case '"', '\\':
					b.WriteByte(v[i])
				default:
					b.WriteByte('\\')
					b.WriteByte(v[i])
				}
				continue
			}
			b.WriteByte(c)
		}
	}
	// Unquoted, or a quote that never closes: up to a " #" comment
	if i := strings.Index(v, " #"); i >= 0 {
		v = v[:i]
	}
	return strings.TrimSpace(v)
}

// Load fills the environment from the file at path: a variable that is set
// to more than "" keeps its value, so the service's own settings win. The
// first line of a key wins. It returns the keys it set.
func Load(path string, getenv func(string) string, setenv func(key, value string) error) ([]string, error) {
	text, err := os.ReadFile(path)
	if err != nil {
		return nil, fmt.Errorf("env file %s: %w", path, err)
	}
	var set []string
	seen := map[string]bool{}
	for _, line := range Parse(string(text)) {
		if line.Kind != Pair || seen[line.Key] {
			continue
		}
		seen[line.Key] = true
		if getenv(line.Key) != "" {
			continue
		}
		if err := setenv(line.Key, line.Value); err != nil {
			return set, fmt.Errorf("env file %s: %s: %w", path, line.Key, err)
		}
		set = append(set, line.Key)
	}
	return set, nil
}

// Entry is one setting of a template: its key, its default and the lines
// that explain it.
type Entry struct {
	Key, Default string
	About        []string
}

// Mentions reports the keys a file names, as a pair or as a commented-out
// pair ("# KEY=value").
func Mentions(text string) map[string]bool {
	out := map[string]bool{}
	for _, line := range Parse(text) {
		if line.Kind == Pair {
			out[line.Key] = true
			continue
		}
		s := strings.TrimSpace(line.Raw)
		if rest, ok := strings.CutPrefix(s, "#"); ok {
			if commented := parseLine(strings.TrimSpace(rest)); commented.Kind == Pair {
				out[commented.Key] = true
			}
		}
	}
	return out
}

// AddMissing returns text with every entry of template it does not mention
// appended as a commented-out line with its explanation, so a new release
// documents its new settings in the file without changing what is set.
// added lists the keys it appended; for none, text comes back unchanged.
func AddMissing(text string, template []Entry) (out string, added []string) {
	mentioned := Mentions(text)
	var b strings.Builder
	for _, e := range template {
		if mentioned[e.Key] {
			continue
		}
		if len(added) == 0 {
			b.WriteString("\n# Added by a newer NeoPBX release. Remove the # to change a value.\n")
		}
		b.WriteString("\n")
		for _, about := range e.About {
			b.WriteString("# " + about + "\n")
		}
		b.WriteString("# " + e.Key + "=" + e.Default + "\n")
		added = append(added, e.Key)
	}
	if len(added) == 0 {
		return text, nil
	}
	if text != "" && !strings.HasSuffix(text, "\n") {
		text += "\n"
	}
	return text + b.String(), added
}

// AddMissingToFile is AddMissing on the file at path, written in place
// with its mode kept. A file that mentions every key is not written.
func AddMissingToFile(path string, template []Entry) ([]string, error) {
	info, err := os.Stat(path)
	if err != nil {
		return nil, err
	}
	text, err := os.ReadFile(path)
	if err != nil {
		return nil, err
	}
	out, added := AddMissing(string(text), template)
	if len(added) == 0 {
		return nil, nil
	}
	tmp := path + ".tmp"
	if err := os.WriteFile(tmp, []byte(out), info.Mode().Perm()); err != nil {
		return nil, err
	}
	if err := os.Rename(tmp, path); err != nil {
		_ = os.Remove(tmp)
		return nil, err
	}
	return added, nil
}
