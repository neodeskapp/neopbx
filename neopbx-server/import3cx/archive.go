package import3cx

import (
	"archive/zip"
	"encoding/binary"
	"hash/crc32"
	"io"
	"path"
	"strings"
	"unicode"
	"unicode/utf8"
)

// ReadArchive validates a single-volume ZIP and inventories its members.
// A password is accepted for callers that also handle encrypted backups.
// This reader rejects encrypted ZIP entries before opening them, regardless of
// the password. Unmapped bytes stay in the supplied archive at their reported
// paths. The caller must keep the original archive to retrieve them.
func ReadArchive(r io.ReaderAt, size int64, _ string, limits Limits) (Model, Report, error) {
	limits, err := limits.defaults()
	if err != nil {
		return Model{}, Report{}, err
	}
	if size > limits.ArchiveBytes {
		return Model{}, Report{}, ErrLimit
	}
	directory, offsets, err := checkDirectory(r, size, limits.Files)
	if err != nil {
		return Model{}, Report{}, err
	}
	archive, err := zip.NewReader(r, size)
	if err != nil || len(archive.File) != len(offsets) {
		return Model{}, Report{}, ErrInvalidInput
	}
	if err := checkEntries(r, archive.File, offsets, directory, limits); err != nil {
		return Model{}, Report{}, err
	}

	var model Model
	loc := Location{Source: "backup ZIP"}
	report := Report{Items: []Item{{Kind: "archive", Location: loc, Status: Partial,
		Reason: "ZIP inventory only. The configuration layout is unverified."}}}
	buffer := make([]byte, 32<<10)
	for _, entry := range archive.File {
		loc.ArchivePath = entry.Name
		if entry.FileInfo().IsDir() {
			report.Items = append(report.Items, item("directory", loc, true, nil))
			continue
		}
		if err := verifyEntry(entry, buffer); err != nil {
			return Model{}, Report{}, err
		}
		if audioFilename(entry.Name) {
			model.Media = append(model.Media, Media{
				Kind: "audio", ArchivePath: entry.Name, Filename: path.Base(entry.Name), Bytes: entry.UncompressedSize64,
			})
			report.Items = append(report.Items, item("audio reference", loc, true, nil))
			continue
		}
		report.Items = append(report.Items, Item{Kind: "archive member", Location: loc, Status: Unread,
			Reason: "member format or purpose is unverified",
			Missed: []Field{{Location: loc, Reason: "opaque ZIP member", InArchive: true}},
		})
	}
	return model, report, nil
}

func checkEntries(r io.ReaderAt, entries []*zip.File, offsets []int64, directory int64, limits Limits) error {
	seen := make(map[string]bool, len(entries))
	var total uint64
	for index, entry := range entries {
		mode := entry.Mode()
		name := strings.TrimSuffix(entry.Name, "/")
		if !safeMemberName(name) || !mode.IsRegular() && !mode.IsDir() ||
			mode.IsDir() != strings.HasSuffix(entry.Name, "/") {
			return ErrUnsafePath
		}
		if _, present := seen[name]; present {
			return ErrUnsafePath
		}
		seen[name] = mode.IsDir()
		// Bit 0 is encryption. Bit 6 signals strong encryption, and bit 13
		// masked headers. Method 99 is the WinZip AES marker.
		if entry.Flags&(1|1<<6|1<<13) != 0 || entry.Method == 99 {
			return ErrEncryptedArchive
		}
		if entry.Method != zip.Store && entry.Method != zip.Deflate {
			return ErrInvalidInput
		}
		size := entry.UncompressedSize64
		if size > uint64(limits.EntryBytes) || size > uint64(limits.UncompressedBytes)-total {
			return ErrLimit
		}
		total += size
		if mode.IsDir() && (size != 0 || entry.CompressedSize64 != 0 || entry.CRC32 != 0) {
			return ErrInvalidInput
		}
		if err := checkLocalHeader(r, entry, offsets[index], directory); err != nil {
			return err
		}
	}
	for name := range seen {
		for dir := path.Dir(name); dir != "."; dir = path.Dir(dir) {
			if isDir, present := seen[dir]; present && !isDir {
				return ErrUnsafePath
			}
		}
	}
	return nil
}

