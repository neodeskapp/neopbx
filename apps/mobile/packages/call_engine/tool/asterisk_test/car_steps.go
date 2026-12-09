package main

import (
	"context"
	"net/http"
	"time"
)

// Steps of the car's end-to-end test (apps/mobile/integration_test/car_test.dart).
func (c *controlServer) addCarSteps(mux *http.ServeMux) {
	mux.HandleFunc("POST /step/verify-speaker-audio", c.verifySpeakerAudio)
}

// verifySpeakerAudio waits until the emulator's speaker plays sound, of any
// frequency, for at least half a second: a voicemail played from the car.
func (c *controlServer) verifySpeakerAudio(w http.ResponseWriter, r *http.Request) {
	ctx, cancel := context.WithTimeout(r.Context(), 15*time.Second)
	defer cancel()
	if err := c.speaker.HearsAudio(ctx, time.Now().Add(-time.Second), 25); err != nil {
		fail(w, "verify-speaker-audio", err)
		return
	}
	writeJSON(w, http.StatusOK, map[string]bool{"ok": true})
}
