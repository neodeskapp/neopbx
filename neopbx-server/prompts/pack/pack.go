// Package pack reads, writes and installs sound packs: versioned archives
// of sound files with a manifest. A prompt pack holds every sound of one
// language in one voice; a music pack holds music on hold.
//
// An archive is a gzipped tar with one folder, named <name>-<version>:
//
//	<name>-<version>/manifest.json
//	<name>-<version>/NOTICE.md            where the voice or music comes from
//	<name>-<version>/sounds/<id>.<ext>    every sound in every format, the
//	                                      dots of the id as folders
//	<name>-<version>/music/<id>.<ext>     music on hold tracks
//
// The writer sorts the entries, gives them a fixed time and owner and
// writes gzip without a name or time, so the same files give the same
// bytes.
package pack

import (
	"archive/tar"
	"bytes"
	"compress/gzip"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"path"
	"regexp"
	"slices"
	"sort"
	"strings"
	"time"
)

// Format is the version of the manifest and archive layout.
const Format = 1

// Kinds of pack.
const (
	KindPrompts = "prompts"
	KindMusic   = "music"
)

// Manifest describes a pack.
type Manifest struct {
	Format int    `json:"format"`
	Kind   string `json:"kind"`
	// Name is "<language>-<voice>" for prompts ("de-thorsten") and
	// "music-<name>" for music.
	Name string `json:"name"`
	// Version is the first twelve hex digits of the SHA-256 of everything
	// that went into the pack: texts, lexicon, voice, engine, settings.
	Version  string    `json:"version"`
	Language string    `json:"language,omitempty"`
	Voice    *Voice    `json:"voice,omitempty"`
	Engine   *Engine   `json:"engine,omitempty"`
	Loudness *Loudness `json:"loudness,omitempty"`
	Formats  []string  `json:"formats"`
	Sounds   []Sound   `json:"sounds"`
}

// Voice is the text-to-speech voice of a prompt pack.
type Voice struct {
	Name           string `json:"name"`
	Model          string `json:"model"`
	ModelURL       string `json:"model_url"`
	ModelSHA256    string `json:"model_sha256"`
	ConfigSHA256   string `json:"config_sha256"`
	Licence        string `json:"licence"`
	Dataset        string `json:"dataset"`
	DatasetURL     string `json:"dataset_url"`
	DatasetLicence string `json:"dataset_licence"`
}

// Engine is the text-to-speech engine and how it ran.
type Engine struct {
	Name       string  `json:"name"`
	Version    string  `json:"version"`
	Licence    string  `json:"licence"`
	Seed       int     `json:"seed"`
	NoiseScale float64 `json:"noise_scale"`
	NoiseW     float64 `json:"noise_w"`
	Length     float64 `json:"length_scale"`
}

// Loudness is how the sounds were levelled.
type Loudness struct {
	TargetLUFS  float64 `json:"target_lufs"`
	CeilingDBFS float64 `json:"ceiling_dbfs"`
}

// Sound is one sound of the pack.
type Sound struct {
	ID         string `json:"id"`
	Key        string `json:"key,omitempty"`
	Text       string `json:"text,omitempty"`
	DurationMS int64  `json:"duration_ms"`
	// Files maps a format to the file's SHA-256 and size.
	Files map[string]File `json:"files"`
	// Title, Artist, Source and Licence describe a music track.
	Title   string `json:"title,omitempty"`
	Artist  string `json:"artist,omitempty"`
	Source  string `json:"source,omitempty"`
	Licence string `json:"licence,omitempty"`
}

// File is one file of a sound.
type File struct {
	SHA256    string `json:"sha256"`
	SizeBytes int64  `json:"size_bytes"`
}

// Dir is the folder name of the pack in the archive and when installed.
func (m *Manifest) Dir() string { return m.Name + "-" + m.Version }

// SoundDir is the folder of the sounds inside the pack: sounds/ for
// prompts, music/ for music.
func (m *Manifest) SoundDir() string {
	if m.Kind == KindMusic {
		return "music"
	}
	return "sounds"
}

// FilePath is the path of a sound's file inside the pack folder. The dots
// of the id become folders, "say.number.21" is say/number/21.ulaw, so no
// file name holds a dot before its extension.
func (m *Manifest) FilePath(id, format string) string {
	return m.SoundDir() + "/" + FileName(id) + "." + format
}

// FileName is a sound id as a path without extension.
func FileName(id string) string { return strings.ReplaceAll(id, ".", "/") }

// Sound returns the sound with id, nil for none.
func (m *Manifest) Sound(id string) *Sound {
	i := sort.Search(len(m.Sounds), func(i int) bool { return m.Sounds[i].ID >= id })
	if i < len(m.Sounds) && m.Sounds[i].ID == id {
		return &m.Sounds[i]
	}
	return nil
}

