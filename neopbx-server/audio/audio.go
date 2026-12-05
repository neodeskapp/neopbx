// Package audio turns sound into the files Asterisk plays: it reads WAV
// and MP3, measures loudness as EBU R128 does, normalises it, trims
// silence, changes the sample rate and writes G.711 (mu-law and A-law),
// G.722 and signed linear audio. Everything is plain Go, so the server
// converts an admin's upload without an outside tool, and the sound pack
// build gives the same bytes for the same input on the same CPU
// architecture.
//
// A Signal is mono audio as float64 samples in [-1, 1].
package audio

import (
	"errors"
	"math"
	"time"
)

// Signal is mono audio.
type Signal struct {
	// Rate is the sample rate in Hz.
	Rate int
	// Samples are in [-1, 1]; values outside are clipped when written.
	Samples []float64
}

// Duration is how long the signal plays.
func (s Signal) Duration() time.Duration {
	if s.Rate <= 0 {
		return 0
	}
	return time.Duration(int64(len(s.Samples)) * int64(time.Second) / int64(s.Rate))
}

// DurationMS is the duration in whole milliseconds, rounded.
func (s Signal) DurationMS() int64 {
	if s.Rate <= 0 {
		return 0
	}
	return (int64(len(s.Samples))*1000 + int64(s.Rate)/2) / int64(s.Rate)
}

// Peak is the largest absolute sample.
func (s Signal) Peak() float64 {
	p := 0.0
	for _, v := range s.Samples {
		p = max(p, math.Abs(v))
	}
	return p
}

// Gain multiplies every sample by the gain in dB and returns a new signal.
func (s Signal) Gain(db float64) Signal {
	g := math.Pow(10, db/20)
	out := make([]float64, len(s.Samples))
	for i, v := range s.Samples {
		out[i] = v * g
	}
	return Signal{Rate: s.Rate, Samples: out}
}

// ErrFormat says the input is not audio this package reads.
var ErrFormat = errors.New("audio: unknown or unsupported format")

// ErrTooLong says the input plays longer than the limit the caller set.
var ErrTooLong = errors.New("audio: longer than the limit")

// ErrEmpty says the input holds no samples.
var ErrEmpty = errors.New("audio: no samples")

// Int16 turns samples into 16-bit integers, rounded to the nearest value
// and clipped at full scale.
func Int16(samples []float64) []int16 {
	out := make([]int16, len(samples))
	for i, v := range samples {
		x := math.Round(v * 32767)
		if x > 32767 {
			x = 32767
		} else if x < -32768 {
			x = -32768
		}
		out[i] = int16(x)
	}
	return out
}

// Float turns 16-bit integers into samples.
func Float(pcm []int16) []float64 {
	out := make([]float64, len(pcm))
	for i, v := range pcm {
		out[i] = float64(v) / 32768
	}
	return out
}

// DB is a level in dB of full scale: 20*log10(v). Zero gives -Inf.
func DB(v float64) float64 {
	if v <= 0 {
		return math.Inf(-1)
	}
	return 20 * math.Log10(v)
}
