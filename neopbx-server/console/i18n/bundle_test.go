package i18n

import (
	"encoding/json"
	"net/http/httptest"
	"os"
	"strings"
	"testing"
	"testing/fstest"
)

func testBundle(t *testing.T) *Bundle {
	t.Helper()
	b := New(os.DirFS("testdata/lang"))
	err := b.Load()
	if err == nil || !strings.Contains(err.Error(), "language fr") || !strings.Contains(err.Error(), "language it") {
		t.Fatalf("Load error %v, want fr and it named", err)
	}
	return b
}

func TestLoadTakesTheGoodFilesAndNamesTheBadOnes(t *testing.T) {
	b := testBundle(t)
	var codes []string
	for _, l := range b.Loaded() {
		codes = append(codes, l.Code)
	}
	if strings.Join(codes, ",") != "en,de,pl" {
		t.Errorf("loaded %v", codes)
	}
	if b.Has("xx") || b.Has("fr") {
		t.Error("an unknown or broken language loaded")
	}
}

func TestAnEmptyFolderIsNoError(t *testing.T) {
	b := New(fstest.MapFS{})
	if err := b.Load(); err != nil {
		t.Fatal(err)
	}
	if got := b.T("en", "common.save", nil); got != "common.save" {
		t.Errorf("T without files = %q, want the key", got)
	}
	if len(b.Loaded()) != 0 {
		t.Error("languages without files")
	}
}

func TestTFallsBackToEnglishThenTheKey(t *testing.T) {
	b := testBundle(t)
	for _, c := range []struct{ lang, key, want string }{
		{"de", "common.save", "Speichern"},
		{"de", "common.only_english", "Only in English"},
		{"de", "common.nothing", "common.nothing"},
		{"fr", "common.save", "Save"},
		{"de", "common", "common"},
	} {
		if got := b.T(c.lang, c.key, nil); got != c.want {
			t.Errorf("T(%s, %s) = %q, want %q", c.lang, c.key, got, c.want)
		}
	}
	if got := b.T("de", "common.greeting", Vars{"name": "{name}x", "other": 1}); got != "Hallo, {name}x" {
		t.Errorf("placeholders: %q", got)
	}
	if got := b.T("en", "common.greeting", nil); got != "Hello, {name}" {
		t.Errorf("without values: %q", got)
	}
}

func TestPluralPicksTheFormOfTheLanguage(t *testing.T) {
	b := testBundle(t)
	for _, c := range []struct {
		lang  string
		count int64
		want  string
	}{
		{"en", 1, "1 call"}, {"en", 2, "2 calls"}, {"en", 0, "0 calls"},
		{"de", 1, "1 Anruf"}, {"de", 7, "7 Anrufe"},
		{"pl", 1, "1 połączenie"}, {"pl", 5, "5 połączeń"},
		// pl has no #few text: its other form
		{"pl", 3, "3 połączenia"},
		// a language that is not loaded: English
		{"ja", 1, "1 call"},
	} {
		if got := b.Plural(c.lang, "calls.count", c.count, nil); got != c.want {
			t.Errorf("Plural(%s, %d) = %q, want %q", c.lang, c.count, got, c.want)
		}
	}
}

func TestStringsAreMergedOverEnglishWithARevision(t *testing.T) {
	b := testBundle(t)
	body, rev, ok := b.Strings("de")
	if !ok || len(rev) != 16 {
		t.Fatalf("Strings(de) ok %v rev %q", ok, rev)
	}
	var tree map[string]map[string]any
	if err := json.Unmarshal(body, &tree); err != nil {
		t.Fatal(err)
	}
	if tree["common"]["save"] != "Speichern" || tree["common"]["only_english"] != "Only in English" || tree["meta"]["lang"] != "de" {
		t.Errorf("merged strings %v", tree)
	}
	_, enRev, _ := b.Strings("en")
	if enRev == rev {
		t.Error("two languages have one revision")
	}
	if _, _, ok := b.Strings("fr"); ok {
		t.Error("strings of a language that did not load")
	}
}

func TestKeysLeaveOutPluralForms(t *testing.T) {
	b := testBundle(t)
	got := strings.Join(b.Keys("en"), ",")
	if got != "calls.count,common.greeting,common.only_english,common.save,meta.direction,meta.lang,meta.name,meta.native_name" {
		t.Errorf("keys %s", got)
	}
}

func TestPickOrder(t *testing.T) {
	b := testBundle(t)
	for _, c := range []struct {
		account, cookie, accept, want string
	}{
		{"pl", "de", "de", "pl"},
		{"", "de", "pl", "de"},
		{"xx", "nope", "fr;q=1, pl;q=0.9, de;q=0.8", "pl"},
		{"", "", "de-AT,en;q=0.5", "de"},
		{"", "", "ja, it", "en"},
		{"", "", "pl;q=0, de", "de"},
	} {
		r := httptest.NewRequest("GET", "/", nil)
		if c.cookie != "" {
			r.Header.Set("Cookie", CookieName+"="+c.cookie)
		}
		if c.accept != "" {
			r.Header.Set("Accept-Language", c.accept)
		}
		if got := b.Pick(r, c.account, "en"); got != c.want {
			t.Errorf("%+v: %s", c, got)
		}
	}
}

func TestAcceptedMapsRegionalTags(t *testing.T) {
	has := func(code string) bool { return Known(code) }
	for header, want := range map[string]string{
		"zh-Hant-TW":         "zh-TW",
		"zh-HK":              "zh-TW",
		"zh-CN":              "zh",
		"zh-tw":              "zh-TW",
		"nn-NO":              "nb",
		"pt-BR":              "pt",
		"xx, *":              "",
		"de;q=0.2, fr;q=0.9": "fr",
	} {
		if got := Accepted(has, header); got != want {
			t.Errorf("Accepted(%q) = %q, want %q", header, got, want)
		}
	}
}

func TestLanguagesAreTheTwentySix(t *testing.T) {
	if len(Languages) != 26 {
		t.Errorf("%d languages", len(Languages))
	}
	seen := map[string]bool{}
	for _, l := range Languages {
		if seen[l.Code] || l.Name == "" || l.NativeName == "" {
			t.Errorf("language %+v", l)
		}
		seen[l.Code] = true
	}
	if !seen["de"] || !seen["zh-TW"] || !seen["ar"] || seen["he"] {
		t.Error("the table is not NeoPBX's list")
	}
}

func TestACopyHasTheTextsAndADefaultOfItsOwn(t *testing.T) {
	b := testBundle(t)
	b.SetDefault("pl")
	c := b.Copy()
	if got := c.T("de", "common.save", nil); got != "Speichern" {
		t.Errorf("the copy says %q", got)
	}
	if c.Default() != "pl" {
		t.Errorf("the copy's default is %q, want the original's", c.Default())
	}
	c.SetDefault("de")
	if b.Default() != "pl" {
		t.Errorf("setting the copy's default changed the original's to %q", b.Default())
	}
	if err := c.Load(); err == nil {
		t.Error("the copy reads its own files again")
	}
	if !b.Has("de") || !c.Has("pl") {
		t.Error("a language went missing")
	}
}
