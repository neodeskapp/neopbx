package audio

import "math"

// Trim cuts the silence at both ends. A 10 ms window counts as sound when
// its RMS level is above threshold dBFS, or above the signal's peak minus
// 40 dB when that is higher, so quiet noise around soft speech goes too.
// lead and tail are kept before the first and after the last window with
// sound, and the ends fade over 3 ms so the cut does not click. A signal
// without sound comes back empty.
func Trim(s Signal, threshold float64, leadMS, tailMS int) Signal {
	win := max(1, s.Rate/100)
	n := len(s.Samples)
	if n == 0 {
		return s
	}
	limit := math.Max(threshold, DB(s.Peak())-40)
	loud := func(start int) bool {
		end := min(n, start+win)
		return DB(math.Sqrt(meanSquare(s.Samples[start:end]))) > limit
	}
	first, last := -1, -1
	for start := 0; start < n; start += win {
		if loud(start) {
			if first < 0 {
				first = start
			}
			last = min(n, start+win)
		}
	}
	if first < 0 {
		return Signal{Rate: s.Rate}
	}
	from := max(0, first-leadMS*s.Rate/1000)
	to := min(n, last+tailMS*s.Rate/1000)
	out := append([]float64(nil), s.Samples[from:to]...)
	Fade(out, s.Rate, 3)
	return Signal{Rate: s.Rate, Samples: out}
}

// Fade ramps the first and last ms milliseconds of x in and out, in place.
func Fade(x []float64, rate, ms int) {
	f := min(len(x)/2, rate*ms/1000)
	for i := range f {
		g := float64(i) / float64(f)
		x[i] *= g
		x[len(x)-1-i] *= g
	}
}

// Silence is a signal of d milliseconds of silence.
func Silence(rate, ms int) Signal {
	return Signal{Rate: rate, Samples: make([]float64, rate*ms/1000)}
}
