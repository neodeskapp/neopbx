package expr

import (
	"math"
	"strings"
)

// Types answers the type of a variable for Check; ok is false for a name
// the flow does not know.
type Types func(name string) (Type, bool)

// Check checks an expression's names, functions and types before it runs
// and returns the type of its result. Any stands for a value whose type
// only the running flow knows; it passes every check.
func (e *Expr) Check(types Types) (Type, error) {
	return check(e.root, types)
}

func typeErr(n *node, want, got Type) *Error {
	return &Error{Code: CodeType, Pos: n.pos, Arg: n.name, Want: want.String(), Got: got.String()}
}

func check(n *node, types Types) (Type, error) {
	switch n.kind {
	case nLiteral:
		return n.val.t, nil
	case nName:
		if strings.HasPrefix(n.name, "secret.") {
			return Any, &Error{Code: CodeSecret, Pos: n.pos, Arg: n.name}
		}
		t, ok := types(n.name)
		if !ok {
			return Any, &Error{Code: CodeUnknownName, Pos: n.pos, Arg: n.name}
		}
		return t, nil
	case nCall:
		f, ok := Functions[n.name]
		if !ok {
			return Any, &Error{Code: CodeUnknownFunction, Pos: n.pos, Arg: n.name}
		}
		if len(n.args) != len(f.Args) {
			return Any, &Error{Code: CodeArgs, Pos: n.pos, Arg: n.name, Want: count(len(f.Args)), Got: count(len(n.args))}
		}
		got := make([]Type, len(n.args))
		for i, a := range n.args {
			t, err := check(a, types)
			if err != nil {
				return Any, err
			}
			if f.Args[i] != Any && t != Any && t != f.Args[i] {
				return Any, typeErr(a, f.Args[i], t)
			}
			got[i] = t
		}
		if f.Result == sameAs {
			// if(c, a, b): a and b must agree when both are known.
			a, b := got[f.resultOf], got[len(got)-1]
			if a != Any && b != Any && a != b {
				return Any, typeErr(n.args[len(n.args)-1], a, b)
			}
			if a == Any {
				return b, nil
			}
			return a, nil
		}
		return f.Result, nil
	case nUnary:
		t, err := check(n.args[0], types)
		if err != nil {
			return Any, err
		}
		want := Number
		if n.name == "!" {
			want = Bool
		}
		if t != Any && t != want {
			return Any, typeErr(n, want, t)
		}
		return want, nil
	case nBinary:
		l, err := check(n.args[0], types)
		if err != nil {
			return Any, err
		}
		r, err := check(n.args[1], types)
		if err != nil {
			return Any, err
		}
		switch n.name {
		case "||", "&&":
			for _, t := range []Type{l, r} {
				if t != Any && t != Bool {
					return Any, typeErr(n, Bool, t)
				}
			}
			return Bool, nil
		case "==", "!=":
			if l != Any && r != Any && l != r {
				return Any, typeErr(n, l, r)
			}
			return Bool, nil
		case "<", "<=", ">", ">=":
			if l == Bool || r == Bool {
				return Any, typeErr(n, Number, Bool)
			}
			if l != Any && r != Any && l != r {
				return Any, typeErr(n, l, r)
			}
			return Bool, nil
		case "+":
			if l == String || r == String {
				return String, nil
			}
			if l == Bool || r == Bool {
				return Any, typeErr(n, Number, Bool)
			}
			if l == Any || r == Any {
				return Any, nil
			}
			return Number, nil
		default:
			for _, t := range []Type{l, r} {
				if t != Any && t != Number {
					return Any, typeErr(n, Number, t)
				}
			}
			return Number, nil
		}
	}
	return Any, nil
}

// Eval evaluates the expression. Its errors are *Error values: a name the
// environment lacks, a type that does not fit, a division by zero, a
// string that grew too long.
func (e *Expr) Eval(env Env) (Value, error) {
	return eval(e.root, env)
}

