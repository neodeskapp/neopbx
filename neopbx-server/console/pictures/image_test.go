package pictures

import (
	"bytes"
	"encoding/binary"
	"errors"
	"image"
	"image/color"
	"image/gif"
	"image/jpeg"
	"image/png"
	"testing"
)

// field is a picture of colour fields: the left half a, the right half b.
func field(w, h int, a, b color.Color) *image.NRGBA {
	img := image.NewNRGBA(image.Rect(0, 0, w, h))
	for y := 0; y < h; y++ {
		for x := 0; x < w; x++ {
			if x < w/2 {
				img.Set(x, y, a)
			} else {
				img.Set(x, y, b)
			}
		}
	}
	return img
}

var (
	red  = color.NRGBA{R: 220, A: 255}
	blue = color.NRGBA{B: 220, A: 255}
)

func pngOf(t *testing.T, img image.Image) []byte {
	t.Helper()
	var buf bytes.Buffer
	if err := png.Encode(&buf, img); err != nil {
		t.Fatal(err)
	}
	return buf.Bytes()
}

// exifSegment is an APP1 segment with an orientation, a GPS block with a
// latitude and a camera owner's name: what a phone writes into a photo.
func exifSegment(orientation uint16) []byte {
	le := binary.LittleEndian
	var t bytes.Buffer
	t.WriteString("II*\x00")
	_ = binary.Write(&t, le, uint32(8))
	// IFD0: orientation, the GPS IFD's offset, the owner's name
	_ = binary.Write(&t, le, uint16(3))
	entry := func(tag, typ uint16, count, value uint32) {
		_ = binary.Write(&t, le, tag)
		_ = binary.Write(&t, le, typ)
		_ = binary.Write(&t, le, count)
		_ = binary.Write(&t, le, value)
	}
	ifd0End := uint32(8 + 2 + 3*12 + 4)
	entry(0x0112, 3, 1, uint32(orientation))
	entry(0x8825, 4, 1, ifd0End)
	owner := "Owner FERNHILL-SECRET-NAME\x00"
	gpsLen := uint32(2 + 12 + 4)
	entry(0xa430, 2, uint32(len(owner)), ifd0End+gpsLen)
	_ = binary.Write(&t, le, uint32(0))
	// GPS IFD: latitude ref "N", and a marker after it
	_ = binary.Write(&t, le, uint16(1))
	entry(0x0001, 2, 2, uint32('N'))
	_ = binary.Write(&t, le, uint32(0))
	t.WriteString(owner)
	t.WriteString("GPS-52.5163N-13.3777E")
	body := append([]byte("Exif\x00\x00"), t.Bytes()...)
	seg := []byte{0xff, 0xe1, 0, 0}
	binary.BigEndian.PutUint16(seg[2:], uint16(len(body)+2))
	return append(seg, body...)
}

// jpegWithExif encodes img and puts the EXIF segment and a comment after
// the start marker.
func jpegWithExif(t *testing.T, img image.Image, orientation uint16) []byte {
	t.Helper()
	var buf bytes.Buffer
	if err := jpeg.Encode(&buf, img, &jpeg.Options{Quality: 95}); err != nil {
		t.Fatal(err)
	}
	raw := buf.Bytes()
	com := []byte("HIDDEN-COMMENT-TEXT")
	seg := []byte{0xff, 0xfe, 0, 0}
	binary.BigEndian.PutUint16(seg[2:], uint16(len(com)+2))
	out := append([]byte{}, raw[:2]...)
	out = append(out, exifSegment(orientation)...)
	out = append(out, append(seg, com...)...)
	return append(out, raw[2:]...)
}

func decode(t *testing.T, b []byte) image.Image {
	t.Helper()
	img, _, err := image.Decode(bytes.NewReader(b))
	if err != nil {
		t.Fatal(err)
	}
	return img
}

// reddish reports a pixel that is mostly red.
func reddish(c color.Color) bool {
	r, _, b, _ := c.RGBA()
	return r > 2*b
}

