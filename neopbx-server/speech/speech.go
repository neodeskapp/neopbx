// Package speech is the one interface NeoPBX has to speech engines. It
// has three roles: speech to text (Transcriber), text generation
// (Generator) and text to speech (Speaker). An engine fills one or more
// roles; the registry makes the engine an admin chose from the settings.
//
// Two engines exist: "local", whisper.cpp as a helper process on this
// server for speech to text (package speech/whisper), and "openai", any
// service that speaks the OpenAI API, for all three roles (package
// speech/openai). Only the second sends audio or text anywhere, and only
// when an admin chose it for a role (Settings, Engine.Leaves).
//
// The features on top (transcripts of voicemail and recordings,
// summaries, search) are in package transcripts.
package speech

import (
	"context"
	"errors"
	"strings"
)

// Role is one thing an engine can do.
type Role string

// The three roles.
const (
	RoleSpeechToText   Role = "speech_to_text"
	RoleTextGeneration Role = "text_generation"
	RoleTextToSpeech   Role = "text_to_speech"
)

// Roles lists the roles in the order the console shows them.
var Roles = []Role{RoleSpeechToText, RoleTextGeneration, RoleTextToSpeech}

// The names of the engines.
const (
	EngineOff    = "off"
	EngineLocal  = "local"
	EngineOpenAI = "openai"
)

// Errors every engine uses, so the callers tell them apart.
var (
	// ErrOff says no engine is chosen for the role.
	ErrOff = errors.New("speech: no engine is set for this")
	// ErrNotReady says the engine is chosen but cannot run: the local
	// engine or its model is not installed, the service has no address.
	ErrNotReady = errors.New("speech: the engine is not ready")
	// ErrTooLong says the audio plays longer than the settings allow.
	ErrTooLong = errors.New("speech: the audio is longer than the limit")
	// ErrTooLarge says a request or an answer is larger than the limit.
	ErrTooLarge = errors.New("speech: larger than the limit")
	// ErrBudget says a job ran out of its time budget.
	ErrBudget = errors.New("speech: the time budget ran out")
	// ErrUnsupported says the engine does not fill the role.
	ErrUnsupported = errors.New("speech: the engine does not do this")
)

// Word is one word with its time in the audio, when the engine gives
// word times.
type Word struct {
	Text    string `json:"text"`
	StartMS int64  `json:"start_ms"`
	EndMS   int64  `json:"end_ms"`
}

// Segment is a stretch of speech: a sentence or a part of one, with its
// time and, for a recording with a channel per party, the channel it was
// said on (1 or 2; 0 for mixed audio).
type Segment struct {
	Channel int    `json:"channel"`
	StartMS int64  `json:"start_ms"`
	EndMS   int64  `json:"end_ms"`
	Text    string `json:"text"`
	Words   []Word `json:"words"`
}

// Transcript is what speech to text makes of audio.
type Transcript struct {
	// Text is the whole text, the segments joined.
	Text string `json:"text"`
	// Language is the language the engine heard or was told, a code
	// such as "en" or "de"; "" when it does not say.
	Language string    `json:"language"`
	Segments []Segment `json:"segments"`
}

// TranscribeRequest is audio to turn into text.
type TranscribeRequest struct {
	// WAV is mono 16-bit PCM at 16 kHz (PrepareMono makes it).
	WAV []byte
	// DurationMS is how long WAV plays.
	DurationMS int64
	// Language is the language to expect, "" to let the engine detect it.
	Language string
}

// Transcriber turns speech into text.
type Transcriber interface {
	Transcribe(ctx context.Context, req TranscribeRequest) (Transcript, error)
}

// GenerateRequest asks for a text: System says what to do, Input is what
// to do it with (a transcript).
type GenerateRequest struct {
	System string
	Input  string
	// MaxTokens limits the answer; 0 lets the engine decide.
	MaxTokens int
}

// Generator writes text.
type Generator interface {
	Generate(ctx context.Context, req GenerateRequest) (string, error)
}

// SpeakRequest is a text to speak.
type SpeakRequest struct {
	Text     string
	Language string
	// Voice is the engine's name of a voice; "" takes the settings'.
	Voice string
}

// Speaker turns text into speech: a mono 16-bit PCM WAV file.
type Speaker interface {
	Speak(ctx context.Context, req SpeakRequest) ([]byte, error)
}

// Engine is one engine as the registry made it, with what it fills.
type Engine struct {
	// Name is the engine's name ("local", "openai").
	Name string
	// Model is the model it uses for the role it was made for.
	Model string
	// Leaves is set for an engine that sends audio or text off this
	// server.
	Leaves bool
	STT    Transcriber
	Text   Generator
	TTS    Speaker
}

// For returns the part of the engine for a role, nil when it has none.
func (e Engine) For(role Role) any {
	switch role {
	case RoleSpeechToText:
		if e.STT != nil {
			return e.STT
		}
	case RoleTextGeneration:
		if e.Text != nil {
			return e.Text
		}
	case RoleTextToSpeech:
		if e.TTS != nil {
			return e.TTS
		}
	}
	return nil
}

// JoinSegments writes the text of segments: one line per segment, with a
// speaker label when the segments come from more than one channel.
func JoinSegments(segs []Segment, label func(channel int) string) string {
	channels := map[int]bool{}
	for _, s := range segs {
		channels[s.Channel] = true
	}
	var b strings.Builder
	last := -1
	for _, s := range segs {
		text := strings.TrimSpace(s.Text)
		if text == "" {
			continue
		}
		if len(channels) > 1 && label != nil {
			if s.Channel != last {
				if b.Len() > 0 {
					b.WriteString("\n")
				}
				b.WriteString(label(s.Channel))
				b.WriteString(": ")
			} else {
				b.WriteString(" ")
			}
			last = s.Channel
		} else if b.Len() > 0 {
			b.WriteString(" ")
		}
		b.WriteString(text)
	}
	return b.String()
}
