//go:build calls

package calls_test

import (
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/calls"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/phonefarm"
	"github.com/neodeskapp/neopbx/neopbx-server/prompts"
)

// TestARefusedCallPlaysItsPromptAsEarlyMedia: a phone that dials a number
// nobody has hears the refusal's prompt before the call is refused
// (#276): Asterisk sends 183 with audio that follows the prompt's file,
// the call is never answered, and the phone gets 404 at the end.
func TestARefusedCallPlaysItsPromptAsEarlyMedia(t *testing.T) {
	t.Parallel()
	lib, enc, uploads := promptSetup(t)
	player := prompts.Player{Library: lib, Languages: []string{"de"}}
	var asked string
	pbx := calls.Start(t, calls.Setup{
		Extensions: []calls.Extension{
			{ID: "alice", Number: "201", Name: "Alice Example", Devices: []calls.Device{{ID: "a1", Codecs: []phonefarm.Codec{phonefarm.PCMU}}}},
		},
		Uploads: uploads,
		Engine: func(p *calls.PBX, cfg *engine.Config) {
			// The test pack has one prompt; every refusal plays it.
			cfg.Announcements = engine.AnnouncementsFunc(func(c *engine.Call, prompt string) []string {
				asked = prompt
				media, err := player.Media(prompts.Say("unavailable.person", nil))
				if err != nil {
					return nil
				}
				return media
			})
		},
	})
	ctx := pbx.Context()
	out, err := pbx.Phone("a1").Dial(ctx, "999")
	must(t, err)
	must(t, out.WaitRinging(ctx))
	must(t, out.HearsOtherAudio(ctx))
	code, err := out.WaitFailed(ctx)
	must(t, err)
	if code != 404 {
		t.Errorf("the refused call ended with %d, want 404", code)
	}
	rec, err := pbx.WaitEnded(ctx, "c1")
	must(t, err)
	wantOutcome(t, rec, engine.OutcomeUnknownNumber, engine.EndedBySystem)
	if asked != engine.PromptUnknown {
		t.Errorf("the engine asked for %q, want %q", asked, engine.PromptUnknown)
	}
	var got []float64
	for _, l := range out.Levels() {
		got = append(got, l.RMS)
	}
	corr, at := bestMatch(expected(enc, "ulaw"), envelope(got))
	t.Logf("the early media matches the file's envelope with %.3f from block %d of %d", corr, at, len(got))
	if corr < 0.85 {
		t.Errorf("what the phone heard before the refusal does not follow the prompt (correlation %.3f)", corr)
	}
	pbx.AssertIdle(pbx.Context())
}
