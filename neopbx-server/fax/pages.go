package fax

import (
	"context"
	"errors"

	"github.com/neodeskapp/neopbx/neopbx-server/fax/document"
)

// The widths a page picture may have, in pixels. The widest is the fax's
// own width.
const (
	MinPictureWidth = 120
	MaxPictureWidth = document.FaxWidth
)

// pageRasterizer draws one page of a PDF; Poppler does.
type pageRasterizer interface {
	RasterizePage(ctx context.Context, pdf []byte, page, width int, maxInches float64) (*document.Gray, error)
}

// pictureWidth keeps a width inside the allowed range.
func pictureWidth(width int) int {
	return min(max(width, MinPictureWidth), MaxPictureWidth)
}

// PagePicture draws page n (1 is the first) of a fax's document as a PNG
// width pixels wide. A fax without that page answers ErrNoDocument; a
// server that cannot draw PDFs ErrPDFUnsupported.
func (s *Service) PagePicture(ctx context.Context, f Fax, n, width int) ([]byte, error) {
	if n < 1 || n > f.Pages {
		return nil, ErrNoDocument
	}
	pdf, err := s.Document(f)
	if err != nil {
		return nil, err
	}
	r, ok := s.o.Rasterizer.(pageRasterizer)
	if !ok || !s.PDFSupported() {
		return nil, ErrPDFUnsupported
	}
	g, err := r.RasterizePage(ctx, pdf, n, pictureWidth(width), 40)
	switch {
	case errors.Is(err, document.ErrTooLarge):
		return nil, ErrNoDocument
	case err != nil:
		return nil, err
	}
	return g.PNG()
}

// Preview makes the pages of a fax as Submit would, with the same checks
// and refusals, and draws each as a PNG width pixels wide. Nothing is
// stored or queued.
func (s *Service) Preview(ctx context.Context, in SendInput, width int) ([][]byte, error) {
	p, err := s.prepare(ctx, in)
	if err != nil {
		return nil, err
	}
	out := make([][]byte, 0, len(p.pages))
	for _, pg := range p.pages {
		if err := ctx.Err(); err != nil {
			return nil, err
		}
		png, err := pg.Picture(pictureWidth(width)).PNG()
		if err != nil {
			return nil, err
		}
		out = append(out, png)
	}
	return out, nil
}
