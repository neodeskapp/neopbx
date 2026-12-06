package ccitt

import "fmt"

// EncodeMH codes a page in T.4 one-dimensional coding with an EOL before
// every row, the form fax software reads most widely (TIFF compression 3,
// T4Options 0, FillOrder 1). rows holds height rows of (width+7)/8 bytes,
// the leftmost pixel in the highest bit, 1 is black.
func EncodeMH(rows []byte, width, height int) ([]byte, error) {
	stride := (width + 7) / 8
	if width < 1 || width > MaxWidth || height < 1 || height > MaxRows || len(rows) < stride*height {
		return nil, fmt.Errorf("ccitt: %d by %d pixels in %d bytes cannot be coded", width, height, len(rows))
	}
	w := &bitWriter{}
	for y := 0; y < height; y++ {
		row := rows[y*stride : (y+1)*stride]
		w.write("000000000001")
		black := false
		for x := 0; x < width; {
			n := 0
			for x+n < width && pixel(row, x+n) == black {
				n++
			}
			w.run(n, black)
			x += n
			black = !black
		}
	}
	return w.bytes(), nil
}

func pixel(row []byte, x int) bool { return row[x>>3]&(0x80>>uint(x&7)) != 0 }

type bitWriter struct {
	out  []byte
	cur  byte
	used uint
}

func (w *bitWriter) write(bits string) {
	for _, b := range bits {
		w.cur <<= 1
		if b == '1' {
			w.cur |= 1
		}
		w.used++
		if w.used == 8 {
			w.out = append(w.out, w.cur)
			w.cur, w.used = 0, 0
		}
	}
}

// run writes a run length of a colour: make-up codes, then the
// terminating code.
func (w *bitWriter) run(n int, black bool) {
	list := whiteCodes
	if black {
		list = blackCodes
	}
	for n > 2560 {
		w.write(codeFor(extendedMakeup, 2560))
		n -= 2560
	}
	if n >= 64 {
		m := n / 64 * 64
		if m >= 1792 {
			w.write(codeFor(extendedMakeup, m))
		} else {
			w.write(codeFor(list, m))
		}
		n -= m
	}
	w.write(codeFor(list, n))
}

func (w *bitWriter) bytes() []byte {
	out := w.out
	if w.used > 0 {
		out = append(out, w.cur<<(8-w.used))
	}
	return out
}
