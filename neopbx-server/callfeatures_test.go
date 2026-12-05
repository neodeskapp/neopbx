package main

import (
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/prompts"
)

// The prompts parking, conference rooms and hot desking speak are in the
// catalogue in English and German, so the sound packs have them.
func TestThePromptsOfParkingConferencesAndHotDeskingExist(t *testing.T) {
	cat, err := prompts.Load()
	if err != nil {
		t.Fatal(err)
	}
	keys := []string{
		"park.empty",
		"conference.enter_pin", "conference.wrong_pin", "conference.record_name", "conference.joined", "conference.alone",
		"conference.others", "conference.wait_for_host", "conference.person_joined", "conference.person_left",
		"conference.muted", "conference.unmuted", "conference.locked", "conference.full", "conference.ended", "conference.not_open",
		"phone.hotdesk_in", "phone.hotdesk_out", "phone.hotdesk_refused",
		"voicemail.enter_pin", "voicemail.wrong_pin", "voicemail.enter_mailbox",
		"tone.join", "tone.leave", "tone.confirm",
	}
	for _, k := range keys {
		for _, lang := range []string{"en", "de"} {
			if !cat.Has(k, lang) {
				t.Errorf("%s has no %s text", k, lang)
			}
		}
	}
}