func eval(n *node, env Env) (Value, error) {
	switch n.kind {
	case nLiteral:
		return n.val, nil
	case nName:
		if strings.HasPrefix(n.name, "secret.") {
			return Value{}, &Error{Code: CodeSecret, Pos: n.pos, Arg: n.name}
		}
		v, ok := env.Lookup(n.name)
		if !ok {
			return Value{}, &Error{Code: CodeUnknownName, Pos: n.pos, Arg: n.name}
		}
		return v, nil
	case nCall:
		f, ok := Functions[n.name]
		if !ok {
			return Value{}, &Error{Code: CodeUnknownFunction, Pos: n.pos, Arg: n.name}
		}
		if len(n.args) != len(f.Args) {
			return Value{}, &Error{Code: CodeArgs, Pos: n.pos, Arg: n.name, Want: count(len(f.Args)), Got: count(len(n.args))}
		}
		if n.name == "if" {
			c, err := eval(n.args[0], env)
			if err != nil {
				return Value{}, err
			}
			if c.Truthy() {
				return eval(n.args[1], env)
			}
			return eval(n.args[2], env)
		}
		args := make([]Value, len(n.args))
		for i, a := range n.args {
			v, err := eval(a, env)
			if err != nil {
				return Value{}, err
			}
			if f.Args[i] != Any && v.t != f.Args[i] {
				return Value{}, typeErr(a, f.Args[i], v.t)
			}
			args[i] = v
		}
		v, err := f.fn(env, args)
		if e, ok := AsError(err); ok && e.Pos < 0 {
			e.Pos = n.pos
		}
		return v, err
	case nUnary:
		v, err := eval(n.args[0], env)
		if err != nil {
			return Value{}, err
		}
		if n.name == "!" {
			return Boolean(!v.Truthy()), nil
		}
		if v.t != Number {
			return Value{}, typeErr(n, Number, v.t)
		}
		return Num(-v.n), nil
	case nBinary:
		l, err := eval(n.args[0], env)
		if err != nil {
			return Value{}, err
		}
		switch n.name {
		case "&&":
			if !l.Truthy() {
				return Boolean(false), nil
			}
			r, err := eval(n.args[1], env)
			if err != nil {
				return Value{}, err
			}
			return Boolean(r.Truthy()), nil
		case "||":
			if l.Truthy() {
				return Boolean(true), nil
			}
			r, err := eval(n.args[1], env)
			if err != nil {
				return Value{}, err
			}
			return Boolean(r.Truthy()), nil
		}
		r, err := eval(n.args[1], env)
		if err != nil {
			return Value{}, err
		}
		return binary(n, l, r)
	}
	return Value{}, &Error{Code: CodeUnexpected, Pos: n.pos}
}

func binary(n *node, l, r Value) (Value, error) {
	switch n.name {
	case "==", "!=":
		eq := false
		if l.t == r.t {
			eq = l == r
		} else {
			// Values of different types are equal when they read the same,
			// so a number from an HTTP answer equals the same text.
			eq = l.Text() == r.Text()
		}
		return Boolean(eq == (n.name == "==")), nil
	case "<", "<=", ">", ">=":
		var c int
		switch {
		case l.t == Number && r.t == Number:
			c = cmpNum(l.n, r.n)
		case l.t == String && r.t == String:
			c = strings.Compare(l.s, r.s)
		default:
			return Value{}, typeErr(n, l.t, r.t)
		}
		switch n.name {
		case "<":
			return Boolean(c < 0), nil
		case "<=":
			return Boolean(c <= 0), nil
		case ">":
			return Boolean(c > 0), nil
		}
		return Boolean(c >= 0), nil
	case "+":
		// Anything added to a string is text: "yes: " + true.
		if l.t == String || r.t == String {
			if len(l.Text())+len(r.Text()) > MaxString {
				return Value{}, &Error{Code: CodeStringTooLong, Pos: n.pos}
			}
			return Str(l.Text() + r.Text()), nil
		}
	}
	if l.t != Number {
		return Value{}, typeErr(n, Number, l.t)
	}
	if r.t != Number {
		return Value{}, typeErr(n, Number, r.t)
	}
	var out float64
	switch n.name {
	case "+":
		out = l.n + r.n
	case "-":
		out = l.n - r.n
	case "*":
		out = l.n * r.n
	case "/":
		if r.n == 0 {
			return Value{}, &Error{Code: CodeDivZero, Pos: n.pos}
		}
		out = l.n / r.n
	case "%":
		if r.n == 0 {
			return Value{}, &Error{Code: CodeDivZero, Pos: n.pos}
		}
		out = math.Mod(l.n, r.n)
	}
	if math.IsInf(out, 0) || math.IsNaN(out) {
		return Value{}, &Error{Code: CodeNotANumber, Pos: n.pos}
	}
	return Num(out), nil
}

func cmpNum(a, b float64) int {
	switch {
	case a < b:
		return -1
	case a > b:
		return 1
	}
	return 0
}
