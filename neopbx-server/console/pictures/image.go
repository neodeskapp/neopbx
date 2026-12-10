// Package pictures keeps people's profile pictures. A picture comes from
// the person's own upload, from an admin, from the sign-in provider's
// picture claim or from the photo of the directory entry. The server never
// keeps or hands on what it was given: Make decodes the image (JPEG, PNG,
// WebP or the first frame of a GIF; never SVG), turns it upright, cuts the
// middle square and encodes it again in two sizes, so metadata and
// anything else hidden in the file is gone. Viewers load the server's copy
// only, under an address that names its version (docs/accounts.md).
package pictures

import (
	"bytes"
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"image"
	"image/color"
	_ "image/gif" // Decode reads the first frame of a GIF
	"image/jpeg"
	"image/png"

	"golang.org/x/image/draw"
	_ "golang.org/x/image/webp" // Decode reads WebP
)

// The sides of the stored squares, in pixels.
const (
	SmallSide = 96
	LargeSide = 512
)

// Limits of a picture the server takes.
const (
	// MaxUploadBytes is the largest upload.
	MaxUploadBytes = 8 << 20
	// MaxFetchBytes is the largest picture fetched from a provider or
	// read from the directory.
	MaxFetchBytes = 2 << 20
	// MaxSide and MaxPixels bound the decoded image, so a small file
	// cannot unpack into a huge one.
	MaxSide   = 10000
	MaxPixels = 40_000_000
)

// The refusals of a picture. Each is the end of a language key
// (api_errors.avatar_<reason>).
var (
	ErrType     = errors.New("type")      // not JPEG, PNG, WebP or GIF (SVG among them)
	ErrBroken   = errors.New("broken")    // the bytes do not decode
	ErrSize     = errors.New("size")      // a side over MaxSide, too many pixels, or none
	ErrTooLarge = errors.New("too_large") // more bytes than the limit
)

// Picture is a picture as the server stores it.
type Picture struct {
	// ContentType is image/jpeg, or image/png for a picture with
	// transparent parts.
	ContentType string
	Small       []byte
	Large       []byte
	// Version names the picture; it changes with the picture.
	Version string
}

// Kind names the type of the bytes: image/jpeg, image/png, image/gif,
// image/webp, or "" for anything else.
func Kind(b []byte) string {
	switch {
	case bytes.HasPrefix(b, []byte{0xff, 0xd8, 0xff}):
		return "image/jpeg"
	case bytes.HasPrefix(b, []byte("\x89PNG\r\n\x1a\n")):
		return "image/png"
	case bytes.HasPrefix(b, []byte("GIF87a")), bytes.HasPrefix(b, []byte("GIF89a")):
		return "image/gif"
	case len(b) >= 12 && string(b[:4]) == "RIFF" && string(b[8:12]) == "WEBP":
		return "image/webp"
	}
	return ""
}

// Make checks the bytes and makes the stored picture from them.
func Make(data []byte, limit int) (Picture, error) {
	if len(data) > limit {
		return Picture{}, ErrTooLarge
	}
	kind := Kind(data)
	if kind == "" {
		return Picture{}, ErrType
	}
	cfg, _, err := image.DecodeConfig(bytes.NewReader(data))
	if err != nil {
		return Picture{}, ErrBroken
	}
	if cfg.Width < 1 || cfg.Height < 1 || cfg.Width > MaxSide || cfg.Height > MaxSide || cfg.Width*cfg.Height > MaxPixels {
		return Picture{}, ErrSize
	}
	img, _, err := image.Decode(bytes.NewReader(data))
	if err != nil {
		return Picture{}, ErrBroken
	}
	if kind == "image/jpeg" {
		img = upright(img, orientation(data))
	}
	sq := square(img)
	small, large := scale(sq, SmallSide), scale(sq, LargeSide)
	p := Picture{ContentType: "image/jpeg"}
	if opaque(large) {
		if p.Small, err = encodeJPEG(small); err == nil {
			p.Large, err = encodeJPEG(large)
		}
	} else {
		p.ContentType = "image/png"
		if p.Small, err = encodePNG(small); err == nil {
			p.Large, err = encodePNG(large)
		}
	}
	if err != nil {
		return Picture{}, err
	}
	sum := sha256.New()
	sum.Write(p.Small)
	sum.Write(p.Large)
	p.Version = hex.EncodeToString(sum.Sum(nil))[:16]
	return p, nil
}

