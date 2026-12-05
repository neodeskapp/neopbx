package pack

import (
	"archive/tar"
	"bytes"
	"compress/gzip"
	"errors"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"sort"
	"strings"
)

// Peek reads the folder name, <name>-<version>, from the start of an
// archive without unpacking it.
func Peek(r io.Reader) (string, error) {
	gz, err := gzip.NewReader(r)
	if err != nil {
		return "", fmt.Errorf("%w: %v", ErrArchive, err)
	}
	h, err := tar.NewReader(gz).Next()
	if err != nil {
		return "", fmt.Errorf("%w: %v", ErrArchive, err)
	}
	name, _, _ := strings.Cut(strings.TrimSuffix(h.Name, "/"), "/")
	if name == "" {
		return "", ErrArchive
	}
	return name, nil
}

// Installed is a pack unpacked in a folder.
type Installed struct {
	Manifest *Manifest
	// Dir is the pack's folder: <sounds dir>/<name>-<version>.
	Dir string
}

// Path is a sound's file without its extension, the way Asterisk wants it
// in a media reference.
func (p *Installed) Path(id string) string {
	return filepath.Join(p.Dir, p.Manifest.SoundDir(), filepath.FromSlash(FileName(id)))
}

// Install unpacks an archive into dir/<name>-<version>, through a
// temporary folder that is renamed when every file is written, so a
// stopped install leaves nothing a reader would take. A pack that is
// there already is left alone. Folders get mode 0750 and files 0640, so
// Asterisk reads them through the group of dir.
func Install(archive []byte, dir string) (*Installed, bool, error) {
	m, files, err := Read(bytes.NewReader(archive))
	if err != nil {
		return nil, false, err
	}
	final := filepath.Join(dir, m.Dir())
	if b, err := os.ReadFile(filepath.Join(final, "manifest.json")); err == nil {
		if have, err := ParseManifest(b); err == nil && have.Version == m.Version {
			return &Installed{Manifest: have, Dir: final}, false, nil
		}
	}
	if err := os.MkdirAll(dir, 0o750); err != nil {
		return nil, false, err
	}
	tmp, err := os.MkdirTemp(dir, ".install-")
	if err != nil {
		return nil, false, err
	}
	defer os.RemoveAll(tmp)
	// The media folder is setgid with Asterisk's group, so what is made in
	// it can be read by Asterisk. A chmod without the bit would clear it,
	// and the folders inside the pack would get the server's own group.
	mode := os.FileMode(0o750)
	if st, err := os.Stat(dir); err == nil && st.Mode()&os.ModeSetgid != 0 {
		mode |= os.ModeSetgid
	}
	if err := os.Chmod(tmp, mode); err != nil {
		return nil, false, err
	}
	paths := make([]string, 0, len(files))
	for p := range files {
		paths = append(paths, p)
	}
	sort.Strings(paths)
	for _, p := range paths {
		target := filepath.Join(tmp, filepath.FromSlash(p))
		if err := os.MkdirAll(filepath.Dir(target), 0o750); err != nil {
			return nil, false, err
		}
		if err := os.WriteFile(target, files[p], 0o640); err != nil {
			return nil, false, err
		}
	}
	if err := os.RemoveAll(final); err != nil {
		return nil, false, err
	}
	if err := os.Rename(tmp, final); err != nil {
		return nil, false, err
	}
	return &Installed{Manifest: m, Dir: final}, true, nil
}

// List reads the packs installed in dir. A folder whose manifest does not
// read is reported in the error and left out; the others are listed.
func List(dir string) ([]*Installed, error) {
	entries, err := os.ReadDir(dir)
	if errors.Is(err, os.ErrNotExist) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	var out []*Installed
	var errs []error
	for _, e := range entries {
		if !e.IsDir() || strings.HasPrefix(e.Name(), ".") {
			continue
		}
		b, err := os.ReadFile(filepath.Join(dir, e.Name(), "manifest.json"))
		if err != nil {
			errs = append(errs, fmt.Errorf("%s: %w", e.Name(), err))
			continue
		}
		m, err := ParseManifest(b)
		if err != nil || m.Dir() != e.Name() {
			errs = append(errs, fmt.Errorf("%s: %v", e.Name(), err))
			continue
		}
		out = append(out, &Installed{Manifest: m, Dir: filepath.Join(dir, e.Name())})
	}
	return out, errors.Join(errs...)
}

// Sync installs every archive (*.tar.gz) of from into dir and removes the
// other versions of the same packs from dir. Packs in dir that no archive
// names stay. It returns the packs installed now.
func Sync(from, dir string) ([]*Installed, error) {
	entries, err := os.ReadDir(from)
	if errors.Is(err, os.ErrNotExist) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	keep := map[string]string{} // name -> folder of the version to keep
	var done []*Installed
	var errs []error
	for _, e := range entries {
		if e.IsDir() || !strings.HasSuffix(e.Name(), ".tar.gz") {
			continue
		}
		path := filepath.Join(from, e.Name())
		folder, err := peekFile(path)
		if err != nil {
			errs = append(errs, fmt.Errorf("%s: %w", e.Name(), err))
			continue
		}
		if _, err := os.Stat(filepath.Join(dir, folder, "manifest.json")); err != nil {
			b, err := os.ReadFile(path)
			if err != nil {
				errs = append(errs, err)
				continue
			}
			p, fresh, err := Install(b, dir)
			if err != nil {
				errs = append(errs, fmt.Errorf("%s: %w", e.Name(), err))
				continue
			}
			if fresh {
				done = append(done, p)
			}
		}
		i := strings.LastIndex(folder, "-")
		if i > 0 {
			keep[folder[:i]] = folder
		}
	}
	// A folder whose manifest does not read is not this sync's business;
	// List reports it to whoever lists the packs.
	installed, _ := List(dir)
	for _, p := range installed {
		if want, ok := keep[p.Manifest.Name]; ok && want != filepath.Base(p.Dir) {
			if err := os.RemoveAll(p.Dir); err != nil {
				errs = append(errs, err)
			}
		}
	}
	return done, errors.Join(errs...)
}

func peekFile(path string) (string, error) {
	f, err := os.Open(path)
	if err != nil {
		return "", err
	}
	defer f.Close()
	return Peek(f)
}
