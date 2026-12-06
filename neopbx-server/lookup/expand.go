package lookup

import (
	"encoding/json"
	"errors"
	"net/url"
	"strings"
)

// Templates fill a request with the values of one lookup: "{number}" in
// a path, a header or a body is replaced by the number, escaped for the
// place it stands in. Only names of the form {letters.and_digits} are
// placeholders; every other brace stays as it is, so a JSON body can be
// written as JSON. A placeholder that names no known value is refused when
// the template is saved, never filled with nothing at run time.

// Vars are the values a template may name.
type Vars map[string]string

// The contexts a value is escaped for.
type escaping int

const (
	escapePath escaping = iota
	escapeQuery
	escapeJSON
	escapeXML
	escapeForm
	escapeHeader
)

// ErrPlaceholder is the error of a template that names a value its
// request does not have.
var ErrPlaceholder = errors.New("lookup: unknown placeholder")

// placeholders returns the names a template uses, in order.
func placeholders(t string) []string {
	var out []string
	for i := 0; i < len(t); i++ {
		if t[i] != '{' {
			continue
		}
		end := strings.IndexByte(t[i+1:], '}')
		if end < 0 {
			break
		}
		name := t[i+1 : i+1+end]
		if isPlaceholder(name) {
			out = append(out, name)
			i += end + 1
		}
	}
	return out
}

func isPlaceholder(s string) bool {
	if s == "" || len(s) > 48 {
		return false
	}
	for i, r := range s {
		switch {
		case r >= 'a' && r <= 'z', r == '_':
		case (r >= '0' && r <= '9') || r == '.':
			if i == 0 {
				return false
			}
		default:
			return false
		}
	}
	return true
}

// checkTemplate refuses a template that names a value outside allowed.
func checkTemplate(t string, allowed []string) error {
	for _, name := range placeholders(t) {
		known := false
		for _, a := range allowed {
			if a == name {
				known = true
				break
			}
		}
		if !known {
			return ErrPlaceholder
		}
	}
	return nil
}

// expand fills a template with escaped values.
func expand(t string, vars Vars, how escaping) string {
	var b strings.Builder
	for i := 0; i < len(t); i++ {
		if t[i] == '{' {
			if end := strings.IndexByte(t[i+1:], '}'); end >= 0 {
				name := t[i+1 : i+1+end]
				if isPlaceholder(name) {
					b.WriteString(escape(vars[name], how))
					i += end + 1
					continue
				}
			}
		}
		b.WriteByte(t[i])
	}
	return b.String()
}

func escape(v string, how escaping) string {
	switch how {
	case escapePath:
		return url.PathEscape(v)
	case escapeQuery, escapeForm:
		return url.QueryEscape(v)
	case escapeJSON:
		var b strings.Builder
		enc := json.NewEncoder(&b)
		enc.SetEscapeHTML(false)
		_ = enc.Encode(v)
		s := strings.TrimSuffix(b.String(), "\n")
		return s[1 : len(s)-1]
	case escapeXML:
		var sb strings.Builder
		for _, r := range v {
			switch r {
			case '<':
				sb.WriteString("&lt;")
			case '>':
				sb.WriteString("&gt;")
			case '&':
				sb.WriteString("&amp;")
			case '"':
				sb.WriteString("&quot;")
			case '\'':
				sb.WriteString("&apos;")
			default:
				if r >= 0x20 || r == '\t' {
					sb.WriteRune(r)
				}
			}
		}
		return sb.String()
	case escapeHeader:
		return strings.Map(func(r rune) rune {
			if r < 0x20 || r == 0x7f {
				return -1
			}
			return r
		}, v)
	}
	return v
}

// expandTarget fills the path and query of a request: the values in the
// part before "?" are escaped as path segments, those after it as query
// values.
func expandTarget(t string, vars Vars) string {
	path, query, hasQuery := strings.Cut(t, "?")
	out := expand(path, vars, escapePath)
	if hasQuery {
		out += "?" + expand(query, vars, escapeQuery)
	}
	return out
}

// bodyEscaping is how the values of a body of a content type are escaped.
func bodyEscaping(contentType string) escaping {
	ct := strings.ToLower(contentType)
	switch {
	case strings.Contains(ct, "json"):
		return escapeJSON
	case strings.Contains(ct, "xml"):
		return escapeXML
	case strings.Contains(ct, "x-www-form-urlencoded"):
		return escapeForm
	}
	return escapeHeader
}
