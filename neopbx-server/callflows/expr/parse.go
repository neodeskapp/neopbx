package expr

import (
	"math"
	"strconv"
	"strings"
)

// The kinds of nodes of an expression's tree.
type nodeKind int

const (
	nLiteral nodeKind = iota
	nName
	nCall
	nUnary
	nBinary
)

type node struct {
	kind nodeKind
	pos  int
	val  Value  // nLiteral
	name string // nName: the variable; nCall: the function; nUnary, nBinary: the operator
	args []*node
}

// Expr is a parsed expression.
type Expr struct {
	src  string
	root *node
}

// Source is the text the expression was parsed from.
func (e *Expr) Source() string { return e.src }

// Names lists the variables the expression reads, each once, in the order
// they first appear.
func (e *Expr) Names() []string {
	var out []string
	seen := map[string]bool{}
	var walk func(n *node)
	walk = func(n *node) {
		if n.kind == nName && !seen[n.name] {
			seen[n.name] = true
			out = append(out, n.name)
		}
		for _, a := range n.args {
			walk(a)
		}
	}
	walk(e.root)
	return out
}

// String writes the expression in a canonical form that parses to the same
// tree: brackets only where the tree needs them, strings in double quotes.
func (e *Expr) String() string {
	var b strings.Builder
	write(&b, e.root)
	return b.String()
}

func write(b *strings.Builder, n *node) {
	switch n.kind {
	case nLiteral:
		if n.val.t == String {
			b.WriteString(quote(n.val.s))
		} else {
			b.WriteString(n.val.Text())
		}
	case nName:
		b.WriteString(n.name)
	case nCall:
		b.WriteString(n.name)
		b.WriteByte('(')
		for i, a := range n.args {
			if i > 0 {
				b.WriteString(", ")
			}
			write(b, a)
		}
		b.WriteByte(')')
	case nUnary:
		b.WriteString(n.name)
		writeChild(b, n.args[0], n.args[0].kind == nBinary)
	case nBinary:
		p := precedence[n.name]
		l, r := n.args[0], n.args[1]
		// Comparisons do not chain, so a comparison inside a comparison
		// of the same level keeps its brackets on either side.
		chain := p == 3 || p == 4
		writeChild(b, l, l.kind == nBinary && (precedence[l.name] < p || (chain && precedence[l.name] == p)))
		b.WriteString(" " + n.name + " ")
		writeChild(b, r, r.kind == nBinary && precedence[r.name] <= p)
	}
}

func writeChild(b *strings.Builder, n *node, brackets bool) {
	if brackets {
		b.WriteByte('(')
	}
	write(b, n)
	if brackets {
		b.WriteByte(')')
	}
}

// precedence of the binary operators, as levels has them.
var precedence = map[string]int{"||": 1, "&&": 2, "==": 3, "!=": 3, "<": 4, "<=": 4, ">": 4, ">=": 4,
	"+": 5, "-": 5, "*": 6, "/": 6, "%": 6}

