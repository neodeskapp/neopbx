// Package expr is the small expression language of call flows: numbers,
// strings and booleans, arithmetic, comparisons, the call's variables and a
// fixed set of pure functions, among them the date and time of the call.
// It runs no code: the parser is written by hand, an expression has no
// loops, assignments or access to anything but the values its Env hands
// over, and every evaluation is bounded by the size of the expression.
//
// docs/call-flows.md describes the language for people who write flows.
package expr

import (
	"strings"
	"unicode/utf8"
)

// The limits of an expression.
const (
	// MaxLength is the longest expression or template, in bytes.
	MaxLength = 4096
	// MaxDepth is how deeply an expression may nest.
	MaxDepth = 40
	// MaxString is the longest string a value may hold, in bytes.
	MaxString = 64 << 10
)

type tokenKind int

const (
	tokEOF tokenKind = iota
	tokNumber
	tokString
	tokName
	tokOp
)

type token struct {
	kind tokenKind
	text string // the operator, the name, the number's digits or the string's value
	pos  int    // the byte offset in the source
}

// lex cuts src into tokens.
func lex(src string) ([]token, error) {
	var out []token
	i := 0
	for i < len(src) {
		c := src[i]
		switch {
		case c == ' ' || c == '\t' || c == '\n' || c == '\r':
			i++
		case c >= '0' && c <= '9':
			start := i
			for i < len(src) && src[i] >= '0' && src[i] <= '9' {
				i++
			}
			if i < len(src) && src[i] == '.' {
				i++
				if i >= len(src) || src[i] < '0' || src[i] > '9' {
					return nil, errorAt(start, CodeBadNumber, src[start:i])
				}
				for i < len(src) && src[i] >= '0' && src[i] <= '9' {
					i++
				}
			}
			if i < len(src) && isNameStart(src[i]) {
				return nil, errorAt(start, CodeBadNumber, src[start:i+1])
			}
			out = append(out, token{tokNumber, src[start:i], start})
		case c == '\'' || c == '"':
			s, n, err := lexString(src, i)
			if err != nil {
				return nil, err
			}
			out = append(out, token{tokString, s, i})
			i += n
		case isNameStart(c):
			start := i
			for i < len(src) && (isNameStart(src[i]) || (src[i] >= '0' && src[i] <= '9')) {
				i++
			}
			out = append(out, token{tokName, src[start:i], start})
		default:
			op := ""
			for _, o := range []string{"==", "!=", "<=", ">=", "&&", "||"} {
				if strings.HasPrefix(src[i:], o) {
					op = o
					break
				}
			}
			if op == "" && strings.ContainsRune("+-*/%<>!(),.", rune(c)) {
				op = string(c)
			}
			if op == "" {
				r, _ := utf8.DecodeRuneInString(src[i:])
				return nil, errorAt(i, CodeUnexpected, string(r))
			}
			out = append(out, token{tokOp, op, i})
			i += len(op)
		}
	}
	return append(out, token{tokEOF, "", len(src)}), nil
}

func isNameStart(c byte) bool {
	return c == '_' || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z')
}

// lexString reads a quoted string at src[i]; it returns the value and the
// number of bytes it took. Escapes: \\ \' \" \n \t.
func lexString(src string, i int) (string, int, error) {
	quote := src[i]
	var b strings.Builder
	j := i + 1
	for j < len(src) {
		c := src[j]
		switch {
		case c == quote:
			return b.String(), j + 1 - i, nil
		case c == '\\':
			if j+1 >= len(src) {
				return "", 0, errorAt(i, CodeUnterminated, "")
			}
			switch src[j+1] {
			case '\\', '\'', '"':
				b.WriteByte(src[j+1])
			case 'n':
				b.WriteByte('\n')
			case 't':
				b.WriteByte('\t')
			default:
				return "", 0, errorAt(j, CodeBadEscape, src[j:j+2])
			}
			j += 2
		default:
			b.WriteByte(c)
			j++
		}
	}
	return "", 0, errorAt(i, CodeUnterminated, "")
}
