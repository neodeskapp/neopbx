package document

import (
	"bytes"
	"compress/zlib"
	"fmt"
	"io"
	"strconv"
	"time"
	"unicode/utf16"
)

// PDF writes pages into a PDF one at a time, so a long fax never has more
// than one page in memory. Each page is a bilevel image compressed with
// Flate, on a page of the size its resolution gives.
type PDF struct {
	w       *countingWriter
	offsets []int64 // byte offset of each object, by number-1
	pages   []int   // object numbers of the pages
	err     error
}

type countingWriter struct {
	w io.Writer
	n int64
}

func (c *countingWriter) Write(p []byte) (int, error) {
	n, err := c.w.Write(p)
	c.n += int64(n)
	return n, err
}

// Objects 1 to 3 are the catalog, the page tree and the document
// information; they are written at Close, when the pages are known.
const firstPageObject = 4

// NewPDF starts a PDF on w.
func NewPDF(w io.Writer) *PDF {
	p := &PDF{w: &countingWriter{w: w}, offsets: make([]int64, firstPageObject-1)}
	p.printf("%%PDF-1.4\n%%\xe2\xe3\xcf\xd3\n")
	return p
}

func (p *PDF) printf(format string, args ...any) {
	if p.err != nil {
		return
	}
	_, p.err = fmt.Fprintf(p.w, format, args...)
}

func (p *PDF) begin(num int) {
	for len(p.offsets) < num {
		p.offsets = append(p.offsets, 0)
	}
	p.offsets[num-1] = p.w.n
	p.printf("%d 0 obj\n", num)
}

// AddPage adds a page.
func (p *PDF) AddPage(pg *Page) error {
	if p.err != nil {
		return p.err
	}
	var img bytes.Buffer
	zw, _ := zlib.NewWriterLevel(&img, zlib.BestSpeed)
	for y := 0; y < pg.Height; y++ {
		if _, err := zw.Write(pg.Row(y)); err != nil {
			return err
		}
	}
	if err := zw.Close(); err != nil {
		return err
	}
	widthPt := float64(pg.Width) / pg.XRes * 72
	heightPt := float64(pg.Height) / pg.YRes * 72
	content := fmt.Sprintf("q %s 0 0 %s 0 0 cm /Im0 Do Q\n", num(widthPt), num(heightPt))

	page := len(p.offsets) + 1
	contents, image := page+1, page+2
	p.begin(page)
	p.printf("<< /Type /Page /Parent 2 0 R /MediaBox [0 0 %s %s] /Resources << /XObject << /Im0 %d 0 R >> >> /Contents %d 0 R >>\nendobj\n",
		num(widthPt), num(heightPt), image, contents)
	p.begin(contents)
	p.printf("<< /Length %d >>\nstream\n%sendstream\nendobj\n", len(content), content)
	p.begin(image)
	// The bits are 1 for black; Decode [1 0] says so to the reader.
	p.printf("<< /Type /XObject /Subtype /Image /Width %d /Height %d /ColorSpace /DeviceGray /BitsPerComponent 1 /Decode [1 0] /Filter /FlateDecode /Length %d >>\nstream\n",
		pg.Width, pg.Height, img.Len())
	if p.err == nil {
		_, p.err = p.w.Write(img.Bytes())
	}
	p.printf("\nendstream\nendobj\n")
	p.pages = append(p.pages, page)
	return p.err
}

// Pages is the number of pages added.
func (p *PDF) Pages() int { return len(p.pages) }

// Close writes the page tree, the information, the cross-reference table
// and the trailer. A zero created leaves the creation date out.
func (p *PDF) Close(title string, created time.Time) error {
	if p.err != nil {
		return p.err
	}
	if len(p.pages) == 0 {
		return fmt.Errorf("document: a PDF needs a page")
	}
	p.begin(1)
	p.printf("<< /Type /Catalog /Pages 2 0 R >>\nendobj\n")
	p.begin(2)
	p.printf("<< /Type /Pages /Count %d /Kids [", len(p.pages))
	for _, n := range p.pages {
		p.printf(" %d 0 R", n)
	}
	p.printf(" ] >>\nendobj\n")
	p.begin(3)
	p.printf("<< /Producer (NeoPBX) /Title %s", textString(title))
	if !created.IsZero() {
		p.printf(" /CreationDate (D:%sZ)", created.UTC().Format("20060102150405"))
	}
	p.printf(" >>\nendobj\n")
	xref := p.w.n
	p.printf("xref\n0 %d\n0000000000 65535 f \n", len(p.offsets)+1)
	for _, off := range p.offsets {
		p.printf("%010d 00000 n \n", off)
	}
	p.printf("trailer\n<< /Size %d /Root 1 0 R /Info 3 0 R >>\nstartxref\n%d\n%%%%EOF\n", len(p.offsets)+1, xref)
	return p.err
}

// textString writes a PDF text string as UTF-16BE in hex, which holds any
// text without escapes.
func textString(s string) string {
	var b bytes.Buffer
	b.WriteString("<FEFF")
	for _, u := range utf16.Encode([]rune(s)) {
		fmt.Fprintf(&b, "%04X", u)
	}
	b.WriteString(">")
	return b.String()
}

func num(f float64) string { return strconv.FormatFloat(f, 'f', 2, 64) }