func checkLocalHeader(r io.ReaderAt, entry *zip.File, offset, directory int64) error {
	var header [30]byte
	le := binary.LittleEndian
	if offset < 0 || directory-offset < int64(len(header)) {
		return ErrInvalidInput
	}
	if _, err := r.ReadAt(header[:], offset); err != nil || le.Uint32(header[:]) != 0x04034b50 ||
		le.Uint16(header[6:]) != entry.Flags || le.Uint16(header[8:]) != entry.Method {
		return ErrInvalidInput
	}
	nameLen := int64(le.Uint16(header[26:]))
	nameOffset := offset + int64(len(header))
	start := nameOffset + nameLen + int64(le.Uint16(header[28:]))
	if start > directory || entry.CompressedSize64 > uint64(directory-start) {
		return ErrInvalidInput
	}
	if nameLen != int64(len(entry.Name)) {
		return ErrUnsafePath
	}
	var name [1025]byte
	if _, err := r.ReadAt(name[:nameLen], nameOffset); err != nil || string(name[:nameLen]) != entry.Name {
		return ErrUnsafePath
	}
	return nil
}

func safeMemberName(name string) bool {
	return name != "" && len(name) <= 1024 && name != "." && name != ".." && !strings.HasPrefix(name, "../") &&
		!strings.HasPrefix(name, "/") && !strings.ContainsAny(name, "\\:") &&
		utf8.ValidString(name) && strings.IndexFunc(name, unicode.IsControl) == -1 && path.Clean(name) == name
}

func verifyEntry(entry *zip.File, buffer []byte) error {
	r, err := entry.Open()
	if err != nil {
		return ErrInvalidInput
	}
	checksum := crc32.NewIEEE()
	size, err := io.CopyBuffer(checksum, r, buffer)
	closeErr := r.Close()
	if err != nil || closeErr != nil || uint64(size) != entry.UncompressedSize64 || checksum.Sum32() != entry.CRC32 {
		return ErrInvalidInput
	}
	return nil
}

func audioFilename(name string) bool {
	switch strings.ToLower(path.Ext(name)) {
	case ".wav", ".mp3", ".ogg", ".gsm", ".ulaw", ".alaw", ".flac", ".m4a", ".opus":
		return true
	default:
		return false
	}
}

const (
	endSignature       = 0x06054b50
	end64Signature     = 0x06064b50
	locator64Signature = 0x07064b50
	directorySignature = 0x02014b50
	maxDirectoryBytes  = 4 << 20
)

// Check the central directory before archive/zip allocates entry objects.
// The header count alone is insufficient since readers may accept wraparound.
func checkDirectory(r io.ReaderAt, size int64, maxFiles int) (int64, []int64, error) {
	const endLen = 22
	if size < endLen {
		return 0, nil, ErrInvalidInput
	}
	tail := make([]byte, min(size, endLen+65535))
	if _, err := r.ReadAt(tail, size-int64(len(tail))); err != nil {
		return 0, nil, ErrInvalidInput
	}
	for index := len(tail) - endLen; index >= 0; index-- {
		b := tail[index:]
		if binary.LittleEndian.Uint32(b) != endSignature {
			continue
		}
		if int(binary.LittleEndian.Uint16(b[20:])) != len(b)-endLen {
			return 0, nil, ErrInvalidInput
		}
		endOffset := size - int64(len(b))
		return checkDirectoryEnd(r, b, endOffset, maxFiles)
	}
	return 0, nil, ErrInvalidInput
}

