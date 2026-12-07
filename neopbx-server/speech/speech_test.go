package speech

import (
	"context"
	"errors"
	"math"
	"strings"
	"testing"
	"time"
)

type fakeSTT struct{ calls int }

func (f *fakeSTT) Transcribe(ctx context.Context, req TranscribeRequest) (Transcript, error) {
	f.calls++
	return Transcript{Text: "hello"}, nil
}

func TestRegistryMakesOnlyTheChosenEngine(t *testing.T) {
	reg := NewRegistry()
	made := map[string]int{}
	stt := &fakeSTT{}
	for _, name := range []string{EngineLocal, EngineOpenAI} {
		reg.Add(name, func(set Settings, role Role) (Engine, error) {
			made[name]++
			return Engine{Name: name, STT: stt, Leaves: name == EngineOpenAI}, nil
		})
	}
	set := DefaultSettings()
	set.Transcription = EngineOff
	if _, err := reg.Engine(set, RoleSpeechToText); !errors.Is(err, ErrOff) {
		t.Fatalf("off: err = %v, want ErrOff", err)
	}
	if _, err := reg.Engine(set, RoleTextGeneration); !errors.Is(err, ErrOff) {
		t.Fatalf("text off: err = %v, want ErrOff", err)
	}
	if len(made) != 0 {
		t.Fatalf("an engine was made while every role is off: %v", made)
	}
	set.Transcription = EngineLocal
	e, err := reg.Engine(set, RoleSpeechToText)
	if err != nil || e.Name != EngineLocal || e.Leaves {
		t.Fatalf("local: %+v, %v", e, err)
	}
	if made[EngineOpenAI] != 0 {
		t.Fatalf("the service's engine was made for a local role")
	}
	// The local engine has no text generation.
	set.TextGeneration = EngineLocal
	if _, err := reg.Engine(set, RoleTextGeneration); !errors.Is(err, ErrUnsupported) {
		t.Fatalf("text on an engine without it: %v", err)
	}
}

func TestSettingsCheck(t *testing.T) {
	def, err := DefaultSettings().Check()
	if err != nil {
		t.Fatalf("defaults: %v", err)
	}
	if len(def.Leaving()) != 0 {
		t.Fatalf("the defaults send something off the server: %v", def.Leaving())
	}
	if def.Transcription != EngineLocal || !def.TranscribeVoicemail || def.TranscribeRecordings || def.TextGeneration != EngineOff {
		t.Fatalf("defaults: %+v", def)
	}
	cases := []struct {
		name  string
		edit  func(s *Settings)
		field string
	}{
		{"unknown engine", func(s *Settings) { s.Transcription = "cloud" }, "transcription"},
		{"text on local", func(s *Settings) { s.TextGeneration = EngineLocal }, "text_generation"},
		{"service without address", func(s *Settings) { s.Transcription = EngineOpenAI; s.Service.SpeechModel = "whisper-1" }, "transcription"},
		{"service without model", func(s *Settings) {
			s.Transcription = EngineOpenAI
			s.Service.BaseURL = "https://api.example.org/v1"
		}, "transcription"},
		{"plain http to the internet", func(s *Settings) { s.Service.BaseURL = "http://api.example.org/v1" }, "service.base_url"},
		{"address with a password", func(s *Settings) { s.Service.BaseURL = "https://u:p@api.example.org/v1" }, "service.base_url"},
		{"unknown model", func(s *Settings) { s.Local.Model = "huge" }, "local.model"},
		{"nice out of range", func(s *Settings) { s.Local.Nice = 20 }, "local.nice"},
		{"too many jobs", func(s *Settings) { s.Local.MaxJobs = 9 }, "local.max_jobs"},
		{"short budget", func(s *Settings) { s.Local.TimeBudgetSeconds = 5 }, "local.time_budget_seconds"},
		{"department id", func(s *Settings) { s.SummaryDepartmentIDs = []string{"x"} }, "summary_department_ids"},
		{"long prompt", func(s *Settings) { s.SummaryPrompt = strings.Repeat("a", MaxSummaryPrompt+1) }, "summary_prompt"},
		{"language", func(s *Settings) { s.Language = "German" }, "language"},
		{"key with a line break", func(s *Settings) { s.Service.APIKey = "a\nb" }, "service.api_key"},
	}
	for _, c := range cases {
		s := DefaultSettings()
		c.edit(&s)
		_, err := s.Check()
		var fe *FieldError
		if !errors.As(err, &fe) || fe.Field != c.field {
			t.Errorf("%s: err = %v, want the field %s", c.name, err, c.field)
		}
	}
	s := DefaultSettings()
	s.Service.BaseURL = "http://10.0.0.5:8080/v1/"
	s.Service.AllowPrivate = true
	s.Service.TextModel = "llama3"
	s.TextGeneration = EngineOpenAI
	s.SummaryDepartmentIDs = []string{"2", "2", "3"}
	got, err := s.Check()
	if err != nil {
		t.Fatalf("a local model server: %v", err)
	}
	if got.Service.BaseURL != "http://10.0.0.5:8080/v1" || len(got.SummaryDepartmentIDs) != 2 {
		t.Fatalf("checked: %+v", got)
	}
	if l := got.Leaving(); len(l) != 1 || l[0] != RoleTextGeneration {
		t.Fatalf("leaving = %v", l)
	}
	if !got.SummarizesDepartment("3") || got.SummarizesDepartment("4") {
		t.Fatalf("summary departments")
	}
}

