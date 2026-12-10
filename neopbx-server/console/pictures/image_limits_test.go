package pictures

import (
	"bytes"
	"encoding/binary"
	"errors"
	"hash/crc32"
	"image"
	"testing"
	"time"
)

// bitw writes JPEG entropy-coded bits with 0xFF stuffing.
type bitw struct {
	out  bytes.Buffer
	acc  uint32
	nacc uint
}

func (b *bitw) put(v uint32, n uint) {
	for i := int(n) - 1; i >= 0; i-- {
		b.acc = b.acc<<1 | (v>>uint(i))&1
		b.nacc++
		if b.nacc == 8 {
			by := byte(b.acc)
			b.out.WriteByte(by)
			if by == 0xff {
				b.out.WriteByte(0)
			}
			b.acc, b.nacc = 0, 0
		}
	}
}

func (b *bitw) flush() {
	for b.nacc != 0 {
		b.put(1, 1)
	}
}

func seg(buf *bytes.Buffer, marker byte, body []byte) {
	buf.Write([]byte{0xff, marker, byte((len(body) + 2) >> 8), byte(len(body) + 2)})
	buf.Write(body)
}

// progressiveJPEG makes a grey progressive JPEG of w x h with one DC scan
// and n AC scans, each one long run of empty blocks: a few dozen bytes a
// scan, and a walk over every block for the decoder.
func progressiveJPEG(w, h, n int) []byte {
	var buf bytes.Buffer
	buf.Write([]byte{0xff, 0xd8})
	q := make([]byte, 65)
	for i := 1; i < 65; i++ {
		q[i] = 1
	}
	seg(&buf, 0xdb, q)
	seg(&buf, 0xc2, []byte{8, byte(h >> 8), byte(h), byte(w >> 8), byte(w), 1, 1, 0x11, 0})
	// DC table 0: one symbol (category 0), code "0"
	dht := []byte{0x00, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0x00}
	// AC table 0: one symbol 0xE0 (EOB run of 2^14 + 14 bits), code "0"
	dht = append(dht, 0x10, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0xe0)
	seg(&buf, 0xc4, dht)
	blocks := ((w + 7) / 8) * ((h + 7) / 8)
	// DC scan
	seg(&buf, 0xda, []byte{1, 1, 0x00, 0, 0, 0})
	var b bitw
	for i := 0; i < blocks; i++ {
		b.put(0, 1)
	}
	b.flush()
	buf.Write(b.out.Bytes())
	for s := 0; s < n; s++ {
		seg(&buf, 0xda, []byte{1, 1, 0x00, 1, 63, 0})
		var a bitw
		left := blocks
		for left > 0 {
			run := min(left, 32767)
			// The one symbol is a run of 16384 to 32767; the last may
			// run past the end, which the decoder allows
			run = max(run, 16384)
			a.put(0, 1)
			a.put(uint32(run-16384), 14)
			left -= run
		}
		a.flush()
		buf.Write(a.out.Bytes())
	}
	buf.Write([]byte{0xff, 0xd9})
	return buf.Bytes()
}

func TestMakeRefusesAProgressiveJPEGOfManyScans(t *testing.T) {
	few := progressiveJPEG(64, 64, 9)
	if _, err := Make(few, MaxUploadBytes); err != nil {
		t.Fatalf("a progressive JPEG of ten scans: %v", err)
	}
	many := progressiveJPEG(4000, 4000, 2000)
	start := time.Now()
	if _, err := Make(many, MaxUploadBytes); !errors.Is(err, ErrBroken) {
		t.Errorf("%d bytes of 2001 scans: %v, want %v", len(many), err, ErrBroken)
	}
	if d := time.Since(start); d > time.Second {
		t.Errorf("refused after %v: the scans were decoded", d)
	}
}

// pngHeader is the start of a PNG of w x h: enough for DecodeConfig.
func pngHeader(w, h int) []byte {
	ihdr := []byte("IHDR")
	ihdr = binary.BigEndian.AppendUint32(ihdr, uint32(w))
	ihdr = binary.BigEndian.AppendUint32(ihdr, uint32(h))
	ihdr = append(ihdr, 8, 0, 0, 0, 0)
	out := append([]byte("\x89PNG\r\n\x1a\n"), 0, 0, 0, 13)
	out = append(out, ihdr...)
	return binary.BigEndian.AppendUint32(out, crc32.ChecksumIEEE(ihdr))
}

func TestMakeRefusesMorePixelsThanTheLimitBeforeDecoding(t *testing.T) {
	side := 4900 // 24.01 million pixels, each side well under MaxSide
	if _, err := Make(pngHeader(side, side), MaxUploadBytes); !errors.Is(err, ErrSize) {
		t.Errorf("%d x %d: %v, want %v", side, side, err, ErrSize)
	}
	if _, err := Make(pngHeader(4000, 4000), MaxUploadBytes); !errors.Is(err, ErrBroken) {
		t.Errorf("4000 x 4000 without pixel data: %v, want it decoded and found %v", err, ErrBroken)
	}
}

func TestMakeDecodesOnlyAFewPicturesAtOnce(t *testing.T) {
	data := pngOf(t, field(20, 20, red, blue))
	for range cap(decoding) {
		decoding <- struct{}{}
	}
	done := make(chan error, 1)
	go func() {
		_, err := Make(data, MaxUploadBytes)
		done <- err
	}()
	select {
	case <-done:
		t.Fatal("a picture was decoded while every place was taken")
	case <-time.After(200 * time.Millisecond):
	}
	<-decoding
	if err := <-done; err != nil {
		t.Fatal(err)
	}
	for range cap(decoding) - 1 {
		<-decoding
	}
}

func TestMakeKeepsTheMiddleSquareOfATallPicture(t *testing.T) {
	// A tall picture: blue above and below, red in the middle square
	img := image.NewNRGBA(image.Rect(0, 0, 40, 120))
	for y := range 120 {
		for x := range 40 {
			if y >= 40 && y < 80 {
				img.Set(x, y, red)
			} else {
				img.Set(x, y, blue)
			}
		}
	}
	p, err := Make(pngOf(t, img), MaxUploadBytes)
	if err != nil {
		t.Fatal(err)
	}
	for _, b := range [][]byte{p.Small, p.Large} {
		got := decode(t, b)
		if s := got.Bounds(); s.Dx() != 40 || s.Dy() != 40 {
			t.Fatalf("size %v", s)
		}
		for _, pt := range []image.Point{{20, 2}, {20, 20}, {20, 37}} {
			if !reddish(got.At(pt.X, pt.Y)) {
				t.Errorf("%v is not from the middle square", pt)
			}
		}
	}
}