func checkDirectoryEnd(r io.ReaderAt, end []byte, endOffset int64, maxFiles int) (int64, []int64, error) {
	le := binary.LittleEndian
	if le.Uint32(end[4:]) != 0 || le.Uint16(end[8:]) != le.Uint16(end[10:]) {
		return 0, nil, ErrInvalidInput
	}
	count := uint64(le.Uint16(end[10:]))
	length := uint64(le.Uint32(end[12:]))
	start := uint64(le.Uint32(end[16:]))
	if count == 0xffff || start == 0xffffffff || length == 0xffffffff {
		offset64, header, err := readDirectory64End(r, endOffset)
		if err != nil {
			return 0, nil, err
		}
		count, length, start = le.Uint64(header[32:]), le.Uint64(header[40:]), le.Uint64(header[48:])
		endOffset = offset64
	}
	if length > maxDirectoryBytes || count > uint64(maxFiles) {
		return 0, nil, ErrLimit
	}
	directoryEnd := uint64(endOffset)
	if length > directoryEnd || start != directoryEnd-length {
		return 0, nil, ErrInvalidInput
	}
	var entry [46]byte
	offsets := make([]int64, 0, count)
	position := int64(start)
	for range count {
		if endOffset-position < int64(len(entry)) {
			return 0, nil, ErrInvalidInput
		}
		if _, err := r.ReadAt(entry[:], position); err != nil || le.Uint32(entry[:]) != directorySignature || le.Uint16(entry[34:]) != 0 {
			return 0, nil, ErrInvalidInput
		}
		nameLen := int64(le.Uint16(entry[28:]))
		extraLen := int64(le.Uint16(entry[30:]))
		extraOffset := position + int64(len(entry)) + nameLen
		position = extraOffset + extraLen + int64(le.Uint16(entry[32:]))
		if position > endOffset {
			return 0, nil, ErrInvalidInput
		}
		offset := uint64(le.Uint32(entry[42:]))
		if offset == 0xffffffff {
			var err error
			offset, err = localOffset64(r, extraOffset, extraLen, entry)
			if err != nil {
				return 0, nil, err
			}
		}
		if offset >= start {
			return 0, nil, ErrInvalidInput
		}
		offsets = append(offsets, int64(offset))
	}
	if position != endOffset {
		return 0, nil, ErrInvalidInput
	}
	return int64(start), offsets, nil
}

// ZIP64 extras give the values for fields set to 0xffffffff in the
// corresponding central directory entry, in header field order.
func localOffset64(r io.ReaderAt, start, length int64, entry [46]byte) (uint64, error) {
	le := binary.LittleEndian
	var skip int64
	if le.Uint32(entry[24:]) == 0xffffffff { // Uncompressed size comes first.
		skip += 8
	}
	if le.Uint32(entry[20:]) == 0xffffffff {
		skip += 8
	}
	var extra [4]byte
	for end := start + length; end-start >= int64(len(extra)); {
		if _, err := r.ReadAt(extra[:], start); err != nil {
			break
		}
		start += int64(len(extra))
		size := int64(le.Uint16(extra[2:]))
		if size > end-start {
			break
		}
		if le.Uint16(extra[:]) == 1 && size >= skip+8 {
			var offset [8]byte
			if _, err := r.ReadAt(offset[:], start+skip); err == nil {
				return le.Uint64(offset[:]), nil
			}
			break
		}
		start += size
	}
	return 0, ErrInvalidInput
}

func readDirectory64End(r io.ReaderAt, endOffset int64) (int64, [56]byte, error) {
	var locator [20]byte
	var header [56]byte
	locOffset := endOffset - int64(len(locator))
	le := binary.LittleEndian
	if locOffset < int64(len(header)) {
		return 0, header, ErrInvalidInput
	}
	if _, err := r.ReadAt(locator[:], locOffset); err != nil || le.Uint32(locator[:]) != locator64Signature ||
		le.Uint32(locator[4:]) != 0 || le.Uint32(locator[16:]) != 1 {
		return 0, header, ErrInvalidInput
	}
	offset := le.Uint64(locator[8:])
	if offset > uint64(locOffset-int64(len(header))) {
		return 0, header, ErrInvalidInput
	}
	if _, err := r.ReadAt(header[:], int64(offset)); err != nil || le.Uint32(header[:]) != end64Signature ||
		le.Uint64(header[4:]) != uint64(locOffset)-offset-12 || le.Uint64(header[16:]) != 0 ||
		le.Uint64(header[24:]) != le.Uint64(header[32:]) {
		return 0, header, ErrInvalidInput
	}
	return int64(offset), header, nil
}
