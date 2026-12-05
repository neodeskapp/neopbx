package import3cx

import (
	"archive/zip"
	"bytes"
	"encoding/binary"
	"errors"
	"io"
	"io/fs"
	"strings"
	"testing"
)

type zipMember struct {
	name, data string
	mode       fs.FileMode
}

func archiveFixture(t *testing.T, files ...zipMember) []byte {
	t.Helper()
	var archive bytes.Buffer
	writer := zip.NewWriter(&archive)
	for _, file := range files {
		header := zip.FileHeader{Name: file.name, Method: zip.Deflate}
		header.SetMode(file.mode)
		w, err := writer.CreateHeader(&header)
		if err != nil {
			t.Fatal(err)
		}
		if _, err := io.WriteString(w, file.data); err != nil {
			t.Fatal(err)
		}
	}
	if err := writer.Close(); err != nil {
		t.Fatal(err)
	}
	return archive.Bytes()
}

func readArchive(data []byte, limits Limits) (Model, Report, error) {
	return ReadArchive(bytes.NewReader(data), int64(len(data)), "", limits)
}

func TestArchiveInventory(t *testing.T) {
	t.Parallel()
	const opaque = `<Example>Fernhill IT</Example>`
	archive := archiveFixture(t, zipMember{name: "media/", mode: fs.ModeDir}, zipMember{name: "media/welcome.WAV", data: "synthetic bytes"},
		zipMember{name: "configuration.xml", data: opaque})
	model, report, err := readArchive(archive, Limits{})
	if err != nil || len(model.Media) != 1 || len(report.Items) != 4 {
		t.Fatalf("expected one media reference and four report items, got %+v: %v", report, err)
	}
	media := model.Media[0]
	if media.Kind != "audio" || media.Filename != "welcome.WAV" || media.ArchivePath != "media/welcome.WAV" || media.Bytes != 15 {
		t.Fatalf("unexpected media: %+v", media)
	}
	if report.Items[0].Status != Partial || report.Items[1].Status != Full || report.Items[2].Status != Full || report.Items[3].Status != Unread {
		t.Fatalf("unexpected ZIP report: %+v", report)
	}
	missed := report.Items[3].Missed[0]
	if !missed.InArchive || missed.Location.ArchivePath != "configuration.xml" {
		t.Fatalf("opaque member is missing its location: %+v", missed)
	}
	reader, err := zip.NewReader(bytes.NewReader(archive), int64(len(archive)))
	if err != nil {
		t.Fatal(err)
	}
	data, err := fs.ReadFile(reader, missed.Location.ArchivePath)
	if err != nil || string(data) != opaque {
		t.Fatal("opaque bytes cannot be retrieved by their reported location")
	}
}

func TestArchiveRejectsEncryptedZIPWithWrongPassword(t *testing.T) {
	t.Parallel()
	archive := fixture(t, "encrypted.zip")
	info, err := archive.Stat()
	if err != nil {
		t.Fatal(err)
	}
	for _, password := range []string{"", "wrong-fixture-password", "fernhill-fixture-only"} {
		m, report, err := ReadArchive(archive, info.Size(), password, Limits{})
		if !errors.Is(err, ErrEncryptedArchive) || len(m.Media) != 0 || len(report.Items) != 0 ||
			password != "" && strings.Contains(err.Error(), password) {
			t.Fatalf("expected rejection of every encrypted input, got %v", err)
		}
	}
}

func TestArchiveRejectsUnsafeNames(t *testing.T) {
	t.Parallel()
	cases := [][]zipMember{
		{{name: "../escape.wav"}}, {{name: "local/../escape.wav"}}, {{name: "/escape.wav"}},
		{{name: `local\..\escape.wav`}}, {{name: "C:/escape.wav"}}, {{name: "./escape.wav"}},
		{{name: "media//escape.wav"}}, {{name: "media/escape\x00.wav"}},
		{{name: "media/link", data: "../escape.wav", mode: fs.ModeSymlink}},
		{{name: "media.wav"}, {name: "media.wav"}}, {{name: "media"}, {name: "media/escape.wav"}},
	}
	for _, entries := range cases {
		t.Run(entries[0].name, func(t *testing.T) {
			if _, _, err := readArchive(archiveFixture(t, entries...), Limits{}); !errors.Is(err, ErrUnsafePath) {
				t.Fatalf("expected unsafe-path rejection, got %v", err)
			}
		})
	}
	archive := archiveFixture(t, zipMember{name: "safe/name"})
	copy(archive[30:], "../escape") // Alter only the local header name.
	if _, _, err := readArchive(archive, Limits{}); !errors.Is(err, ErrUnsafePath) {
		t.Fatalf("expected unsafe-path rejection for local header, got %v", err)
	}
}

