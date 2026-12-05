package sandbox

import (
	"bytes"
	"encoding/binary"
	"math"
	"time"
)

// ToneWAV returns a WAV file (8 kHz, 16 bit, mono) that plays the sum of
// sine tones at the given frequencies for d, at about -12 dBFS in total.
// Asterisk's music on hold loops such a file for as long as a call needs a
// tone. Frequencies that are multiples of 1/d Hz fill whole cycles, so the
// loop has no click.
func ToneWAV(freqs []float64, d time.Duration) []byte {
	const rate = 8000
	n := int(d.Seconds() * rate)
	amp := 0.25 * math.MaxInt16
	if len(freqs) > 1 {
		amp /= float64(len(freqs))
	}
	samples := make([]int16, n)
	for i := range samples {
		var v float64
		for _, f := range freqs {
			v += math.Sin(2 * math.Pi * f * float64(i) / rate)
		}
		samples[i] = int16(math.Round(amp * v))
	}
	var b bytes.Buffer
	le := func(v any) { _ = binary.Write(&b, binary.LittleEndian, v) }
	b.WriteString("RIFF")
	le(uint32(36 + 2*n))
	b.WriteString("WAVEfmt ")
	le(uint32(16))
	le(uint16(1)) // PCM
	le(uint16(1)) // mono
	le(uint32(rate))
	le(uint32(rate * 2))
	le(uint16(2))
	le(uint16(16))
	b.WriteString("data")
	le(uint32(2 * n))
	le(samples)
	return b.Bytes()
}
