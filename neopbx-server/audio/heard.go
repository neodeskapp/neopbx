package audio

import (
	"math"
	"time"
)

// Heard is how long a signal has sound: the 10 ms windows whose RMS level
// is above threshold dBFS, added up. Unlike Trim the threshold is fixed,
// so a recording of line noise or a silent caller stays below it however
// quiet it is overall.
func Heard(s Signal, threshold float64) time.Duration {
	if s.Rate <= 0 {
		return 0
	}
	win := s.Rate / 100
	if win < 1 {
		win = 1
	}
	limit := math.Pow(10, threshold/20)
	limit *= limit
	n := 0
	for i := 0; i+win <= len(s.Samples); i += win {
		sum := 0.0
		for _, v := range s.Samples[i : i+win] {
			sum += v * v
		}
		if sum/float64(win) > limit {
			n++
		}
	}
	return time.Duration(n) * 10 * time.Millisecond
}
