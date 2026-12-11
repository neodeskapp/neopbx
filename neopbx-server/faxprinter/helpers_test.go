package faxprinter

import (
	"bytes"
	"encoding/binary"
	"math"
)

// testPage is a page drawn from a function: 0 black to 255 white.
type testPage struct {
	width, height, dpi int
	at                 func(x, y int) uint8
}

// framedPage has a black frame 1/6 inch inside its edges, a box at the
// top left and a bar whose length (index+1 sixths of an inch) tells the page.
func framedPage(wIn, hIn float64, dpi, index int) testPage {
	w, h := int(math.Round(wIn*float64(dpi))), int(math.Round(hIn*float64(dpi)))
	m := dpi / 6
	t := max(2, dpi/50)
	return testPage{w, h, dpi, func(x, y int) uint8 {
		frame := (x >= m && x < w-m && ((y >= m && y < m+t) || (y >= h-m-t && y < h-m))) ||
			(y >= m && y < h-m && ((x >= m && x < m+t) || (x >= w-m-t && x < w-m)))
		box := x >= 2*m && x < 3*m && y >= 2*m && y < 3*m
		bar := y >= 4*m && y < 5*m && x >= 2*m && x < 2*m+(index+1)*m
		if frame || box || bar {
			return 0
		}
		return 255
	}}
}

// codeLine codes one line with the run coding of PWG raster and URF.
func codeLine(line []byte, bpp int) []byte {
	var out []byte
	px := len(line) / bpp
	same := func(a, b int) bool { return bytes.Equal(line[a*bpp:a*bpp+bpp], line[b*bpp:b*bpp+bpp]) }
	for x := 0; x < px; {
		run := 1
		for x+run < px && run < 128 && same(x, x+run) {
			run++
		}
		if run > 1 {
			out = append(out, byte(run-1))
			out = append(out, line[x*bpp:x*bpp+bpp]...)
			x += run
			continue
		}
		lit := 1
		for x+lit < px && lit < 128 && !(x+lit+1 < px && same(x+lit, x+lit+1)) {
			lit++
		}
		out = append(out, byte(257-lit))
		out = append(out, line[x*bpp:(x+lit)*bpp]...)
		x += lit
	}
	return out
}

func codePage(lines [][]byte, bpp int) []byte {
	var out []byte
	for y := 0; y < len(lines); {
		rep := 1
		for y+rep < len(lines) && rep < 256 && bytes.Equal(lines[y], lines[y+rep]) {
			rep++
		}
		out = append(out, byte(rep-1))
		out = append(out, codeLine(lines[y], bpp)...)
		y += rep
	}
	return out
}

// pwgRaster makes a PWG raster document: kind sgray_8, black_1 or srgb_8.
func pwgRaster(pages []testPage, kind string) []byte {
	out := []byte("RaS2")
	be := binary.BigEndian
	for _, p := range pages {
		h := make([]byte, pwgHeader)
		copy(h, "PwgRaster")
		bits, bpp, space := 8, 8, csSW
		switch kind {
		case "black_1":
			bits, bpp, space = 1, 1, csK
		case "srgb_8":
			bpp, space = 24, csSRGB
		}
		stride := (p.width*bpp + 7) / 8
		for off, v := range map[int]int{276: p.dpi, 280: p.dpi, 372: p.width, 376: p.height, 384: bits, 388: bpp, 392: stride, 400: space} {
			be.PutUint32(h[off:], uint32(v))
		}
		lines := make([][]byte, p.height)
		for y := range lines {
			line := make([]byte, stride)
			for x := 0; x < p.width; x++ {
				v := p.at(x, y)
				switch kind {
				case "black_1":
					if v < 128 {
						line[x>>3] |= 0x80 >> uint(x&7)
					}
				case "srgb_8":
					line[3*x], line[3*x+1], line[3*x+2] = v, v, v
				default:
					line[x] = v
				}
			}
			lines[y] = line
		}
		out = append(out, h...)
		out = append(out, codePage(lines, max(1, bpp/8))...)
	}
	return out
}

// urf makes an Apple raster document in sGray, 8 bits.
func urf(pages []testPage) []byte {
	out := []byte("UNIRAST\x00\x00\x00\x00\x00")
	binary.BigEndian.PutUint32(out[8:], uint32(len(pages)))
	for _, p := range pages {
		h := make([]byte, 32)
		h[0] = 8
		binary.BigEndian.PutUint32(h[12:], uint32(p.width))
		binary.BigEndian.PutUint32(h[16:], uint32(p.height))
		binary.BigEndian.PutUint32(h[20:], uint32(p.dpi))
		lines := make([][]byte, p.height)
		for y := range lines {
			line := make([]byte, p.width)
			for x := range line {
				line[x] = p.at(x, y)
			}
			lines[y] = line
		}
		out = append(out, h...)
		out = append(out, codePage(lines, 1)...)
	}
	return out
}
