package mailtemplates

import (
	"errors"
	"os"
	"strings"
	"testing"
	"testing/fstest"

	"github.com/neodeskapp/neopbx/neopbx-server/console/i18n"
)

func bundle(t *testing.T) *i18n.Bundle {
	t.Helper()
	files := fstest.MapFS{
		"en.json": {Data: []byte(`{"server":{"mail":{"greeting":"Hello {name},","footer_auto":"Sent automatically.",
			"welcome":{"subject":"Your account","lead":"Your username is {username}.","action":"Choose a password"}},"other":"x"}}`)},
		"de.json": {Data: []byte(`{"server":{"mail":{"greeting":"Hallo {name},","footer_auto":"Automatisch gesendet.",
			"welcome":{"subject":"Dein Konto","lead":"Dein Benutzername ist {username}.","action":"Passwort wählen"}},"other":"x"}}`)},
	}
	b := i18n.New(files)
	if err := b.Load(); err != nil {
		t.Fatal(err)
	}
	return b
}

func TestTemplatesGroupTheMailKeysWithCommonFirst(t *testing.T) {
	ts := Templates(bundle(t))
	if len(ts) != 2 || ts[0].Name != Common || ts[1].Name != "welcome" || len(ts[1].Keys) != 3 {
		t.Fatalf("templates %+v", ts)
	}
	if strings.Join(ts[0].Keys, ",") != "server.mail.footer_auto,server.mail.greeting" {
		t.Errorf("common %v", ts[0].Keys)
	}
}

func TestATextMayUseOnlyTheVariablesOfItsDefault(t *testing.T) {
	b := bundle(t)
	w, _ := Find(b, "welcome")
	if err := Check(b, w, "de", map[string]string{"server.mail.welcome.lead": "Hallo, {username}!"}); err != nil {
		t.Fatal(err)
	}
	var bad *ErrText
	if err := Check(b, w, "de", map[string]string{"server.mail.welcome.subject": "Konto von {username}"}); !errors.As(err, &bad) || bad.Reason != "variables" || len(bad.Allowed) != 0 {
		t.Fatalf("a variable the subject lacks: %v", err)
	}
	if err := Check(b, w, "de", map[string]string{"server.mail.greeting": "Hi"}); !errors.As(err, &bad) || bad.Reason != "unknown" {
		t.Fatalf("a key of another template: %v", err)
	}
	if err := Check(b, w, "de", map[string]string{"server.mail.welcome.lead": strings.Repeat("x", MaxText+1)}); !errors.As(err, &bad) || bad.Reason != "too_long" {
		t.Fatalf("too long: %v", err)
	}
	if err := Check(b, w, "xx", nil); !errors.Is(err, ErrLanguage) {
		t.Fatalf("unknown language: %v", err)
	}
}

func TestAnOverrideWinsOnlyInItsLanguage(t *testing.T) {
	b := bundle(t)
	b.SetOverrides("de", map[string]string{"server.mail.welcome.subject": "Willkommen"})
	if got := b.T("de", "server.mail.welcome.subject", nil); got != "Willkommen" {
		t.Errorf("de: %q", got)
	}
	if got := b.T("en", "server.mail.welcome.subject", nil); got != "Your account" {
		t.Errorf("en: %q", got)
	}
	if got := Default(b, "de", "server.mail.welcome.subject"); got != "Dein Konto" {
		t.Errorf("the default under an override: %q", got)
	}
	w, _ := Find(b, "welcome")
	p, err := Render(b, w, "de", map[string]string{"server.mail.welcome.lead": "Name: {username}"})
	if err != nil || p.Subject != "Willkommen" || !strings.Contains(p.Text, "Name: mia.weber") || !strings.Contains(p.Text, "Hallo Mia,") {
		t.Fatalf("preview %q %q %v", p.Subject, p.Text, err)
	}
}

// Every variable of every mail in the console's English file has a value
// in the preview, so an admin never sees a bare {name} there.
func TestEveryVariableOfTheMailsHasASample(t *testing.T) {
	b := i18n.New(os.DirFS("../console/static/files/lang"))
	if err := b.Load(); err != nil {
		t.Fatal(err)
	}
	for _, tmpl := range Templates(b) {
		for _, key := range tmpl.Keys {
			for _, v := range Variables(Default(b, "en", key)) {
				if _, ok := sample[v]; !ok {
					t.Errorf("%s: {%s} has no sample", key, v)
				}
			}
		}
	}
}