var (
	reName    = regexp.MustCompile(`^[a-z][a-z0-9]*(-[a-z0-9]+)*$`)
	reVersion = regexp.MustCompile(`^[0-9a-f]{12}$`)
	reSoundID = regexp.MustCompile(`^[a-z0-9][a-z0-9_.\-]{0,120}$`)
	reFormat  = regexp.MustCompile(`^[a-z0-9]{2,8}$`)
	reSHA256  = regexp.MustCompile(`^[0-9a-f]{64}$`)
)

// Check lists what is wrong with a manifest on its own.
func (m *Manifest) Check() error {
	var problems []string
	add := func(format string, args ...any) { problems = append(problems, fmt.Sprintf(format, args...)) }
	if m.Format != Format {
		add("format %d, this server reads %d", m.Format, Format)
	}
	if m.Kind != KindPrompts && m.Kind != KindMusic {
		add("kind %q", m.Kind)
	}
	if !reName.MatchString(m.Name) || len(m.Name) > 60 {
		add("name %q", m.Name)
	}
	if !reVersion.MatchString(m.Version) {
		add("version %q", m.Version)
	}
	if m.Kind == KindPrompts && m.Language == "" {
		add("a prompt pack without a language")
	}
	if len(m.Formats) == 0 {
		add("no formats")
	}
	for _, f := range m.Formats {
		if !reFormat.MatchString(f) {
			add("format %q", f)
		}
	}
	if !sort.SliceIsSorted(m.Sounds, func(i, j int) bool { return m.Sounds[i].ID < m.Sounds[j].ID }) {
		add("the sounds are not sorted by id")
	}
	for i, s := range m.Sounds {
		if !reSoundID.MatchString(s.ID) || strings.Contains(s.ID, "..") {
			add("sound %q: malformed id", s.ID)
		}
		if i > 0 && m.Sounds[i-1].ID == s.ID {
			add("sound %s twice", s.ID)
		}
		if s.DurationMS <= 0 {
			add("sound %s: duration %d ms", s.ID, s.DurationMS)
		}
		for _, f := range m.Formats {
			file, ok := s.Files[f]
			if !ok {
				add("sound %s: no %s file", s.ID, f)
			} else if !reSHA256.MatchString(file.SHA256) || file.SizeBytes <= 0 {
				add("sound %s: %s file without checksum or size", s.ID, f)
			}
		}
		if len(s.Files) != len(m.Formats) {
			add("sound %s: files in formats the pack does not name", s.ID)
		}
	}
	if len(problems) > 0 {
		return fmt.Errorf("pack %s: %s", m.Dir(), strings.Join(problems, "; "))
	}
	return nil
}

// Hash is the SHA-256 of b in hex.
func Hash(b []byte) string {
	h := sha256.Sum256(b)
	return hex.EncodeToString(h[:])
}

// epoch is the time of every entry in an archive.
var epoch = time.Date(2026, 1, 1, 0, 0, 0, 0, time.UTC)

// Write writes the archive of a pack: the manifest, and files, a map from
// a path inside the pack folder to its bytes. Every sound file the
// manifest names must be in files with its checksum and size; the
// manifest's own entries are filled from them.
func Write(w io.Writer, m *Manifest, files map[string][]byte) error {
	sort.Slice(m.Sounds, func(i, j int) bool { return m.Sounds[i].ID < m.Sounds[j].ID })
	for i := range m.Sounds {
		s := &m.Sounds[i]
		s.Files = map[string]File{}
		for _, f := range m.Formats {
			b, ok := files[m.FilePath(s.ID, f)]
			if !ok {
				return fmt.Errorf("pack: sound %s has no %s file", s.ID, f)
			}
			s.Files[f] = File{SHA256: Hash(b), SizeBytes: int64(len(b))}
		}
	}
	if err := m.Check(); err != nil {
		return err
	}
	manifest, err := json.MarshalIndent(m, "", " ")
	if err != nil {
		return err
	}
	all := map[string][]byte{"manifest.json": append(manifest, '\n')}
	for p, b := range files {
		if p == "manifest.json" || !safePath(p) {
			return fmt.Errorf("pack: path %q", p)
		}
		all[p] = b
	}
	names := make([]string, 0, len(all))
	for p := range all {
		names = append(names, p)
	}
	sort.Strings(names)
	gz, err := gzip.NewWriterLevel(w, gzip.BestCompression)
	if err != nil {
		return err
	}
	tw := tar.NewWriter(gz)
	dirs := map[string]bool{}
	dir := func(name string) error {
		if dirs[name] {
			return nil
		}
		dirs[name] = true
		return tw.WriteHeader(&tar.Header{Typeflag: tar.TypeDir, Name: name + "/", Mode: 0o755, ModTime: epoch, Format: tar.FormatPAX})
	}
	if err := dir(m.Dir()); err != nil {
		return err
	}
	for _, p := range names {
		if d := path.Dir(p); d != "." {
			if err := dir(m.Dir() + "/" + d); err != nil {
				return err
			}
		}
		b := all[p]
		h := &tar.Header{Typeflag: tar.TypeReg, Name: m.Dir() + "/" + p, Mode: 0o644, Size: int64(len(b)), ModTime: epoch, Format: tar.FormatPAX}
		if err := tw.WriteHeader(h); err != nil {
			return err
		}
		if _, err := tw.Write(b); err != nil {
			return err
		}
	}
	if err := tw.Close(); err != nil {
		return err
	}
	return gz.Close()
}