// square cuts the middle square out of an image.
func square(img image.Image) image.Image {
	b := img.Bounds()
	side := min(b.Dx(), b.Dy())
	x, y := b.Min.X+(b.Dx()-side)/2, b.Min.Y+(b.Dy()-side)/2
	out := image.NewNRGBA(image.Rect(0, 0, side, side))
	draw.Draw(out, out.Bounds(), img, image.Pt(x, y), draw.Src)
	return out
}

// scale draws a square at side pixels, or at its own size when it is
// smaller: a small picture is not blown up.
func scale(sq image.Image, side int) *image.NRGBA {
	side = min(side, sq.Bounds().Dx())
	out := image.NewNRGBA(image.Rect(0, 0, side, side))
	draw.CatmullRom.Scale(out, out.Bounds(), sq, sq.Bounds(), draw.Src, nil)
	return out
}

func opaque(img *image.NRGBA) bool {
	for i := 3; i < len(img.Pix); i += 4 {
		if img.Pix[i] != 0xff {
			return false
		}
	}
	return true
}

func encodeJPEG(img image.Image) ([]byte, error) {
	var buf bytes.Buffer
	err := jpeg.Encode(&buf, img, &jpeg.Options{Quality: 85})
	return buf.Bytes(), err
}

func encodePNG(img image.Image) ([]byte, error) {
	var buf bytes.Buffer
	err := (&png.Encoder{CompressionLevel: png.BestCompression}).Encode(&buf, img)
	return buf.Bytes(), err
}

// upright turns a decoded JPEG the way its EXIF orientation (1 to 8) says,
// since the tag is gone once the picture is encoded again.
func upright(img image.Image, o int) image.Image {
	if o < 2 || o > 8 {
		return img
	}
	b := img.Bounds()
	w, h := b.Dx(), b.Dy()
	ow, oh := w, h
	if o >= 5 {
		ow, oh = h, w
	}
	out := image.NewNRGBA(image.Rect(0, 0, ow, oh))
	for y := 0; y < h; y++ {
		for x := 0; x < w; x++ {
			var nx, ny int
			switch o {
			case 2:
				nx, ny = w-1-x, y
			case 3:
				nx, ny = w-1-x, h-1-y
			case 4:
				nx, ny = x, h-1-y
			case 5:
				nx, ny = y, x
			case 6:
				nx, ny = h-1-y, x
			case 7:
				nx, ny = h-1-y, w-1-x
			case 8:
				nx, ny = y, w-1-x
			}
			out.Set(nx, ny, color.NRGBAModel.Convert(img.At(b.Min.X+x, b.Min.Y+y)))
		}
	}
	return out
}

// orientation reads the EXIF orientation of a JPEG, 1 when it has none.
func orientation(data []byte) int {
	i := 2
	for i+4 <= len(data) {
		if data[i] != 0xff {
			return 1
		}
		marker := data[i+1]
		if marker == 0xda || marker == 0xd9 {
			return 1
		}
		n := int(data[i+2])<<8 | int(data[i+3])
		if n < 2 || i+2+n > len(data) {
			return 1
		}
		seg := data[i+4 : i+2+n]
		if marker == 0xe1 && len(seg) > 14 && string(seg[:6]) == "Exif\x00\x00" {
			return exifOrientation(seg[6:])
		}
		i += 2 + n
	}
	return 1
}

func exifOrientation(t []byte) int {
	if len(t) < 8 {
		return 1
	}
	var u16 func([]byte) int
	var u32 func([]byte) int
	switch string(t[:2]) {
	case "II":
		u16 = func(b []byte) int { return int(b[0]) | int(b[1])<<8 }
		u32 = func(b []byte) int { return int(b[0]) | int(b[1])<<8 | int(b[2])<<16 | int(b[3])<<24 }
	case "MM":
		u16 = func(b []byte) int { return int(b[1]) | int(b[0])<<8 }
		u32 = func(b []byte) int { return int(b[3]) | int(b[2])<<8 | int(b[1])<<16 | int(b[0])<<24 }
	default:
		return 1
	}
	off := u32(t[4:8])
	if off < 8 || off+2 > len(t) {
		return 1
	}
	n := u16(t[off:])
	for k := 0; k < n; k++ {
		e := off + 2 + 12*k
		if e+12 > len(t) {
			return 1
		}
		if u16(t[e:]) == 0x0112 {
			return u16(t[e+8:])
		}
	}
	return 1
}
