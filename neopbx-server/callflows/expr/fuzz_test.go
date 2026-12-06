package expr

import (
	"testing"
)

// FuzzParse feeds the parser anything: it must never panic, every
// expression it takes must print a canonical form that parses to the same
// form, and evaluating it must never panic and must give a value of the
// type Check promised.
func FuzzParse(f *testing.F) {
	for _, s := range []string{
		"1 + 2 * 3", "caller.number == '+493023125017'", "if(vip, 'a', 'b')", "not (a and b) or c",
		"substr(caller.name, 0, 3)", "len('ä') > 0", "-(-(-1))", "'a' + 1 + true", "1 / 0", "hour() >= 9 && hour() < 17",
		"((((1))))", "\"\\n\\t\\\\\"", "number(answer) % 7", "today() == '2027-03-07'", "replace(caller.name, 'e', 'ee')",
	} {
		f.Add(s)
	}
	env := testEnv()
	f.Fuzz(func(t *testing.T, src string) {
		e, err := Parse(src)
		if err != nil {
			if _, ok := AsError(err); !ok {
				t.Fatalf("%q: error of another kind: %v", src, err)
			}
			return
		}
		canon := e.String()
		again, err := Parse(canon)
		if err != nil {
			t.Fatalf("%q: canonical form %q does not parse: %v", src, canon, err)
		}
		if again.String() != canon {
			t.Fatalf("%q: canonical form changes: %q then %q", src, canon, again.String())
		}
		typ, checkErr := e.Check(testTypes)
		v, err := e.Eval(env)
		if err != nil {
			if _, ok := AsError(err); !ok {
				t.Fatalf("%q: error of another kind: %v", src, err)
			}
			return
		}
		if len(v.Text()) > MaxString {
			t.Fatalf("%q: a string of %d bytes", src, len(v.Text()))
		}
		if checkErr == nil && typ != Any && v.Type() != typ {
			t.Fatalf("%q: Check said %v, the value is %v", src, typ, v.Type())
		}
	})
}

// FuzzTemplate checks the same for templates, and that a rendering without
// the secrets never holds a secret's value.
func FuzzTemplate(f *testing.F) {
	for _, s := range []string{"Hello {{caller.name}}", "{{secret.api_key}}", "{{", "}}{{1}}", "a{{1+}}b", "{{secret.x}}{{tries}}"} {
		f.Add(s)
	}
	env := testEnv()
	const value = "do-not-show-1f3c"
	f.Fuzz(func(t *testing.T, src string) {
		tpl, err := ParseTemplate(src, true)
		if err != nil {
			return
		}
		shown, err := tpl.Render(env, nil, nil)
		if err != nil {
			return
		}
		if len(tpl.Secrets()) > 0 && contains(shown, value) && !contains(src, value) {
			t.Fatalf("%q: the secret shows in %q", src, shown)
		}
		_, _ = tpl.Render(env, func(string) (string, bool) { return value, true }, nil)
	})
}

func contains(s, sub string) bool {
	for i := 0; i+len(sub) <= len(s); i++ {
		if s[i:i+len(sub)] == sub {
			return true
		}
	}
	return false
}