func tone(rate int, freq float64, d time.Duration, amp float64) []int16 {
	n := int(int64(rate) * int64(d) / int64(time.Second))
	out := make([]int16, n)
	for i := range out {
		out[i] = int16(amp * 32767 * math.Sin(2*math.Pi*freq*float64(i)/float64(rate)))
	}
	return out
}

func TestSplitChannelsKeepsEachPartyApart(t *testing.T) {
	left := tone(8000, 440, time.Second, 0.5)
	right := make([]int16, 4000) // half a second of silence
	wav := StereoWAV(8000, left, right)
	chans, err := SplitChannels(wav, time.Minute)
	if err != nil {
		t.Fatal(err)
	}
	if len(chans) != 2 || chans[0].Number != 1 || chans[1].Number != 2 {
		t.Fatalf("channels: %+v", chans)
	}
	if chans[0].Silent || !chans[1].Silent {
		t.Fatalf("silence: first %v, second %v", chans[0].Silent, chans[1].Silent)
	}
	if chans[0].DurationMS != 1000 {
		t.Fatalf("duration %d", chans[0].DurationMS)
	}
	if _, err := SplitChannels(wav, 500*time.Millisecond); !errors.Is(err, ErrTooLong) {
		t.Fatalf("limit: %v", err)
	}
	mono, err := SplitChannels(StereoWAV(8000, left), time.Minute)
	if err != nil || len(mono) != 1 || mono[0].Number != 0 {
		t.Fatalf("mono: %+v %v", mono, err)
	}
	// 16 kHz out: 44 bytes of header and two bytes per sample.
	if got := len(mono[0].WAV); got != 44+2*16000 {
		t.Fatalf("mono WAV has %d bytes, want 16 kHz", got)
	}
	if _, err := SplitChannels([]byte("not audio"), 0); !errors.Is(err, ErrAudio) {
		t.Fatalf("not audio: %v", err)
	}
}

func TestMergeChannelsOrdersBySpeech(t *testing.T) {
	got := MergeChannels(map[int]Transcript{
		1: {Language: "de", Segments: []Segment{{StartMS: 0, EndMS: 900, Text: "Guten Tag"}, {StartMS: 3000, Text: "Danke"}}},
		2: {Segments: []Segment{{StartMS: 1000, Text: "Hallo"}}},
	})
	var order []string
	for _, s := range got.Segments {
		order = append(order, s.Text)
	}
	if strings.Join(order, "|") != "Guten Tag|Hallo|Danke" || got.Language != "de" || got.Segments[1].Channel != 2 {
		t.Fatalf("merged: %+v", got)
	}
	text := JoinSegments(got.Segments, func(c int) string { return map[int]string{1: "Anna", 2: "Ben"}[c] })
	if text != "Anna: Guten Tag\nBen: Hallo\nAnna: Danke" {
		t.Fatalf("joined: %q", text)
	}
	if JoinSegments([]Segment{{Text: "a "}, {Text: " b"}}, nil) != "a b" {
		t.Fatal("mono join")
	}
}

func TestWordErrorRate(t *testing.T) {
	cases := []struct {
		ref, hyp string
		want     float64
	}{
		{"Hello, world.", "hello world", 0},
		{"one two three four", "one too three four", 0.25},
		{"one two three four", "one three four", 0.25},
		{"one two", "one two three", 0.5},
		{"", "", 0},
		{"", "noise", 1},
		{"Grüß Gott", "grüß gott!", 0},
	}
	for _, c := range cases {
		if got := WordErrorRate(c.ref, c.hyp); math.Abs(got-c.want) > 1e-9 {
			t.Errorf("WER(%q, %q) = %v, want %v", c.ref, c.hyp, got, c.want)
		}
	}
}