func TestArchiveRejectsTruncationAndCorruption(t *testing.T) {
	t.Parallel()
	archive := archiveFixture(t, zipMember{name: "welcome.wav", data: "synthetic bytes"})
	for _, length := range []int{0, len(archive) / 2, len(archive) - 1} {
		if _, _, err := readArchive(archive[:length], Limits{}); !errors.Is(err, ErrInvalidInput) {
			t.Fatalf("expected truncation rejection at size %d, got %v", length, err)
		}
	}
	bad := bytes.Clone(archive)
	start := bytes.Index(bad, []byte{0x50, 0x4b, 0x01, 0x02})
	binary.LittleEndian.PutUint32(bad[start+16:], 0) // Corrupt the central CRC.
	if _, _, err := readArchive(bad, Limits{}); !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("expected checksum rejection, got %v", err)
	}
	bad = bytes.Clone(archive)
	binary.LittleEndian.PutUint32(bad[start+24:], 1) // Understate the expansion size.
	if _, _, err := readArchive(bad, Limits{}); !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("expected rejection of an understated size, got %v", err)
	}
}

func TestArchiveLimits(t *testing.T) {
	t.Parallel()
	archive := archiveFixture(t, zipMember{name: "one.wav", data: strings.Repeat("a", 2048)}, zipMember{name: "two.wav", data: strings.Repeat("b", 2048)})
	for _, limits := range []Limits{{ArchiveBytes: int64(len(archive) - 1)}, {EntryBytes: 2047}, {UncompressedBytes: 4095}, {Files: 1}} {
		m, report, err := readArchive(archive, limits)
		if !errors.Is(err, ErrLimit) || len(m.Media) != 0 || len(report.Items) != 0 {
			t.Fatalf("expected atomic limit error with %+v, got %v", limits, err)
		}
	}
	m, _, err := readArchive(archive, Limits{ArchiveBytes: int64(len(archive)), EntryBytes: 2048, UncompressedBytes: 4096, Files: 2})
	if err != nil || len(m.Media) != 2 {
		t.Fatalf("exact limits must be accepted: %v", err)
	}
	forged := bytes.Clone(archive)
	binary.LittleEndian.PutUint32(forged[len(forged)-10:], maxDirectoryBytes+1)
	if _, _, err := readArchive(forged, Limits{}); !errors.Is(err, ErrLimit) {
		t.Fatalf("expected metadata limit error, got %v", err)
	}
	forged = bytes.Clone(archive)
	binary.LittleEndian.PutUint32(forged[len(forged)-14:], 1|1<<16)
	if _, _, err := readArchive(forged, Limits{Files: 1}); !errors.Is(err, ErrInvalidInput) {
		t.Fatalf("expected rejection of a false directory count, got %v", err)
	}
}

func TestArchiveZIP64Directory(t *testing.T) {
	t.Parallel()
	classic := archiveFixture(t, zipMember{name: "welcome.wav", data: "synthetic bytes"})
	pos := len(classic) - 22
	footer := bytes.Clone(classic[pos:])
	// Move the local-header offset into a ZIP64 central-entry extra field.
	le := binary.LittleEndian
	start := int(le.Uint32(footer[16:]))
	entry := classic[start:pos]
	nameEnd := 46 + int(le.Uint16(entry[28:]))
	var extra [12]byte
	le.PutUint16(extra[:], 1)
	le.PutUint16(extra[2:], 8)
	le.PutUint64(extra[4:], uint64(le.Uint32(entry[42:])))
	le.PutUint32(entry[42:], 0xffffffff)
	le.PutUint16(entry[30:], uint16(len(extra)))
	le.PutUint32(footer[12:], uint32(len(entry)+len(extra)))
	central := bytes.Join([][]byte{classic[:start], entry[:nameEnd], extra[:], entry[nameEnd:]}, nil)
	var header [56]byte
	var locator [20]byte
	le.PutUint32(header[:], end64Signature)
	le.PutUint64(header[4:], 44)
	le.PutUint16(header[12:], 45)
	le.PutUint16(header[14:], 45)
	le.PutUint64(header[24:], 1)
	le.PutUint64(header[32:], 1)
	le.PutUint64(header[40:], uint64(le.Uint32(footer[12:])))
	le.PutUint64(header[48:], uint64(le.Uint32(footer[16:])))
	le.PutUint32(locator[:], locator64Signature)
	le.PutUint64(locator[8:], uint64(len(central)))
	le.PutUint32(locator[16:], 1)
	for i := 8; i < 20; i++ {
		footer[i] = 0xff
	}
	archive := bytes.Join([][]byte{central, header[:], locator[:], footer}, nil)
	m, _, err := readArchive(archive, Limits{})
	if err != nil || len(m.Media) != 1 {
		t.Fatalf("valid ZIP64 directory was rejected: %v", err)
	}
}
