package import3cx

import (
	"errors"
	"io"
)

var (
	ErrInvalidInput     = errors.New("import3cx: invalid input")
	ErrLimit            = errors.New("import3cx: input limit exceeded")
	ErrUnsafePath       = errors.New("import3cx: unsafe archive path")
	ErrEncryptedArchive = errors.New("import3cx: archive encryption is unsupported")
)

// Limits bounds the input to each reader. Zero fields use the defaults.
type Limits struct {
	DocumentBytes     int64 // Defaults to 4 MiB for CSV and JSON.
	Items             int   // Defaults to 10,000 records and list elements.
	ArchiveBytes      int64 // Defaults to 512 MiB of ZIP data.
	EntryBytes        int64 // Defaults to 128 MiB per uncompressed ZIP file.
	UncompressedBytes int64 // Defaults to 512 MiB across ZIP files.
	Files             int   // Defaults to 10,000 ZIP directory entries.
}

func (l Limits) defaults() (Limits, error) {
	if l.DocumentBytes < 0 || l.Items < 0 || l.ArchiveBytes < 0 || l.EntryBytes < 0 || l.UncompressedBytes < 0 || l.Files < 0 {
		return Limits{}, ErrLimit
	}
	if l.DocumentBytes == 0 {
		l.DocumentBytes = 4 << 20
	}
	if l.Items == 0 {
		l.Items = 10_000
	}
	if l.ArchiveBytes == 0 {
		l.ArchiveBytes = 512 << 20
	}
	if l.EntryBytes == 0 {
		l.EntryBytes = 128 << 20
	}
	if l.UncompressedBytes == 0 {
		l.UncompressedBytes = 512 << 20
	}
	if l.Files == 0 {
		l.Files = 10_000
	}
	return l, nil
}

type Status string

const (
	Full    Status = "full"
	Partial Status = "partial"
	Unread  Status = "unread"
)

type Report struct{ Items []Item }

type Item struct {
	Kind, Reason string
	Location     Location
	Status       Status
	Missed       []Field
}

// Location is a CSV line and one-based column, an XAPI JSON pointer, or a ZIP
// member path. Source is the input kind or XAPI endpoint.
type Location struct {
	Source, Pointer, ArchivePath, FieldName string
	Line, Column                            int
}

type Field struct {
	Location Location
	Reason   string
	Raw      Secret
	// InArchive keeps opaque bytes at Location.ArchivePath in the input ZIP.
	InArchive bool
}

func readDocument(r io.Reader, limits Limits) ([]byte, error) {
	// Read at most the limit, then probe separately to avoid integer overflow.
	bounded := &io.LimitedReader{R: r, N: limits.DocumentBytes}
	data, err := io.ReadAll(bounded)
	if err != nil {
		return nil, ErrInvalidInput
	}
	if bounded.N == 0 {
		var probe [1]byte
		if _, err := io.ReadFull(r, probe[:]); err == nil {
			return nil, ErrLimit
		} else if err != io.EOF {
			return nil, ErrInvalidInput
		}
	}
	return data, nil
}

func item(kind string, loc Location, read bool, missed []Field) Item {
	result := Item{Kind: kind, Location: loc, Status: Full, Missed: missed}
	switch {
	case !read && len(missed) > 0:
		result.Status = Unread
		result.Reason = "no fields could be mapped"
	case len(missed) > 0:
		result.Status = Partial
		result.Reason = "some fields could not be mapped"
	}
	return result
}
