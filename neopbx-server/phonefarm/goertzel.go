package phonefarm

import "math"

// goertzelPower returns the power of one frequency in a block of samples,
// computed with the Goertzel algorithm for an arbitrary (not necessarily
// whole-bin) frequency.
func goertzelPower(samples []int16, rate, freq float64) float64 {
	w := 2 * math.Pi * freq / rate
	coeff := 2 * math.Cos(w)
	var s1, s2 float64
	for _, x := range samples {
		s0 := float64(x) + coeff*s1 - s2
		s2 = s1
		s1 = s0
	}
	return s1*s1 + s2*s2 - coeff*s1*s2
}

// energy is the sum of squares of a block.
func energy(samples []int16) float64 {
	var e float64
	for _, x := range samples {
		v := float64(x)
		e += v * v
	}
	return e
}

// toneShare returns how much of the block's energy lies in one frequency, as
// a number from 0 to about 1. A pure sine at that frequency gives 1, a sine
// at a frequency that is a whole number of bins away gives 0, and two equal
// sines give 0.5 each.
func toneShare(samples []int16, rate, freq float64) float64 {
	e := energy(samples)
	if e == 0 || len(samples) == 0 {
		return 0
	}
	return 2 * goertzelPower(samples, rate, freq) / (float64(len(samples)) * e)
}

// rms is the root mean square level of a block.
func rms(samples []int16) float64 {
	if len(samples) == 0 {
		return 0
	}
	return math.Sqrt(energy(samples) / float64(len(samples)))
}