func quote(s string) string {
	r := strings.NewReplacer(`\`, `\\`, `"`, `\"`, "\n", `\n`, "\t", `\t`)
	return `"` + r.Replace(s) + `"`
}

// Parse reads an expression.
func Parse(src string) (*Expr, error) {
	if len(src) > MaxLength {
		return nil, &Error{Code: CodeTooLong, Pos: -1, Want: strconv.Itoa(MaxLength), Got: strconv.Itoa(len(src))}
	}
	if strings.TrimSpace(src) == "" {
		return nil, &Error{Code: CodeEmpty, Pos: -1}
	}
	toks, err := lex(src)
	if err != nil {
		return nil, err
	}
	p := &parser{toks: toks}
	root, err := p.expr(0)
	if err != nil {
		return nil, err
	}
	if t := p.peek(); t.kind != tokEOF {
		return nil, errorAt(t.pos, CodeUnexpected, t.text)
	}
	return &Expr{src: src, root: root}, nil
}

// MustParse parses an expression a program wrote, and panics on a mistake.
func MustParse(src string) *Expr {
	e, err := Parse(src)
	if err != nil {
		panic(err)
	}
	return e
}

type parser struct {
	toks []token
	i    int
}

func (p *parser) peek() token { return p.toks[p.i] }
func (p *parser) next() token {
	t := p.toks[p.i]
	if t.kind != tokEOF {
		p.i++
	}
	return t
}

// binary operators by precedence, lowest first.
var levels = [][]string{
	{"||", "or"},
	{"&&", "and"},
	{"==", "!="},
	{"<", "<=", ">", ">="},
	{"+", "-"},
	{"*", "/", "%"},
}

// canonical names of the operators that have a word form.
var canonical = map[string]string{"or": "||", "and": "&&", "not": "!"}

func (p *parser) isOp(t token, ops []string) (string, bool) {
	for _, o := range ops {
		if (t.kind == tokOp || t.kind == tokName) && t.text == o {
			if t.kind == tokName && o != "or" && o != "and" {
				continue
			}
			if c, ok := canonical[o]; ok {
				return c, true
			}
			return o, true
		}
	}
	return "", false
}

func (p *parser) expr(depth int) (*node, error) {
	return p.level(0, depth)
}

func (p *parser) level(l, depth int) (*node, error) {
	if depth > MaxDepth {
		return nil, &Error{Code: CodeTooDeep, Pos: p.peek().pos, Want: strconv.Itoa(MaxDepth)}
	}
	if l == len(levels) {
		return p.unary(depth)
	}
	left, err := p.level(l+1, depth)
	if err != nil {
		return nil, err
	}
	for {
		t := p.peek()
		op, ok := p.isOp(t, levels[l])
		if !ok {
			return left, nil
		}
		p.next()
		right, err := p.level(l+1, depth)
		if err != nil {
			return nil, err
		}
		// Comparisons do not chain: a < b < c is a mistake, not (a < b) < c.
		if l == 2 || l == 3 {
			if t2 := p.peek(); func() bool { _, ok := p.isOp(t2, levels[l]); return ok }() {
				return nil, errorAt(t2.pos, CodeUnexpected, t2.text)
			}
		}
		left = &node{kind: nBinary, pos: t.pos, name: op, args: []*node{left, right}}
	}
}

func (p *parser) unary(depth int) (*node, error) {
	if depth > MaxDepth {
		return nil, &Error{Code: CodeTooDeep, Pos: p.peek().pos, Want: strconv.Itoa(MaxDepth)}
	}
	t := p.peek()
	if (t.kind == tokOp && (t.text == "-" || t.text == "!")) || (t.kind == tokName && t.text == "not") {
		p.next()
		inner, err := p.unary(depth + 1)
		if err != nil {
			return nil, err
		}
		op := t.text
		if c, ok := canonical[op]; ok {
			op = c
		}
		return &node{kind: nUnary, pos: t.pos, name: op, args: []*node{inner}}, nil
	}
	return p.primary(depth)
}

var reserved = map[string]bool{"true": true, "false": true, "and": true, "or": true, "not": true}

func (p *parser) primary(depth int) (*node, error) {
	t := p.next()
	switch t.kind {
	case tokEOF:
		return nil, &Error{Code: CodeUnexpectedEnd, Pos: t.pos}
	case tokNumber:
		n, err := strconv.ParseFloat(t.text, 64)
		if err != nil || math.IsInf(n, 0) {
			return nil, errorAt(t.pos, CodeBadNumber, t.text)
		}
		return &node{kind: nLiteral, pos: t.pos, val: Num(n)}, nil
	case tokString:
		if len(t.text) > MaxString {
			return nil, errorAt(t.pos, CodeStringTooLong, "")
		}
		return &node{kind: nLiteral, pos: t.pos, val: Str(t.text)}, nil
	case tokName:
		switch t.text {
		case "true":
			return &node{kind: nLiteral, pos: t.pos, val: Boolean(true)}, nil
		case "false":
			return &node{kind: nLiteral, pos: t.pos, val: Boolean(false)}, nil
		}
		if reserved[t.text] {
			return nil, errorAt(t.pos, CodeUnexpected, t.text)
		}
		if p.peek().kind == tokOp && p.peek().text == "(" {
			p.next()
			call := &node{kind: nCall, pos: t.pos, name: t.text}
			if p.peek().kind == tokOp && p.peek().text == ")" {
				p.next()
				return call, nil
			}
			for {
				arg, err := p.expr(depth + 1)
				if err != nil {
					return nil, err
				}
				call.args = append(call.args, arg)
				sep := p.next()
				if sep.kind == tokOp && sep.text == ")" {
					return call, nil
				}
				if sep.kind == tokEOF {
					return nil, &Error{Code: CodeUnexpectedEnd, Pos: sep.pos}
				}
				if sep.kind != tokOp || sep.text != "," {
					return nil, errorAt(sep.pos, CodeUnexpected, sep.text)
				}
			}
		}
		name := t.text
		for p.peek().kind == tokOp && p.peek().text == "." {
			dot := p.next()
			part := p.next()
			if part.kind != tokName {
				if part.kind == tokEOF {
					return nil, &Error{Code: CodeUnexpectedEnd, Pos: part.pos}
				}
				return nil, errorAt(dot.pos, CodeUnexpected, ".")
			}
			name += "." + part.text
		}
		return &node{kind: nName, pos: t.pos, name: name}, nil
	case tokOp:
		if t.text == "(" {
			inner, err := p.expr(depth + 1)
			if err != nil {
				return nil, err
			}
			end := p.next()
			if end.kind == tokEOF {
				return nil, &Error{Code: CodeUnexpectedEnd, Pos: end.pos}
			}
			if end.kind != tokOp || end.text != ")" {
				return nil, errorAt(end.pos, CodeUnexpected, end.text)
			}
			return inner, nil
		}
	}
	return nil, errorAt(t.pos, CodeUnexpected, t.text)
}
