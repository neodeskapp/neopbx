package phonefarm

import (
	"fmt"
	"math"
)

// Tones is the fixed table of test tones in Hz. The farm gives the n-th
// phone it creates Tones[n % len(Tones)], so a test with up to eight phones
// can tell every phone apart by the tone it hears.
//
// The frequencies are chosen so that:
//   - each is a multiple of 50 Hz, so it fills a whole number of cycles in a
//     20 ms block at 8 kHz and the Goertzel filters of two table tones do not
//     see each other;
//   - they lie between 1500 and 3000 Hz, inside the G.711 band;
//   - they keep at least 60 Hz from the DTMF frequencies, the call progress
//     tones of Germany and North America (350, 425, 440, 480, 620 Hz), the
//     special information tones (950, 1400, 1800 Hz), the 1004 Hz test tone,
//     the fax tones (1100, 2100 Hz) and 2600 Hz;
//   - their second and third harmonics, folded at 4 kHz, keep 60 Hz from
//     every other table tone and from the DTMF frequencies.
//
// TestToneTable checks these rules.
var Tones = []float64{1550, 1700, 1900, 2000, 2200, 2500, 2700, 2800}

// dtmfLow and dtmfHigh are the DTMF row and column frequencies.
var (
	dtmfLow  = [4]float64{697, 770, 852, 941}
	dtmfHigh = [4]float64{1209, 1336, 1477, 1633}
)

// dtmfDigits maps a DTMF key to its row and column.
var dtmfKeys = [4][4]rune{
	{'1', '2', '3', 'A'},
	{'4', '5', '6', 'B'},
	{'7', '8', '9', 'C'},
	{'*', '0', '#', 'D'},
}

// dtmfFrequencies returns the row and column frequency of a DTMF key.
func dtmfFrequencies(key rune) (low, high float64, err error) {
	for r, row := range dtmfKeys {
		for c, k := range row {
			if k == key {
				return dtmfLow[r], dtmfHigh[c], nil
			}
		}
	}
	return 0, 0, fmt.Errorf("phonefarm: %q is not a DTMF key", key)
}

// dtmfEventCode is the RFC 4733 event code of a DTMF key.
func dtmfEventCode(key rune) (uint8, error) {
	switch {
	case key >= '0' && key <= '9':
		return uint8(key - '0'), nil
	case key == '*':
		return 10, nil
	case key == '#':
		return 11, nil
	case key >= 'A' && key <= 'D':
		return uint8(12 + key - 'A'), nil
	}
	return 0, fmt.Errorf("phonefarm: %q is not a DTMF key", key)
}

// dtmfEventKey is the DTMF key of an RFC 4733 event code, or 0.
func dtmfEventKey(code uint8) rune {
	switch {
	case code <= 9:
		return rune('0' + code)
	case code == 10:
		return '*'
	case code == 11:
		return '#'
	case code <= 15:
		return rune('A' + code - 12)
	}
	return 0
}

// oscillator makes a continuous sine tone, block by block, without phase
// jumps between blocks.
type oscillator struct {
	rate  float64
	phase float64
}

// toneAmplitude is the peak level of the test tones, about -12 dBFS.
const toneAmplitude = 8000

// fill writes the next len(out) samples of the sum of the given frequencies.
// Each frequency gets toneAmplitude divided by the number of frequencies, so
// two DTMF tones together do not clip. A zero-length list writes silence.
func (o *oscillator) fill(out []int16, freqs ...float64) {
	if len(freqs) == 0 {
		for i := range out {
			out[i] = 0
		}
		o.phase += float64(len(out))
		return
	}
	amp := toneAmplitude / float64(len(freqs))
	for i := range out {
		t := (o.phase + float64(i)) / o.rate
		var v float64
		for _, f := range freqs {
			v += amp * math.Sin(2*math.Pi*f*t)
		}
		out[i] = int16(math.Round(v))
	}
	o.phase += float64(len(out))
	// Keep the sample counter small so float precision does not drift.
	// One second holds a whole number of cycles of every table tone and of
	// every frequency that is a whole number of Hz.
	if o.phase >= o.rate*60 {
		o.phase -= o.rate * 60
	}
}
