package prompts

import (
	"encoding/json"
	"io/fs"
	"slices"
	"strings"
	"testing"
	"testing/fstest"
	"time"
)

func TestTheCatalogueIsComplete(t *testing.T) {
	c, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	if !slices.Equal(c.Languages, []string{"en", "de"}) {
		t.Errorf("languages %v", c.Languages)
	}
	// Every group the plan names has prompts
	groups := map[string]int{}
	for _, p := range c.Prompts {
		groups[p.Group]++
	}
	for _, g := range []string{"general", "unavailable", "error", "emergency", "hours", "ivr", "directory", "queue", "voicemail", "status", "park", "conference", "recording", "flow", "tone", "say"} {
		if groups[g] == 0 {
			t.Errorf("group %s has no prompts", g)
		}
	}
	for _, lang := range c.Languages {
		ids := map[string]bool{}
		for _, s := range c.Sounds(lang) {
			if ids[s.ID] {
				t.Errorf("%s: sound %s twice", lang, s.ID)
			}
			ids[s.ID] = true
			p := c.Prompt(s.Key)
			if p.Tone == nil && s.Text == "" {
				t.Errorf("%s: sound %s has no text", lang, s.ID)
			}
		}
	}
}

// catalogueFS is the real catalogue as a map, so a test can break it.
func catalogueFS(t *testing.T) fstest.MapFS {
	t.Helper()
	m := fstest.MapFS{}
	err := fs.WalkDir(files, ".", func(path string, d fs.DirEntry, err error) error {
		if err != nil || d.IsDir() {
			return err
		}
		b, err := fs.ReadFile(files, path)
		m[path] = &fstest.MapFile{Data: b}
		return err
	})
	if err != nil {
		t.Fatal(err)
	}
	return m
}

func edit(t *testing.T, m fstest.MapFS, name string, change func(v map[string]any)) {
	t.Helper()
	var v map[string]any
	if err := json.Unmarshal(m[name].Data, &v); err != nil {
		t.Fatal(err)
	}
	change(v)
	b, err := json.Marshal(v)
	if err != nil {
		t.Fatal(err)
	}
	m[name] = &fstest.MapFile{Data: b}
}

func TestTheCheckFindsWhatIsMissing(t *testing.T) {
	for _, tc := range []struct {
		name   string
		change func(m fstest.MapFS)
		want   string
	}{
		{"a text missing in German", func(m fstest.MapFS) {
			edit(t, m, "lang/de.json", func(v map[string]any) { delete(v, "queue.full") })
		}, "prompt queue.full has no text in de"},
		{"a text no prompt asks for", func(m fstest.MapFS) {
			edit(t, m, "lang/en.json", func(v map[string]any) { v["queue.lost"] = "Lost." })
		}, "lang/en.json: queue.lost is no prompt of the catalogue"},
		{"a placeholder the prompt lacks", func(m fstest.MapFS) {
			edit(t, m, "lang/en.json", func(v map[string]any) { v["queue.position"] = "You are caller number {place}." })
		}, "placeholder {place} is not one of the prompt's"},
		{"a placeholder left out", func(m fstest.MapFS) {
			edit(t, m, "lang/de.json", func(v map[string]any) { v["queue.position"] = "Sie sind bald dran." })
		}, "placeholder {position} is missing"},
		{"figures in a text", func(m fstest.MapFS) {
			edit(t, m, "lang/de.json", func(v map[string]any) { v["general.welcome"] = "Willkommen bei 1&1." })
		}, "holds figures"},
		{"a plural form missing", func(m fstest.MapFS) {
			edit(t, m, "lang/en.json", func(v map[string]any) {
				v["voicemail.new_messages"] = map[string]any{"other": "You have {count} new messages."}
			})
		}, `forms ["other"], want ["one" "other"]`},
		{"a form on a placeholder that is no number", func(m fstest.MapFS) {
			edit(t, m, "lang/de.json", func(v map[string]any) {
				v["unavailable.extension"] = "Die Durchwahl {extension:f} ist nicht erreichbar."
			})
		}, "{extension:f} takes no form"},
		{"a building block the speaker needs", func(m fstest.MapFS) {
			edit(t, m, "lang/de.json", func(v map[string]any) { delete(v, "say.number.one_feminine") })
		}, "the de speaker says say.number.one_feminine"},
		{"a building block missing in English", func(m fstest.MapFS) {
			edit(t, m, "lang/en.json", func(v map[string]any) { delete(v, "say.time.oh") })
		}, "the en speaker says say.time.oh"},
	} {
		t.Run(tc.name, func(t *testing.T) {
			m := catalogueFS(t)
			tc.change(m)
			_, err := LoadFS(m)
			if err == nil || !strings.Contains(err.Error(), tc.want) {
				t.Fatalf("want %q, got %v", tc.want, err)
			}
		})
	}
}