// safePath reports whether p is a plain relative path inside the pack.
func safePath(p string) bool {
	return p != "" && !strings.HasPrefix(p, "/") && path.Clean(p) == p && !strings.HasPrefix(p, "../") && p != ".."
}

// Limits for reading an archive.
const (
	maxEntries   = 20000
	maxFileBytes = 64 << 20
	maxTotal     = 2 << 30
)

// ErrArchive says an archive is not a sound pack this server reads.
var ErrArchive = errors.New("pack: not a valid sound pack")

// Read reads an archive and checks it: one folder named after the
// manifest, every file the manifest names with its checksum, nothing
// else but NOTICE.md. It returns the manifest and the files by their path
// inside the pack folder.
func Read(r io.Reader) (*Manifest, map[string][]byte, error) {
	gz, err := gzip.NewReader(r)
	if err != nil {
		return nil, nil, fmt.Errorf("%w: %v", ErrArchive, err)
	}
	tr := tar.NewReader(gz)
	files := map[string][]byte{}
	root := ""
	total := int64(0)
	for n := 0; ; n++ {
		h, err := tr.Next()
		if errors.Is(err, io.EOF) {
			break
		}
		if err != nil {
			return nil, nil, fmt.Errorf("%w: %v", ErrArchive, err)
		}
		if n > maxEntries {
			return nil, nil, fmt.Errorf("%w: too many entries", ErrArchive)
		}
		name := strings.TrimSuffix(h.Name, "/")
		top, rest, _ := strings.Cut(name, "/")
		if root == "" {
			root = top
		}
		if top != root || (rest != "" && !safePath(rest)) {
			return nil, nil, fmt.Errorf("%w: entry %q", ErrArchive, h.Name)
		}
		switch h.Typeflag {
		case tar.TypeDir:
			continue
		case tar.TypeReg:
		default:
			return nil, nil, fmt.Errorf("%w: entry %q is not a file", ErrArchive, h.Name)
		}
		if h.Size > maxFileBytes || total+h.Size > maxTotal {
			return nil, nil, fmt.Errorf("%w: too large", ErrArchive)
		}
		total += h.Size
		b, err := io.ReadAll(io.LimitReader(tr, h.Size))
		if err != nil {
			return nil, nil, fmt.Errorf("%w: %v", ErrArchive, err)
		}
		files[rest] = b
	}
	raw, ok := files["manifest.json"]
	if !ok {
		return nil, nil, fmt.Errorf("%w: no manifest.json", ErrArchive)
	}
	m, err := ParseManifest(raw)
	if err != nil {
		return nil, nil, err
	}
	if root != m.Dir() {
		return nil, nil, fmt.Errorf("%w: folder %q, the manifest says %q", ErrArchive, root, m.Dir())
	}
	if err := Verify(m, func(p string) ([]byte, error) {
		b, ok := files[p]
		if !ok {
			return nil, fmt.Errorf("missing")
		}
		return b, nil
	}); err != nil {
		return nil, nil, err
	}
	want := map[string]bool{"manifest.json": true, "NOTICE.md": true}
	for _, s := range m.Sounds {
		for f := range s.Files {
			want[m.FilePath(s.ID, f)] = true
		}
	}
	for p := range files {
		if !want[p] {
			return nil, nil, fmt.Errorf("%w: %s is not in the manifest", ErrArchive, p)
		}
	}
	return m, files, nil
}

// ParseManifest reads and checks a manifest.
func ParseManifest(raw []byte) (*Manifest, error) {
	var m Manifest
	dec := json.NewDecoder(bytes.NewReader(raw))
	dec.DisallowUnknownFields()
	if err := dec.Decode(&m); err != nil {
		return nil, fmt.Errorf("%w: manifest.json: %v", ErrArchive, err)
	}
	if err := m.Check(); err != nil {
		return nil, fmt.Errorf("%w: %v", ErrArchive, err)
	}
	return &m, nil
}

// Verify checks every file of the manifest with read, which returns a
// file by its path inside the pack folder.
func Verify(m *Manifest, read func(p string) ([]byte, error)) error {
	for _, s := range m.Sounds {
		formats := make([]string, 0, len(s.Files))
		for f := range s.Files {
			formats = append(formats, f)
		}
		slices.Sort(formats)
		for _, f := range formats {
			want := s.Files[f]
			b, err := read(m.FilePath(s.ID, f))
			if err != nil {
				return fmt.Errorf("%w: %s: %v", ErrArchive, m.FilePath(s.ID, f), err)
			}
			if int64(len(b)) != want.SizeBytes || Hash(b) != want.SHA256 {
				return fmt.Errorf("%w: %s does not match its checksum", ErrArchive, m.FilePath(s.ID, f))
			}
		}
	}
	return nil
}
