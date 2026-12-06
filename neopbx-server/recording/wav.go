package recording

import (
	"bufio"
	"encoding/binary"
	"errors"
	"fmt"
	"io"
	"os"
)

// Asterisk writes its "wav" recordings as 16-bit PCM, 8 kHz, mono. A file
// of NeoPBX is the same with one channel per track: stereo with the two
// parties of a call, mono when the bridge was recorded mixed.

// ErrWAV is a file that is no 16-bit PCM WAV.
var ErrWAV = errors.New("recording: not a 16-bit PCM WAV file")

// wavInfo is what a WAV file's header says.
type wavInfo struct {
	Rate     int
	Channels int
	// DataOffset and DataBytes locate the samples.
	DataOffset int64
	DataBytes  int64
}

// readWAVHeader reads the chunks up to "data".
func readWAVHeader(r io.ReadSeeker) (wavInfo, error) {
	var info wavInfo
	var riff [12]byte
	if _, err := io.ReadFull(r, riff[:]); err != nil || string(riff[:4]) != "RIFF" || string(riff[8:]) != "WAVE" {
		return info, ErrWAV
	}
	pos := int64(12)
	haveFmt := false
	for {
		var ch [8]byte
		if _, err := io.ReadFull(r, ch[:]); err != nil {
			return info, ErrWAV
		}
		pos += 8
		size := int64(binary.LittleEndian.Uint32(ch[4:]))
		switch string(ch[:4]) {
		case "fmt ":
			if size < 16 {
				return info, ErrWAV
			}
			buf := make([]byte, size)
			if _, err := io.ReadFull(r, buf); err != nil {
				return info, ErrWAV
			}
			format := binary.LittleEndian.Uint16(buf[0:])
			info.Channels = int(binary.LittleEndian.Uint16(buf[2:]))
			info.Rate = int(binary.LittleEndian.Uint32(buf[4:]))
			bits := binary.LittleEndian.Uint16(buf[14:])
			if (format != 1 && format != 0xFFFE) || bits != 16 || info.Channels < 1 || info.Rate < 1 {
				return info, ErrWAV
			}
			haveFmt = true
			pos += size
		case "data":
			if !haveFmt {
				return info, ErrWAV
			}
			info.DataOffset = pos
			// Asterisk writes the size when the file is closed; a file of a
			// crashed recording keeps 0 or a wrong size, so the data runs
			// to the end of the file.
			end, err := r.Seek(0, io.SeekEnd)
			if err != nil {
				return info, err
			}
			info.DataBytes = end - pos
			if size > 0 && size < info.DataBytes {
				info.DataBytes = size
			}
			info.DataBytes -= info.DataBytes % int64(2*info.Channels)
			if _, err := r.Seek(pos, io.SeekStart); err != nil {
				return info, err
			}
			return info, nil
		default:
			if size%2 == 1 {
				size++
			}
			if _, err := r.Seek(size, io.SeekCurrent); err != nil {
				return info, ErrWAV
			}
			pos += size
		}
	}
}

// writeWAVHeader writes a 44-byte header of 16-bit PCM.
func writeWAVHeader(w io.Writer, rate, channels int, dataBytes int64) error {
	h := make([]byte, 44)
	copy(h, "RIFF")
	binary.LittleEndian.PutUint32(h[4:], uint32(36+dataBytes))
	copy(h[8:], "WAVEfmt ")
	binary.LittleEndian.PutUint32(h[16:], 16)
	binary.LittleEndian.PutUint16(h[20:], 1)
	binary.LittleEndian.PutUint16(h[22:], uint16(channels))
	binary.LittleEndian.PutUint32(h[24:], uint32(rate))
	binary.LittleEndian.PutUint32(h[28:], uint32(rate*channels*2))
	binary.LittleEndian.PutUint16(h[32:], uint16(channels*2))
	binary.LittleEndian.PutUint16(h[34:], 16)
	copy(h[36:], "data")
	binary.LittleEndian.PutUint32(h[40:], uint32(dataBytes))
	_, err := w.Write(h)
	return err
}

// track is one mono WAV file of a recording and when, after the start of
// the recording, its first sample was taken.
type track struct {
	Path     string
	OffsetMS int64
}

// mergeTracks writes one WAV file with a channel per track to out, each
// track shifted by its offset so the tracks line up in time, and returns
// the duration. The tracks must have the same rate. One track is copied
// as it is.
func mergeTracks(out io.Writer, tracks []track) (durationMS int64, channels int, err error) {
	if len(tracks) == 0 {
		return 0, 0, errors.New("recording: no tracks")
	}
	type src struct {
		r       *bufio.Reader
		f       *os.File
		lead    int64 // samples of silence before the track
		samples int64
	}
	srcs := make([]*src, len(tracks))
	defer func() {
		for _, s := range srcs {
			if s != nil {
				s.f.Close()
			}
		}
	}()
	rate := 0
	var total int64
	for i, t := range tracks {
		f, err := os.Open(t.Path)
		if err != nil {
			return 0, 0, err
		}
		srcs[i] = &src{f: f}
		info, err := readWAVHeader(f)
		if err != nil {
			return 0, 0, fmt.Errorf("track %d: %w", i, err)
		}
		if info.Channels != 1 {
			return 0, 0, fmt.Errorf("track %d: %d channels: %w", i, info.Channels, ErrWAV)
		}
		if rate == 0 {
			rate = info.Rate
		} else if info.Rate != rate {
			return 0, 0, fmt.Errorf("track %d: rate %d, not %d", i, info.Rate, rate)
		}
		srcs[i].r = bufio.NewReaderSize(io.LimitReader(f, info.DataBytes), 64<<10)
		srcs[i].samples = info.DataBytes / 2
		if t.OffsetMS > 0 {
			srcs[i].lead = t.OffsetMS * int64(info.Rate) / 1000
		}
		if n := srcs[i].lead + srcs[i].samples; n > total {
			total = n
		}
	}
	channels = len(tracks)
	if err := writeWAVHeader(out, rate, channels, total*2*int64(channels)); err != nil {
		return 0, 0, err
	}
	bw := bufio.NewWriterSize(out, 64<<10)
	frame := make([]byte, 2*channels)
	for n := int64(0); n < total; n++ {
		for c, s := range srcs {
			frame[2*c], frame[2*c+1] = 0, 0
			if n < s.lead || n >= s.lead+s.samples {
				continue
			}
			if _, err := io.ReadFull(s.r, frame[2*c:2*c+2]); err != nil {
				return 0, 0, err
			}
		}
		if _, err := bw.Write(frame); err != nil {
			return 0, 0, err
		}
	}
	if err := bw.Flush(); err != nil {
		return 0, 0, err
	}
	return total * 1000 / int64(rate), channels, nil
}