func TestTextsAreCutAtPlaceholders(t *testing.T) {
	c := MustLoad()
	got := c.PromptSounds("voicemail.new_messages", "de")
	want := []Sound{
		{ID: "voicemail.new_messages-one-1", Key: "voicemail.new_messages", Form: "one", Piece: 1, Text: "Sie haben"},
		{ID: "voicemail.new_messages-one-2", Key: "voicemail.new_messages", Form: "one", Piece: 2, Text: "neue Nachricht."},
		{ID: "voicemail.new_messages-other-1", Key: "voicemail.new_messages", Form: "other", Piece: 1, Text: "Sie haben"},
		{ID: "voicemail.new_messages-other-2", Key: "voicemail.new_messages", Form: "other", Piece: 2, Text: "neue Nachrichten."},
	}
	if !slices.Equal(got, want) {
		t.Errorf("got %+v", got)
	}
	got = c.PromptSounds("voicemail.envelope_received", "en")
	if len(got) != 2 || got[0].Text != "Received" || got[1].Text != "at" || got[1].ID != "voicemail.envelope_received-2" {
		t.Errorf("envelope: %+v", got)
	}
	got = c.PromptSounds("recording.notice_key", "de")
	if len(got) != 2 || got[1].Text != "Das Gespräch wird dann nicht aufgezeichnet." {
		t.Errorf("the piece after a placeholder starts with its punctuation: %+v", got)
	}
	got = c.PromptSounds("general.goodbye", "de")
	if len(got) != 1 || got[0].ID != "general.goodbye" || got[0].Text != "Auf Wiederhören." {
		t.Errorf("goodbye: %+v", got)
	}
	// A prompt in one language only
	if c.PromptSounds("ivr.option_language_de", "en") != nil || c.PromptSounds("ivr.option_language_de", "de") == nil {
		t.Error("ivr.option_language_de is in the wrong languages")
	}
}

func ids(parts []Part) string {
	var out []string
	for _, p := range parts {
		if p.Media != "" {
			out = append(out, "media:"+p.Media)
		} else {
			out = append(out, p.Sound)
		}
	}
	return strings.Join(out, " ")
}

func TestExpandSpeaksTheValues(t *testing.T) {
	c := MustLoad()
	now := time.Date(2026, 12, 5, 18, 0, 0, 0, time.UTC)
	for _, tc := range []struct {
		lang, key string
		vars      map[string]Value
		want      string
	}{
		{"de", "voicemail.new_messages", map[string]Value{"count": Number(1)},
			"voicemail.new_messages-one-1 say.number.one_feminine voicemail.new_messages-one-2"},
		{"de", "voicemail.new_messages", map[string]Value{"count": Number(3)},
			"voicemail.new_messages-other-1 say.number.3 voicemail.new_messages-other-2"},
		{"en", "voicemail.new_messages", map[string]Value{"count": Number(1)},
			"voicemail.new_messages-one-1 say.number.1 voicemail.new_messages-one-2"},
		{"de", "queue.wait_minutes", map[string]Value{"minutes": Number(1)},
			"queue.wait_minutes-one-1 say.number.one_feminine queue.wait_minutes-one-2"},
		{"de", "queue.position", map[string]Value{"position": Number(1)},
			"queue.position-1 say.number.1"},
		{"en", "voicemail.envelope_received", map[string]Value{
			"date": Date(time.Date(2026, 11, 2, 14, 30, 0, 0, time.UTC)), "time": Time(time.Date(2026, 11, 2, 14, 30, 0, 0, time.UTC))},
			"voicemail.envelope_received-1 say.date.on say.day.monday say.date.the say.ordinal.2 say.date.of say.month.11 voicemail.envelope_received-2 say.number.2 say.number.30 say.time.pm"},
		{"de", "voicemail.greeting_name", map[string]Value{"name": Media("sound:/var/lib/neopbx/media/names/7")},
			"media:sound:/var/lib/neopbx/media/names/7 voicemail.greeting_name-1"},
		{"de", "status.now", map[string]Value{"status": PromptValue("status.away")},
			"status.now-1 status.away"},
		{"de", "ivr.option_sales", map[string]Value{"key": Key("2")},
			"ivr.option_sales-1 say.key.2"},
		{"en", "general.goodbye", nil, "general.goodbye"},
		{"de", "tone.beep", nil, "tone.beep"},
	} {
		parts, err := c.Expand(tc.lang, tc.key, tc.vars, now)
		if err != nil {
			t.Fatalf("%s %s: %v", tc.lang, tc.key, err)
		}
		if got := ids(parts); got != tc.want {
			t.Errorf("%s %s:\n got %s\nwant %s", tc.lang, tc.key, got, tc.want)
		}
		// Every sound it names exists in the language
		sounds := map[string]bool{}
		for _, s := range c.Sounds(tc.lang) {
			sounds[s.ID] = true
		}
		for _, p := range parts {
			if p.Sound != "" && !sounds[p.Sound] {
				t.Errorf("%s %s: sound %s does not exist", tc.lang, tc.key, p.Sound)
			}
		}
	}
	for _, tc := range []struct {
		key  string
		vars map[string]Value
		want string
	}{
		{"queue.position", nil, "no value for placeholder position"},
		{"queue.position", map[string]Value{"position": Digits("1")}, "needs a number"},
		{"queue.position", map[string]Value{"position": Number(1), "x": Number(2)}, "no placeholder x"},
		{"queue.nothing", nil, "no such prompt"},
		{"ivr.option_language_en", map[string]Value{"key": Key("1")}, "no such prompt"},
		{"status.now", map[string]Value{"status": PromptValue("queue.position")}, "not a prompt without placeholders"},
		{"voicemail.greeting_name", map[string]Value{"name": Media("sound:a,b")}, "comma"},
		{"ivr.press_key", map[string]Value{"key": Key("x")}, "not a digit or key"},
	} {
		if _, err := c.Expand("de", tc.key, tc.vars, now); err == nil || !strings.Contains(err.Error(), tc.want) {
			t.Errorf("%s %v: want %q, got %v", tc.key, tc.vars, tc.want, err)
		}
	}
}
