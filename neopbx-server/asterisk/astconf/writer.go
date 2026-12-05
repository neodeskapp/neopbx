package astconf

import (
	"fmt"
	"regexp"
	"strings"
)

// confWriter builds one configuration file in Asterisk's format. Every value
// passes through renderValue, so nothing a person typed can end a line,
// open a section or start a comment. The first problem is kept in err and
// the file is refused.
type confWriter struct {
	file string
	b    strings.Builder
	err  error
}

// maxLineBytes is the longest line the writer writes. Asterisk's config
// reader skips a line longer than 8190 bytes with only a warning, and Dial
// takes at most 8192 bytes of arguments, so a longer line would vanish.
const maxLineBytes = 8000

var (
	reSectionName = regexp.MustCompile(`^[A-Za-z0-9_.-]{1,80}$`)
	reOptionName  = regexp.MustCompile(`^[A-Za-z0-9_.-]{1,64}$`)
)

func newConfWriter(file string) *confWriter {
	w := &confWriter{file: file}
	w.comment(
		"Written by NeoPBX from its settings. Changes made here are lost the",
		"next time NeoPBX writes the configuration. Local additions go into the",
		"custom/ folder; custom/README says which files are included where.",
	)
	return w
}

func (w *confWriter) fail(format string, args ...any) {
	if w.err == nil {
		w.err = fmt.Errorf("%s: %s", w.file, fmt.Sprintf(format, args...))
	}
}

// comment writes comment lines. Comments are fixed text from this package,
// never values from the config.
func (w *confWriter) comment(lines ...string) {
	for _, l := range lines {
		if strings.ContainsAny(l, "\r\n") {
			w.fail("comment with a line break")
			return
		}
		if l == "" {
			w.b.WriteString(";\n")
			continue
		}
		w.b.WriteString("; " + l + "\n")
	}
}

func (w *confWriter) blank() { w.b.WriteString("\n") }

// section starts a category after a blank line and the given comment lines.
func (w *confWriter) section(name string, comments ...string) {
	if !reSectionName.MatchString(name) {
		w.fail("section name %q", name)
		return
	}
	w.blank()
	w.comment(comments...)
	w.b.WriteString("[" + name + "]\n")
}

// set writes "name = value".
func (w *confWriter) set(name, value string) { w.option(name, " = ", value) }

// obj writes "name => value", the form the samples use for directories,
// log channels and dialplan lines.
func (w *confWriter) obj(name, value string) { w.option(name, " => ", value) }

func (w *confWriter) option(name, sep, value string) {
	if !reOptionName.MatchString(name) {
		w.fail("option name %q", name)
		return
	}
	v, err := renderValue(value)
	if err != nil {
		w.fail("%s: %v", name, err)
		return
	}
	if len(name)+len(sep)+len(v) > maxLineBytes {
		w.fail("%s: line longer than %d bytes", name, maxLineBytes)
		return
	}
	w.b.WriteString(name + sep + v + "\n")
}

// setBool writes "yes" or "no".
func (w *confWriter) setBool(name string, v bool) {
	if v {
		w.set(name, "yes")
	} else {
		w.set(name, "no")
	}
}

// setInt writes a number.
func (w *confWriter) setInt(name string, v int) { w.set(name, fmt.Sprint(v)) }

// directive writes "#include" or "#tryinclude" with a file or a pattern.
func (w *confWriter) directive(kind, target string) {
	if kind != "include" && kind != "tryinclude" {
		w.fail("directive %q", kind)
		return
	}
	if !rePattern.MatchString(target) {
		w.fail("include target %q", target)
		return
	}
	w.b.WriteString("#" + kind + " " + target + "\n")
}

var rePattern = regexp.MustCompile(`^[A-Za-z0-9_./*-]{1,128}$`)

// dialplan writes one dialplan line: "exten => ..." or " same => ...". The
// parts come from validated fields, and the line is checked again: no
// comment character and no control characters.
func (w *confWriter) dialplan(line string) {
	if strings.ContainsRune(line, ';') || hasControl(line) {
		w.fail("dialplan line %q", line)
		return
	}
	if len(line) > maxLineBytes {
		w.fail("dialplan line longer than %d bytes", maxLineBytes)
		return
	}
	w.b.WriteString(line + "\n")
}

func (w *confWriter) bytes() ([]byte, error) {
	if w.err != nil {
		return nil, w.err
	}
	return []byte(w.b.String()), nil
}

func hasControl(s string) bool {
	return freeTextProblem(strings.TrimSpace(s)) != "" || strings.ContainsAny(s, "\r\n\t")
}

// renderValue prepares a value for the right side of "name = value".
//
// Asterisk's parser ends a value at the first unescaped ";" and strips white
// space at both ends; a backslash right before ";" makes it a plain
// character and is removed. Nothing else is special in a value. So a value
// is refused when it holds a line break or another control character, or
// starts or ends with white space, and every ";" is written as "\;".
func renderValue(v string) (string, error) {
	if v == "" {
		return "", fmt.Errorf("empty value")
	}
	if p := freeTextProblem(v); p != "" {
		return "", fmt.Errorf("value %s", p)
	}
	return strings.ReplaceAll(v, ";", `\;`), nil
}
