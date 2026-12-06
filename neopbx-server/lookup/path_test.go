package lookup

import (
	"testing"
)

func TestPathsPickValuesFromJSON(t *testing.T) {
	v, err := decode([]byte(`{"data":{"items":[{"id":7,"name":"Clara","tags":["a","b"],"vip":true},{"id":8}]}}`), FormatJSON)
	if err != nil {
		t.Fatal(err)
	}
	cases := map[string]string{
		"data.items[0].id":      "7",
		"data.items.name":       "Clara", // a name on a list takes its first element
		"data.items[1].id":      "8",
		"data.items[0].tags[1]": "b",
		"data.items[0].vip":     "true",
		"data.items[2].id":      "",
		"data.missing":          "",
		"data.items[0].tags.x":  "",
	}
	for path, want := range cases {
		if got := PickText(v, path); got != want {
			t.Errorf("%s: got %q, want %q", path, got, want)
		}
	}
	if n := len(list(v, "data.items")); n != 2 {
		t.Errorf("items: %d", n)
	}
	if n := len(list(v, "data.items[0]")); n != 1 {
		t.Errorf("one item as a list: %d", n)
	}
}

func TestPathsPickValuesFromXML(t *testing.T) {
	v, err := decode([]byte(`<?xml version="1.0"?>
<Envelope><Body><Contact id="c-1"><Name>Ben Schulz</Name><Phone kind="work">+493023125300</Phone><Phone kind="mobile">+493023125301</Phone></Contact></Body></Envelope>`), FormatXML)
	if err != nil {
		t.Fatal(err)
	}
	cases := map[string]string{
		"Envelope.Body.Contact.@id":            "c-1",
		"Envelope.Body.Contact.Name":           "Ben Schulz",
		"Envelope.Body.Contact.Phone[1].@kind": "mobile",
		"Envelope.Body.Contact.Phone[0].#text": "+493023125300",
		"Envelope.Body.Contact[0].Name":        "Ben Schulz",
	}
	for path, want := range cases {
		if got := PickText(v, path); got != want {
			t.Errorf("%s: got %q, want %q", path, got, want)
		}
	}
}

func TestPathsRefuseWhatDoesNotRead(t *testing.T) {
	for _, p := range []string{"a..b", ".a", "a[", "a[x]", "a[-1]", "a b", "a.$where", "a[0]b", "{a}", string(make([]byte, 300))} {
		if CheckPath(p) == nil {
			t.Errorf("%q reads", p)
		}
	}
	for _, p := range []string{"", "a", "a.b[0].c", "@id", "#text", "ns:name", "a[0][1]", "items[12].first-name"} {
		if err := CheckPath(p); err != nil {
			t.Errorf("%q: %v", p, err)
		}
	}
}

func TestBadAnswersAreErrors(t *testing.T) {
	if _, err := decode([]byte(`{"a":`), FormatJSON); err == nil {
		t.Error("broken JSON reads")
	}
	if _, err := decode([]byte(`<a><b></a>`), FormatXML); err == nil {
		t.Error("broken XML reads")
	}
	deep := ""
	for range 100 {
		deep += "<a>"
	}
	if _, err := decode([]byte(deep), FormatXML); err == nil {
		t.Error("XML nesting 100 deep reads")
	}
}

func TestTemplatesEscapeValuesForWhereTheyStand(t *testing.T) {
	vars := Vars{"number": "+49 30/23125&x=1", "query": `a"b<c`}
	if got := expandTarget("/contacts/{number}?phone={number}&q={query}", vars); got !=
		"/contacts/+49%2030%2F23125&x=1?phone=%2B49+30%2F23125%26x%3D1&q=a%22b%3Cc" {
		t.Errorf("target %q", got)
	}
	if got := expand(`{"phone":"{number}","q":"{query}","x":{"y":1}}`, vars, escapeJSON); got !=
		`{"phone":"+49 30/23125&x=1","q":"a\"b<c","x":{"y":1}}` {
		t.Errorf("json %q", got)
	}
	if got := expand(`<q>{query}</q>`, vars, escapeXML); got != `<q>a&quot;b&lt;c</q>` {
		t.Errorf("xml %q", got)
	}
	if got := expand("{query}", Vars{"query": "a\r\nX-Evil: 1"}, escapeHeader); got != "aX-Evil: 1" {
		t.Errorf("header %q", got)
	}
}

func TestTemplatesNameOnlyKnownValues(t *testing.T) {
	if err := checkTemplate(`{"a":{number}}`, lookupVars); err != nil {
		t.Error(err)
	}
	if err := checkTemplate(`/x?secret={secret}`, lookupVars); err == nil {
		t.Error("{secret} is a known value")
	}
	if err := checkTemplate(`/x?q={query}`, lookupVars); err == nil {
		t.Error("a lookup may name {query}")
	}
}
