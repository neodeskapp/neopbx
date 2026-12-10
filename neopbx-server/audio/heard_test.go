package audio

import (
	"math/rand/v2"
	"testing"
	"time"
)

// Heard counts the windows above the threshold: a soft voice of a mobile
// (a tone 35 dB below full scale) counts, line noise 60 dB below does not,
// and silence between counts nothing.
func TestHeardCountsOnlySoundAboveTheThreshold(t *testing.T) {
	soft := sine(8000, 440, -35, 700*time.Millisecond)
	noise := Signal{Rate: 8000, Samples: make([]float64, 8000*3)}
	r := rand.New(rand.NewPCG(1, 2))
	for i := range noise.Samples {
		noise.Samples[i] = (r.Float64()*2 - 1) * 0.001 // about -63 dBFS RMS
	}
	if got := Heard(noise, -45); got != 0 {
		t.Errorf("line noise heard for %v", got)
	}
	both := Signal{Rate: 8000, Samples: append(append(append([]float64{}, noise.Samples...), soft.Samples...), noise.Samples...)}
	if got := Heard(both, -45); got < 650*time.Millisecond || got > 720*time.Millisecond {
		t.Errorf("a soft voice of 700 ms in noise heard for %v", got)
	}
	if got := Heard(both, -30); got != 0 {
		t.Errorf("a voice below a -30 dB threshold heard for %v", got)
	}
	if got := Heard(Signal{Rate: 8000, Samples: make([]float64, 16000)}, -45); got != 0 {
		t.Errorf("silence heard for %v", got)
	}
	if got := Heard(Signal{}, -45); got != 0 {
		t.Errorf("an empty signal heard for %v", got)
	}
}