func TestMakeDropsExifGPSAndCommentsOfAPhoto(t *testing.T) {
	in := jpegWithExif(t, field(200, 100, red, blue), 1)
	if orientation(in) != 1 || !bytes.Contains(in, []byte("GPS-52.5163N")) || !bytes.Contains(in, []byte("HIDDEN-COMMENT")) {
		t.Fatal("the test photo does not carry its metadata")
	}
	p, err := Make(in, MaxUploadBytes)
	if err != nil {
		t.Fatal(err)
	}
	for _, out := range [][]byte{p.Small, p.Large} {
		for _, secret := range []string{"Exif", "GPS-52.5163N", "FERNHILL-SECRET-NAME", "HIDDEN-COMMENT"} {
			if bytes.Contains(out, []byte(secret)) {
				t.Errorf("the stored picture still holds %q", secret)
			}
		}
	}
	if p.ContentType != "image/jpeg" || p.Version == "" {
		t.Errorf("picture: %s %q", p.ContentType, p.Version)
	}
	small, large := decode(t, p.Small), decode(t, p.Large)
	if small.Bounds().Dx() != 96 || small.Bounds().Dy() != 96 || large.Bounds().Dx() != 100 || large.Bounds().Dy() != 100 {
		t.Errorf("sizes: %v %v (a 100 px square is not blown up to 512)", small.Bounds(), large.Bounds())
	}
	// The middle square of a red and blue field: red left, blue right
	if !reddish(large.At(5, 50)) || reddish(large.At(95, 50)) {
		t.Error("the middle square was not cut")
	}
}

func TestMakeTurnsAPhotoUprightByItsOrientation(t *testing.T) {
	// Orientation 6: the camera was turned; the left half belongs on top
	p, err := Make(jpegWithExif(t, field(200, 100, red, blue), 6), MaxUploadBytes)
	if err != nil {
		t.Fatal(err)
	}
	img := decode(t, p.Large)
	if !reddish(img.At(50, 5)) || reddish(img.At(50, 95)) || !reddish(img.At(95, 5)) {
		t.Error("the photo was not turned: red should be on top")
	}
}

func TestMakeKeepsTransparencyAsPNGAndOpaquePicturesAsJPEG(t *testing.T) {
	clear := field(600, 600, red, color.NRGBA{})
	p, err := Make(pngOf(t, clear), MaxUploadBytes)
	if err != nil || p.ContentType != "image/png" || Kind(p.Large) != "image/png" {
		t.Fatalf("transparent: %v %s", err, p.ContentType)
	}
	if b := decode(t, p.Large).Bounds(); b.Dx() != LargeSide {
		t.Errorf("large side %d", b.Dx())
	}
	p, err = Make(pngOf(t, field(600, 600, red, blue)), MaxUploadBytes)
	if err != nil || p.ContentType != "image/jpeg" || Kind(p.Small) != "image/jpeg" {
		t.Fatalf("opaque: %v %s", err, p.ContentType)
	}
}

func TestMakeTakesTheFirstFrameOfAGIF(t *testing.T) {
	pal := color.Palette{red, blue}
	frame := func(i uint8) *image.Paletted {
		img := image.NewPaletted(image.Rect(0, 0, 40, 40), pal)
		for k := range img.Pix {
			img.Pix[k] = i
		}
		return img
	}
	var buf bytes.Buffer
	if err := gif.EncodeAll(&buf, &gif.GIF{Image: []*image.Paletted{frame(0), frame(1)}, Delay: []int{10, 10}}); err != nil {
		t.Fatal(err)
	}
	p, err := Make(buf.Bytes(), MaxUploadBytes)
	if err != nil {
		t.Fatal(err)
	}
	if !reddish(decode(t, p.Large).At(20, 20)) {
		t.Error("not the first frame")
	}
}

func TestMakeRefusesSVGBrokenHugeAndOversizedPictures(t *testing.T) {
	ok := pngOf(t, field(20, 20, red, blue))
	broken := append(append([]byte{}, ok[:40]...), bytes.Repeat([]byte{0x42}, 200)...)
	wide := pngOf(t, image.NewNRGBA(image.Rect(0, 0, MaxSide+1, 1)))
	for _, c := range []struct {
		name  string
		data  []byte
		limit int
		want  error
	}{
		{"svg", []byte(`<svg xmlns="http://www.w3.org/2000/svg"><script>alert(1)</script></svg>`), MaxUploadBytes, ErrType},
		{"svg with an xml declaration", []byte(`<?xml version="1.0"?><svg xmlns="http://www.w3.org/2000/svg"/>`), MaxUploadBytes, ErrType},
		{"html", []byte(`<html><body>hi</body></html>`), MaxUploadBytes, ErrType},
		{"empty", nil, MaxUploadBytes, ErrType},
		{"broken png", broken, MaxUploadBytes, ErrBroken},
		{"too wide", wide, MaxUploadBytes, ErrSize},
		{"over the limit", ok, len(ok) - 1, ErrTooLarge},
	} {
		if _, err := Make(c.data, c.limit); !errors.Is(err, c.want) {
			t.Errorf("%s: %v, want %v", c.name, err, c.want)
		}
	}
	if _, err := Make(ok, len(ok)); err != nil {
		t.Errorf("a picture at the limit: %v", err)
	}
}
