package expr

import (
	"math"
	"strconv"
	"strings"
	"time"
	"unicode/utf8"
)

// Env is what an expression may read: the variables and the time of the
// call. Nothing else reaches it.
type Env interface {
	// Lookup returns a variable's value.
	Lookup(name string) (Value, bool)
	// Now is the time in the flow's time zone.
	Now() time.Time
}

// sameAs marks a function whose result has the type of one of its
// arguments.
const sameAs = Type(-1)

// Function is one function of the language.
type Function struct {
	Name string `json:"name"`
	// Args are the types of the arguments; Any takes every type.
	Args []Type `json:"-"`
	// Result is the type of the result.
	Result Type `json:"-"`
	// resultOf is the argument whose type is the result's, when Result is
	// sameAs.
	resultOf int
	fn       func(env Env, args []Value) (Value, error)
}

func str1(f func(string) string) func(Env, []Value) (Value, error) {
	return func(_ Env, a []Value) (Value, error) { return limit(Str(f(a[0].s))) }
}

func num1(f func(float64) float64) func(Env, []Value) (Value, error) {
	return func(_ Env, a []Value) (Value, error) { return Num(f(a[0].n)), nil }
}

func clock(f func(time.Time) Value) func(Env, []Value) (Value, error) {
	return func(env Env, _ []Value) (Value, error) { return f(env.Now()), nil }
}

// Functions are the language's functions, by name.
var Functions = map[string]*Function{}

