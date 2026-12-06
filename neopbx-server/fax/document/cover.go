package document

import (
	"image"
	"image/draw"
	"strings"
	"sync"

	"golang.org/x/image/font"
	"golang.org/x/image/font/gofont/gobold"
	"golang.org/x/image/font/gofont/goregular"
	"golang.org/x/image/font/opentype"
	"golang.org/x/image/math/fixed"
)

// coverDPI is the square resolution the cover is drawn at before it is
// fitted to the fax's resolution.
const coverDPI = 204

var (
	fontsOnce             sync.Once
	regularFont, boldFont *opentype.Font
	fontErr               error
)

func fonts() (*opentype.Font, *opentype.Font, error) {
	fontsOnce.Do(func() {
		if regularFont, fontErr = opentype.Parse(goregular.TTF); fontErr != nil {
			return
		}
		boldFont, fontErr = opentype.Parse(gobold.TTF)
	})
	return regularFont, boldFont, fontErr
}

// Cover draws a cover page from text: the first line large and bold as the
// title, every other line in the body size, long lines wrapped and lines
// that do not fit the page left out. It uses the Go fonts, which cover
// Latin, Greek and Cyrillic.
func Cover(text string, yres float64) (*Page, error) {
	regular, bold, err := fonts()
	if err != nil {
		return nil, err
	}
	title, err := opentype.NewFace(bold, &opentype.FaceOptions{Size: 26, DPI: coverDPI, Hinting: font.HintingFull})
	if err != nil {
		return nil, err
	}
	defer title.Close()
	body, err := opentype.NewFace(regular, &opentype.FaceOptions{Size: 12, DPI: coverDPI, Hinting: font.HintingFull})
	if err != nil {
		return nil, err
	}
	defer body.Close()

	width := FaxWidth
	height := A4Rows(coverDPI)
	canvas := image.NewGray(image.Rect(0, 0, width, height))
	draw.Draw(canvas, canvas.Bounds(), image.White, image.Point{}, draw.Src)
	margin := coverDPI * 3 / 4
	maxWidth := fixed.I(width - 2*margin)
	y := margin
	lines := strings.Split(strings.ReplaceAll(text, "\r\n", "\n"), "\n")
	first := true
	for _, line := range lines {
		face := body
		if first && strings.TrimSpace(line) != "" {
			face = title
		}
		lineHeight := face.Metrics().Height.Ceil() * 5 / 4
		if strings.TrimSpace(line) == "" {
			if !first {
				y += lineHeight / 2
			}
			continue
		}
		for _, part := range wrap(face, line, maxWidth) {
			if y+lineHeight > height-margin {
				return Fit(&Gray{Width: width, Height: height, Pix: canvas.Pix}, coverDPI, yres, 1, false), nil
			}
			d := font.Drawer{Dst: canvas, Src: image.Black, Face: face, Dot: fixed.P(margin, y+face.Metrics().Ascent.Ceil())}
			d.DrawString(part)
			y += lineHeight
		}
		if first {
			y += lineHeight / 2
			first = false
		}
	}
	return Fit(&Gray{Width: width, Height: height, Pix: canvas.Pix}, coverDPI, yres, 1, false), nil
}

// wrap breaks a line at spaces so each part fits max; a word longer than
// max is broken where it no longer fits.
func wrap(face font.Face, line string, max fixed.Int26_6) []string {
	var out []string
	cur := ""
	for _, word := range strings.Fields(line) {
		try := word
		if cur != "" {
			try = cur + " " + word
		}
		if font.MeasureString(face, try) <= max {
			cur = try
			continue
		}
		if cur != "" {
			out = append(out, cur)
		}
		cur = ""
		for _, r := range word {
			if font.MeasureString(face, cur+string(r)) > max && cur != "" {
				out = append(out, cur)
				cur = ""
			}
			cur += string(r)
		}
	}
	if cur != "" {
		out = append(out, cur)
	}
	return out
}
