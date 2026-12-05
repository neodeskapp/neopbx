package audio

import (
	"bytes"
	"encoding/binary"
	"fmt"
	"math"
	"time"
)

// WAV format tags this package reads.
const (
	wavPCM        = 1
	wavFloat      = 3
	wavALaw       = 6
	wavULaw       = 7
	wavExtensible = 0xFFFE
)

// IsWAV reports whether data starts like a RIFF WAVE file.
func IsWAV(data []byte) bool {
	return len(data) >= 12 && string(data[0:4]) == "RIFF" && string(data[8:12]) == "WAVE"
}

// ReadWAV reads a WAV file: PCM with 8, 16, 24 or 32 bits, 32 or 64 bit
// floats, mu-law or A-law, at any sample rate from 8 to 192 kHz, with any
// number of channels (they are mixed to mono). maxDuration limits how long
// the audio may play; zero means no limit.
func ReadWAV(data []byte, maxDuration time.Duration) (Signal, error) {
	if !IsWAV(data) {
		return Signal{}, ErrFormat
	}
	var (
		format, channels, bits, align int
		rate                          int
		samples                       []byte
		haveFmt, haveData             bool
	)
	for p := 12; p+8 <= len(data); {
		id := string(data[p : p+4])
		size := int(binary.LittleEndian.Uint32(data[p+4 : p+8]))
		body := data[p+8:]
		if size > len(body) {
			// A truncated last chunk: some writers put a wrong size on a
			// data chunk they streamed. Take what is there.
			if id != "data" {
				return Signal{}, fmt.Errorf("%w: chunk %q is cut off", ErrFormat, id)
			}
			size = len(body)
		}
		body = body[:size]
		switch id {
		case "fmt ":
			if size < 16 {
				return Signal{}, fmt.Errorf("%w: short fmt chunk", ErrFormat)
			}
			format = int(binary.LittleEndian.Uint16(body[0:2]))
			channels = int(binary.LittleEndian.Uint16(body[2:4]))
			rate = int(binary.LittleEndian.Uint32(body[4:8]))
			align = int(binary.LittleEndian.Uint16(body[12:14]))
			bits = int(binary.LittleEndian.Uint16(body[14:16]))
			if format == wavExtensible {
				if size < 40 {
					return Signal{}, fmt.Errorf("%w: short extensible fmt chunk", ErrFormat)
				}
				// The sub-format GUID starts with the format tag
				format = int(binary.LittleEndian.Uint16(body[24:26]))
			}
			haveFmt = true
		case "data":
			samples = body
			haveData = true
		}
		p += 8 + size + size%2
	}
	if !haveFmt || !haveData {
		return Signal{}, fmt.Errorf("%w: no fmt or data chunk", ErrFormat)
	}
	if channels < 1 || channels > 8 || rate < 8000 || rate > 192000 {
		return Signal{}, fmt.Errorf("%w: %d channels at %d Hz", ErrFormat, channels, rate)
	}
	var decode func(b []byte) float64
	width := 0
	switch {
	case format == wavPCM && bits == 8:
		width, decode = 1, func(b []byte) float64 { return (float64(b[0]) - 128) / 128 }
	case format == wavPCM && bits == 16:
		width, decode = 2, func(b []byte) float64 { return float64(int16(binary.LittleEndian.Uint16(b))) / 32768 }
	case format == wavPCM && bits == 24:
		width, decode = 3, func(b []byte) float64 {
			v := int32(uint32(b[0])<<8|uint32(b[1])<<16|uint32(b[2])<<24) >> 8
			return float64(v) / 8388608
		}
	case format == wavPCM && bits == 32:
		width, decode = 4, func(b []byte) float64 { return float64(int32(binary.LittleEndian.Uint32(b))) / 2147483648 }
	case format == wavFloat && bits == 32:
		width, decode = 4, func(b []byte) float64 { return float64(math.Float32frombits(binary.LittleEndian.Uint32(b))) }
	case format == wavFloat && bits == 64:
		width, decode = 8, func(b []byte) float64 { return math.Float64frombits(binary.LittleEndian.Uint64(b)) }
	case format == wavULaw && bits == 8:
		width, decode = 1, func(b []byte) float64 { return float64(ULawLinear(b[0])) / 32768 }
	case format == wavALaw && bits == 8:
		width, decode = 1, func(b []byte) float64 { return float64(ALawLinear(b[0])) / 32768 }
	default:
		return Signal{}, fmt.Errorf("%w: format %d with %d bits", ErrFormat, format, bits)
	}
	frame := width * channels
	if align != 0 && align != frame {
		return Signal{}, fmt.Errorf("%w: block align %d for %d channels of %d bits", ErrFormat, align, channels, bits)
	}
	n := len(samples) / frame
	if n == 0 {
		return Signal{}, ErrEmpty
	}
	if maxDuration > 0 && time.Duration(int64(n)*int64(time.Second)/int64(rate)) > maxDuration {
		return Signal{}, ErrTooLong
	}
	out := make([]float64, n)
	for i := range n {
		sum := 0.0
		for c := range channels {
			o := i*frame + c*width
			v := decode(samples[o : o+width])
			if math.IsNaN(v) || math.IsInf(v, 0) {
				v = 0
			}
			sum += v
		}
		out[i] = sum / float64(channels)
	}
	return Signal{Rate: rate, Samples: out}, nil
}

// WAV writes the signal as a mono 16-bit PCM WAV file.
func WAV(s Signal) []byte {
	pcm := Int16(s.Samples)
	return WAVFromPCM(s.Rate, pcm)
}

// WAVFromPCM writes 16-bit mono samples at rate as a WAV file.
func WAVFromPCM(rate int, pcm []int16) []byte {
	var b bytes.Buffer
	size := len(pcm) * 2
	b.Grow(44 + size)
	b.WriteString("RIFF")
	_ = binary.Write(&b, binary.LittleEndian, uint32(36+size))
	b.WriteString("WAVEfmt ")
	_ = binary.Write(&b, binary.LittleEndian, uint32(16))
	_ = binary.Write(&b, binary.LittleEndian, uint16(wavPCM))
	_ = binary.Write(&b, binary.LittleEndian, uint16(1))
	_ = binary.Write(&b, binary.LittleEndian, uint32(rate))
	_ = binary.Write(&b, binary.LittleEndian, uint32(rate*2))
	_ = binary.Write(&b, binary.LittleEndian, uint16(2))
	_ = binary.Write(&b, binary.LittleEndian, uint16(16))
	b.WriteString("data")
	_ = binary.Write(&b, binary.LittleEndian, uint32(size))
	_ = binary.Write(&b, binary.LittleEndian, pcm)
	return b.Bytes()
}

// SLN is 16-bit signed linear audio as Asterisk's .sln, .sln16 and other
// .slnN files hold it: little-endian samples without a header.
func SLN(pcm []int16) []byte {
	out := make([]byte, 2*len(pcm))
	for i, v := range pcm {
		binary.LittleEndian.PutUint16(out[2*i:], uint16(v))
	}
	return out
}

// ReadSLN reads .slnN bytes back into samples.
func ReadSLN(data []byte) []int16 {
	out := make([]int16, len(data)/2)
	for i := range out {
		out[i] = int16(binary.LittleEndian.Uint16(data[2*i:]))
	}
	return out
}