func init() {
	for _, f := range []*Function{
		{Name: "len", Args: []Type{String}, Result: Number, fn: func(_ Env, a []Value) (Value, error) {
			return Num(float64(utf8.RuneCountInString(a[0].s))), nil
		}},
		{Name: "upper", Args: []Type{String}, Result: String, fn: str1(strings.ToUpper)},
		{Name: "lower", Args: []Type{String}, Result: String, fn: str1(strings.ToLower)},
		{Name: "trim", Args: []Type{String}, Result: String, fn: str1(strings.TrimSpace)},
		{Name: "digits", Args: []Type{String}, Result: String, fn: str1(func(s string) string {
			return strings.Map(func(r rune) rune {
				if r >= '0' && r <= '9' {
					return r
				}
				return -1
			}, s)
		})},
		{Name: "contains", Args: []Type{String, String}, Result: Bool, fn: func(_ Env, a []Value) (Value, error) {
			return Boolean(strings.Contains(a[0].s, a[1].s)), nil
		}},
		{Name: "starts_with", Args: []Type{String, String}, Result: Bool, fn: func(_ Env, a []Value) (Value, error) {
			return Boolean(strings.HasPrefix(a[0].s, a[1].s)), nil
		}},
		{Name: "ends_with", Args: []Type{String, String}, Result: Bool, fn: func(_ Env, a []Value) (Value, error) {
			return Boolean(strings.HasSuffix(a[0].s, a[1].s)), nil
		}},
		{Name: "substr", Args: []Type{String, Number, Number}, Result: String, fn: func(_ Env, a []Value) (Value, error) {
			r := []rune(a[0].s)
			start := clampIndex(a[1].n, len(r))
			end := start + clampIndex(a[2].n, len(r)-start)
			return Str(string(r[start:end])), nil
		}},
		{Name: "replace", Args: []Type{String, String, String}, Result: String, fn: func(_ Env, a []Value) (Value, error) {
			if a[1].s == "" {
				return Str(a[0].s), nil
			}
			n := strings.Count(a[0].s, a[1].s)
			if len(a[0].s)+n*(len(a[2].s)-len(a[1].s)) > MaxString {
				return Value{}, &Error{Code: CodeStringTooLong, Pos: -1}
			}
			return Str(strings.ReplaceAll(a[0].s, a[1].s, a[2].s)), nil
		}},
		{Name: "number", Args: []Type{Any}, Result: Number, fn: func(_ Env, a []Value) (Value, error) {
			return Convert(a[0], Number)
		}},
		{Name: "is_number", Args: []Type{Any}, Result: Bool, fn: func(_ Env, a []Value) (Value, error) {
			if a[0].t == Number {
				return Boolean(true), nil
			}
			_, err := Convert(a[0], Number)
			return Boolean(a[0].t == String && err == nil), nil
		}},
		{Name: "string", Args: []Type{Any}, Result: String, fn: func(_ Env, a []Value) (Value, error) {
			return Str(a[0].Text()), nil
		}},
		{Name: "round", Args: []Type{Number}, Result: Number, fn: num1(math.Round)},
		{Name: "floor", Args: []Type{Number}, Result: Number, fn: num1(math.Floor)},
		{Name: "ceil", Args: []Type{Number}, Result: Number, fn: num1(math.Ceil)},
		{Name: "abs", Args: []Type{Number}, Result: Number, fn: num1(math.Abs)},
		{Name: "min", Args: []Type{Number, Number}, Result: Number, fn: func(_ Env, a []Value) (Value, error) {
			return Num(math.Min(a[0].n, a[1].n)), nil
		}},
		{Name: "max", Args: []Type{Number, Number}, Result: Number, fn: func(_ Env, a []Value) (Value, error) {
			return Num(math.Max(a[0].n, a[1].n)), nil
		}},
		{Name: "if", Args: []Type{Bool, Any, Any}, Result: sameAs, resultOf: 1, fn: func(_ Env, a []Value) (Value, error) {
			if a[0].Truthy() {
				return a[1], nil
			}
			return a[2], nil
		}},
		{Name: "hour", Result: Number, fn: clock(func(t time.Time) Value { return Num(float64(t.Hour())) })},
		{Name: "minute", Result: Number, fn: clock(func(t time.Time) Value { return Num(float64(t.Minute())) })},
		{Name: "weekday", Result: Number, fn: clock(func(t time.Time) Value {
			d := int(t.Weekday())
			if d == 0 {
				d = 7
			}
			return Num(float64(d))
		})},
		{Name: "day", Result: Number, fn: clock(func(t time.Time) Value { return Num(float64(t.Day())) })},
		{Name: "month", Result: Number, fn: clock(func(t time.Time) Value { return Num(float64(t.Month())) })},
		{Name: "year", Result: Number, fn: clock(func(t time.Time) Value { return Num(float64(t.Year())) })},
		{Name: "today", Result: String, fn: clock(func(t time.Time) Value { return Str(t.Format("2006-01-02")) })},
		{Name: "time_of_day", Result: String, fn: clock(func(t time.Time) Value { return Str(t.Format("15:04")) })},
	} {
		Functions[f.Name] = f
	}
}

func clampIndex(n float64, max int) int {
	if n != n || n <= 0 {
		return 0
	}
	if n >= float64(max) {
		return max
	}
	return int(n)
}

func limit(v Value) (Value, error) {
	if len(v.s) > MaxString {
		return Value{}, &Error{Code: CodeStringTooLong, Pos: -1}
	}
	return v, nil
}

// FunctionNames lists the functions in a fixed order, for the designer.
func FunctionNames() []string {
	return []string{"len", "upper", "lower", "trim", "digits", "contains", "starts_with", "ends_with", "substr", "replace",
		"number", "is_number", "string", "round", "floor", "ceil", "abs", "min", "max", "if",
		"hour", "minute", "weekday", "day", "month", "year", "today", "time_of_day"}
}

// Signature is a function's signature as the designer shows it:
// "substr(string, number, number) string".
func (f *Function) Signature() string {
	parts := make([]string, len(f.Args))
	for i, a := range f.Args {
		parts[i] = a.String()
	}
	res := f.Result.String()
	if f.Result == sameAs {
		res = "any"
	}
	return f.Name + "(" + strings.Join(parts, ", ") + ") " + res
}

func count(n int) string { return strconv.Itoa(n) }
