package lookup

import (
	"bytes"
	"encoding/json"
	"encoding/xml"
	"errors"
	"fmt"
	"io"
	"strconv"
	"strings"
)

// The path language picks values out of a provider's answer. A path is
// names joined by dots, each name optionally followed by indexes:
//
//	data.items            the member items of the member data
//	contacts[0].name      the name of the first contact
//	Envelope.Body.Contact.@id   an XML attribute
//	phones[1]             the second element of a list
//
// A name on a list applies to its first element, so a path works whether
// a provider sends one contact or a list of them. An XML document reads as
// nested objects: an element is an object of its child elements by local
// name (a repeated element is a list), its attributes are members "@name"
// and its text is "#text"; an element with only text is that text. Paths
// never run code and never reach anything but the answer they are given.

// MaxPathLength limits a path.
const MaxPathLength = 200

// maxSegments limits the names and indexes of one path.
const maxSegments = 32

// step is one part of a path: a member name, or an index when name is
// empty.
type step struct {
	name  string
	index int
}

// ErrPath is the error of a path that does not read.
var ErrPath = errors.New("lookup: invalid path")

// parsePath reads a path. The empty path is the answer itself.
func parsePath(p string) ([]step, error) {
	if p == "" {
		return nil, nil
	}
	if len(p) > MaxPathLength {
		return nil, ErrPath
	}
	var out []step
	for _, part := range strings.Split(p, ".") {
		name, rest, _ := strings.Cut(part, "[")
		if name == "" && rest == "" {
			return nil, ErrPath
		}
		if name != "" {
			if !validName(name) {
				return nil, ErrPath
			}
			out = append(out, step{name: name})
		}
		if rest != "" || strings.Contains(part, "[") {
			rest = "[" + rest
			for rest != "" {
				if rest[0] != '[' {
					return nil, ErrPath
				}
				end := strings.IndexByte(rest, ']')
				if end < 2 {
					return nil, ErrPath
				}
				n, err := strconv.Atoi(rest[1:end])
				if err != nil || n < 0 || n > 9999 {
					return nil, ErrPath
				}
				out = append(out, step{index: n})
				rest = rest[end+1:]
			}
		}
		if len(out) > maxSegments {
			return nil, ErrPath
		}
	}
	return out, nil
}

// validName reports whether a member name may stand in a path: letters,
// digits, "_", "-" and ":", optionally after "@" (an XML attribute), or
// "#text".
func validName(s string) bool {
	if s == "#text" {
		return true
	}
	s = strings.TrimPrefix(s, "@")
	if s == "" || len(s) > 64 {
		return false
	}
	for _, r := range s {
		switch {
		case r >= 'a' && r <= 'z', r >= 'A' && r <= 'Z', r >= '0' && r <= '9', r == '_', r == '-', r == ':':
		default:
			return false
		}
	}
	return true
}

// CheckPath reports whether p reads as a path.
func CheckPath(p string) error {
	_, err := parsePath(p)
	return err
}

// pick follows a path through a decoded answer. ok is false when a step
// finds nothing.
func pick(v any, path []step) (any, bool) {
	for _, s := range path {
		if s.name == "" {
			list, isList := v.([]any)
			if !isList {
				// An index on a single value: [0] is the value itself, as
				// an XML element that came once.
				if s.index == 0 && v != nil {
					continue
				}
				return nil, false
			}
			if s.index >= len(list) {
				return nil, false
			}
			v = list[s.index]
			continue
		}
		if list, isList := v.([]any); isList {
			if len(list) == 0 {
				return nil, false
			}
			v = list[0]
		}
		obj, isObj := v.(map[string]any)
		if !isObj {
			return nil, false
		}
		next, found := obj[s.name]
		if !found {
			return nil, false
		}
		v = next
	}
	return v, v != nil
}

// Pick returns the value at a path, nil when there is none.
func Pick(v any, path string) any {
	p, err := parsePath(path)
	if err != nil {
		return nil
	}
	out, _ := pick(v, p)
	return out
}

// text turns a picked value into text: strings as they are, numbers as
// written, true and false; objects and lists have no text.
func text(v any) string {
	switch x := v.(type) {
	case string:
		return x
	case json.Number:
		return x.String()
	case bool:
		return strconv.FormatBool(x)
	case map[string]any:
		if t, ok := x["#text"].(string); ok {
			return t
		}
	}
	return ""
}

// PickText returns the text at a path, "" when there is none.
func PickText(v any, path string) string {
	if path == "" {
		return ""
	}
	return strings.TrimSpace(text(Pick(v, path)))
}

// list returns the elements at a path: a list as it is, a single value as
// a list of one, nothing as none.
func list(v any, path string) []any {
	x := Pick(v, path)
	if path == "" {
		x = v
	}
	switch y := x.(type) {
	case nil:
		return nil
	case []any:
		return y
	default:
		return []any{y}
	}
}

// Answer formats.
const (
	FormatJSON = "json"
	FormatXML  = "xml"
)

// MaxAnswerBytes limits what a provider may send.
const MaxAnswerBytes = 1 << 20

// maxXMLDepth limits how deep an XML answer may nest.
const maxXMLDepth = 64

// decode reads an answer as JSON or XML into maps, lists, strings,
// json.Number and bool.
func decode(body []byte, format string) (any, error) {
	if len(bytes.TrimSpace(body)) == 0 {
		return nil, nil
	}
	if format == FormatXML {
		return decodeXML(body)
	}
	d := json.NewDecoder(bytes.NewReader(body))
	d.UseNumber()
	var v any
	if err := d.Decode(&v); err != nil {
		return nil, fmt.Errorf("lookup: the answer is not JSON: %w", err)
	}
	return v, nil
}

// decodeXML reads an XML document. It does not load external entities or
// DTDs (encoding/xml never does).
func decodeXML(body []byte) (any, error) {
	d := xml.NewDecoder(bytes.NewReader(body))
	d.Strict = true
	type frame struct {
		obj  map[string]any
		name string
		text strings.Builder
	}
	root := map[string]any{}
	stack := []*frame{{obj: root}}
	for {
		tok, err := d.Token()
		if errors.Is(err, io.EOF) {
			break
		}
		if err != nil {
			return nil, fmt.Errorf("lookup: the answer is not XML: %w", err)
		}
		switch t := tok.(type) {
		case xml.StartElement:
			if len(stack) > maxXMLDepth {
				return nil, errors.New("lookup: the XML answer nests too deep")
			}
			f := &frame{obj: map[string]any{}, name: t.Name.Local}
			for _, a := range t.Attr {
				f.obj["@"+a.Name.Local] = a.Value
			}
			stack = append(stack, f)
		case xml.CharData:
			stack[len(stack)-1].text.Write(t)
		case xml.EndElement:
			f := stack[len(stack)-1]
			stack = stack[:len(stack)-1]
			var v any = f.obj
			txt := strings.TrimSpace(f.text.String())
			if len(f.obj) == 0 {
				v = txt
			} else if txt != "" {
				f.obj["#text"] = txt
			}
			parent := stack[len(stack)-1].obj
			if old, found := parent[f.name]; found {
				if l, isList := old.([]any); isList {
					parent[f.name] = append(l, v)
				} else {
					parent[f.name] = []any{old, v}
				}
			} else {
				parent[f.name] = v
			}
		}
	}
	return root, nil
}
