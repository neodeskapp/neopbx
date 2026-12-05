package audio

import "math"

// Resample changes the sample rate with a windowed sinc filter (Kaiser
// window, 24 zero crossings on each side). Going down, the filter cuts at
// 45 percent of the new rate, so nothing above the new Nyquist frequency
// folds back; going up it cuts at 45 percent of the old one.
//
// The output position of every sample is computed from integers, so long
// signals do not drift, and the filter is a table per phase when the two
// rates share a large divisor (8, 16, 22.05, 44.1 and 48 kHz all do).
func Resample(s Signal, rate int) Signal {
	if rate == s.Rate || len(s.Samples) == 0 {
		return Signal{Rate: rate, Samples: append([]float64(nil), s.Samples...)}
	}
	in, out := s.Rate, rate
	g := gcd(in, out)
	up, down := out/g, in/g                              // output sample n sits at input position n*down/up
	cutoff := 0.45 * float64(min(in, out)) / float64(in) // cycles per input sample
	const zeros = 24
	half := int(math.Ceil(zeros / (2 * cutoff)))
	n := int((int64(len(s.Samples))*int64(up) + int64(down) - 1) / int64(down))
	dst := make([]float64, n)

	var table [][]float64
	if up <= 4096 {
		table = make([][]float64, up)
		for p := range up {
			table[p] = kernel(float64(p)/float64(up), half, cutoff)
		}
	}
	src := s.Samples
	for i := range n {
		pos := int64(i) * int64(down)
		base := int(pos / int64(up))
		phase := int(pos % int64(up))
		var k []float64
		if table != nil {
			k = table[phase]
		} else {
			k = kernel(float64(phase)/float64(up), half, cutoff)
		}
		sum := 0.0
		for j, w := range k {
			idx := base - half + 1 + j
			if idx < 0 || idx >= len(src) {
				continue
			}
			sum += float64(w * src[idx])
		}
		dst[i] = sum
	}
	return Signal{Rate: rate, Samples: dst}
}

// kernel is the filter for an output sample that lies frac (0 <= frac < 1)
// after an input sample: 2*half taps for the input samples from
// base-half+1 to base+half.
func kernel(frac float64, half int, cutoff float64) []float64 {
	k := make([]float64, 2*half)
	const beta = 8.6
	norm := besselI0(beta)
	for j := range k {
		// distance in input samples from the tap to the output position
		x := float64(j-half+1) - frac
		w := 0.0
		if r := x / float64(half); r > -1 && r < 1 {
			w = besselI0(beta*math.Sqrt(1-r*r)) / norm
		}
		k[j] = 2 * cutoff * sinc(2*cutoff*x) * w
	}
	return k
}

func sinc(x float64) float64 {
	if x == 0 {
		return 1
	}
	return math.Sin(math.Pi*x) / (math.Pi * x)
}

// besselI0 is the modified Bessel function of the first kind, order zero,
// by its power series.
func besselI0(x float64) float64 {
	sum, term := 1.0, 1.0
	for k := 1; k < 50; k++ {
		term *= (x / (2 * float64(k))) * (x / (2 * float64(k)))
		sum += term
		if term < sum*1e-17 {
			break
		}
	}
	return sum
}

func gcd(a, b int) int {
	for b != 0 {
		a, b = b, a%b
	}
	return a
}
