package updater

import (
	"archive/tar"
	"bytes"
	"crypto/ed25519"
	"crypto/sha256"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"os"
	"path"
	"path/filepath"
	"regexp"
	"sort"
	"strings"
	"time"
)

// An appliance bundle is everything one version of the VM image installs
// (docs/vm-image.md): the native manager, the server binary, the Asterisk
// tarball, the sound packs and the appliance's own files. It is one tar
// file, neopbx-appliance-VERSION-linux-ARCH.tar, a release's asset and the
// file an admin uploads. Its first member is bundle.json, its second
// bundle.json.sig, the ed25519 signature of bundle.json with the release
// key; every other member is a regular file that bundle.json lists with
// its size and SHA-256, and nothing else is in it.
const (
	BundleProduct    = "neopbx-appliance"
	BundleManifest   = "bundle.json"
	BundleSignature  = "bundle.json.sig"
	MaxBundleBytes   = 2 << 30
	maxBundleMembers = 4096
)

// bundleFileLimit is the most a bundle's file may hold: its files and the
// tar format's headers. Tests make it smaller.
var bundleFileLimit int64 = MaxBundleBytes + 1<<20

// ErrBadBundle is a bundle whose signature, list or files do not check.
var ErrBadBundle = errors.New("the update file does not check")

// BundleManifestData is bundle.json.
type BundleManifestData struct {
	SchemaVersion int          `json:"schema_version"`
	Product       string       `json:"product"`
	Version       string       `json:"version"`
	Commit        string       `json:"commit"`
	Arch          string       `json:"arch"`
	CreatedAt     time.Time    `json:"created_at"`
	Files         []BundleFile `json:"files"`
}

// BundleFile is one file of a bundle.
type BundleFile struct {
	Name      string `json:"name"`
	SizeBytes int64  `json:"size_bytes"`
	SHA256    string `json:"sha256"`
}

// BundleName is the file name of a version's bundle.
func BundleName(version, arch string) string {
	return BundleProduct + "-" + version + "-linux-" + arch + ".tar"
}

// bundlePath: relative, slash-separated, plain parts, no dot parts.
var bundlePath = regexp.MustCompile(`^[A-Za-z0-9_+-][A-Za-z0-9._+-]*(/[A-Za-z0-9_+-][A-Za-z0-9._+-]*){0,7}$`)

func parseBundleManifest(data []byte, arch string) (*BundleManifestData, error) {
	var m BundleManifestData
	dec := json.NewDecoder(bytes.NewReader(data))
	dec.DisallowUnknownFields()
	if err := dec.Decode(&m); err != nil {
		return nil, fmt.Errorf("%w: bundle.json: %v", ErrBadBundle, err)
	}
	switch {
	case m.SchemaVersion != 1:
		return nil, fmt.Errorf("%w: schema_version %d", ErrBadBundle, m.SchemaVersion)
	case m.Product != BundleProduct:
		return nil, fmt.Errorf("%w: product %q", ErrBadBundle, m.Product)
	case !versionPattern.MatchString(m.Version):
		return nil, fmt.Errorf("%w: version %q", ErrBadBundle, m.Version)
	case arch != "" && m.Arch != arch:
		return nil, fmt.Errorf("%w: it is for %s, this machine is %s", ErrBadBundle, m.Arch, arch)
	case len(m.Files) == 0 || len(m.Files) > maxBundleMembers:
		return nil, fmt.Errorf("%w: %d files", ErrBadBundle, len(m.Files))
	}
	seen := map[string]bool{}
	var total int64
	for _, f := range m.Files {
		if !bundlePath.MatchString(f.Name) || strings.Contains(f.Name, "..") || f.Name == BundleManifest ||
			f.Name == BundleSignature || seen[f.Name] || !sumPattern.MatchString(f.SHA256) || f.SizeBytes < 0 {
			return nil, fmt.Errorf("%w: file %q", ErrBadBundle, f.Name)
		}
		seen[f.Name] = true
		total += f.SizeBytes
	}
	if total > MaxBundleBytes {
		return nil, fmt.Errorf("%w: %d bytes", ErrBadBundle, total)
	}
	return &m, nil
}

// readBundle reads the bundle at r: the signed manifest first, then each
// file, which put writes (nil: only checked). It answers the manifest
// once every file it lists was there with its size and SHA-256.
func readBundle(r io.Reader, keys []ed25519.PublicKey, arch string, put func(BundleFile, io.Reader) error) (*BundleManifestData, error) {
	if len(keys) == 0 {
		return nil, ErrNoKey
	}
	tr := tar.NewReader(io.LimitReader(r, bundleFileLimit))
	small := func(want string) ([]byte, error) {
		h, err := tr.Next()
		if err != nil {
			return nil, fmt.Errorf("%w: %v", ErrBadBundle, err)
		}
		if h.Name != want || h.Typeflag != tar.TypeReg || h.Size > maxManifestBytes {
			return nil, fmt.Errorf("%w: %s must come first", ErrBadBundle, want)
		}
		return io.ReadAll(tr)
	}
	data, err := small(BundleManifest)
	if err != nil {
		return nil, err
	}
	sig, err := small(BundleSignature)
	if err != nil {
		return nil, err
	}
	if !Signed(data, sig, keys) {
		return nil, ErrBadSignature
	}
	m, err := parseBundleManifest(data, arch)
	if err != nil {
		return nil, err
	}
	want := map[string]BundleFile{}
	for _, f := range m.Files {
		want[f.Name] = f
	}
	for {
		h, err := tr.Next()
		if errors.Is(err, io.EOF) {
			break
		}
		if err != nil {
			return nil, fmt.Errorf("%w: %v", ErrBadBundle, err)
		}
		if h.Typeflag == tar.TypeDir {
			continue
		}
		f, ok := want[h.Name]
		if !ok || h.Typeflag != tar.TypeReg || h.Size != f.SizeBytes {
			return nil, fmt.Errorf("%w: %q is not in its list", ErrBadBundle, h.Name)
		}
		delete(want, h.Name)
		sum := sha256.New()
		body := io.TeeReader(tr, sum)
		if put != nil {
			if err := put(f, body); err != nil {
				return nil, err
			}
		}
		if _, err := io.Copy(io.Discard, body); err != nil {
			return nil, fmt.Errorf("%w: %v", ErrBadBundle, err)
		}
		if hexSum(sum.Sum(nil)) != f.SHA256 {
			return nil, fmt.Errorf("%w: %s does not match its SHA-256", ErrBadBundle, f.Name)
		}
	}
	if len(want) > 0 {
		missing := make([]string, 0, len(want))
		for n := range want {
			missing = append(missing, n)
		}
		sort.Strings(missing)
		return nil, fmt.Errorf("%w: %s missing", ErrBadBundle, strings.Join(missing, ", "))
	}
	return m, nil
}

// CheckBundle reads the bundle at file and checks its signature and every
// file, without writing anything. The console runs it on an upload.
func CheckBundle(file string, keys []ed25519.PublicKey, arch string) (*BundleManifestData, error) {
	f, err := os.Open(file)
	if err != nil {
		return nil, err
	}
	defer f.Close()
	return readBundle(f, keys, arch, nil)
}

// ExtractBundle checks the bundle at file and writes its files into dir,
// which must not exist yet: the root unit makes it for itself, so nobody
// else can change a file between the check and the install. A bundle
// that does not check leaves no dir behind.
func ExtractBundle(file, dir string, keys []ed25519.PublicKey, arch string) (*BundleManifestData, error) {
	in, err := os.Open(file)
	if err != nil {
		return nil, err
	}
	defer in.Close()
	if err := os.Mkdir(dir, 0o700); err != nil {
		return nil, err
	}
	m, err := readBundle(in, keys, arch, func(f BundleFile, r io.Reader) error {
		target := filepath.Join(dir, filepath.FromSlash(f.Name))
		if !strings.HasPrefix(target, dir+string(filepath.Separator)) {
			return fmt.Errorf("%w: %q", ErrBadBundle, f.Name)
		}
		if err := os.MkdirAll(filepath.Dir(target), 0o700); err != nil {
			return err
		}
		mode := os.FileMode(0o600)
		if path.Ext(f.Name) == "" || strings.HasSuffix(f.Name, ".sh") {
			mode = 0o700
		}
		out, err := os.OpenFile(target, os.O_WRONLY|os.O_CREATE|os.O_EXCL, mode)
		if err != nil {
			return err
		}
		if _, err := io.Copy(out, r); err != nil {
			out.Close()
			return err
		}
		return out.Close()
	})
	if err != nil {
		_ = os.RemoveAll(dir)
		return nil, err
	}
	return m, nil
}

// WriteBundle makes a bundle of the files under dir (cmd/releasesign).
func WriteBundle(out io.Writer, dir string, m BundleManifestData, key ed25519.PrivateKey) error {
	var names []string
	err := filepath.WalkDir(dir, func(p string, d os.DirEntry, err error) error {
		if err != nil || d.IsDir() {
			return err
		}
		if !d.Type().IsRegular() {
			return fmt.Errorf("%s is no regular file", p)
		}
		rel, err := filepath.Rel(dir, p)
		if err != nil {
			return err
		}
		names = append(names, filepath.ToSlash(rel))
		return nil
	})
	if err != nil {
		return err
	}
	sort.Strings(names)
	m.SchemaVersion, m.Product, m.Files = 1, BundleProduct, nil
	for _, n := range names {
		sum, err := fileSum(filepath.Join(dir, filepath.FromSlash(n)))
		if err != nil {
			return err
		}
		info, err := os.Stat(filepath.Join(dir, filepath.FromSlash(n)))
		if err != nil {
			return err
		}
		m.Files = append(m.Files, BundleFile{Name: n, SizeBytes: info.Size(), SHA256: sum})
	}
	data, err := json.MarshalIndent(m, "", "  ")
	if err != nil {
		return err
	}
	if _, err := parseBundleManifest(data, ""); err != nil {
		return err
	}
	tw := tar.NewWriter(out)
	add := func(name string, size int64, body io.Reader) error {
		if err := tw.WriteHeader(&tar.Header{Name: name, Mode: 0o644, Size: size, Typeflag: tar.TypeReg, ModTime: m.CreatedAt, Format: tar.FormatPAX}); err != nil {
			return err
		}
		_, err := io.Copy(tw, body)
		return err
	}
	if err := add(BundleManifest, int64(len(data)), bytes.NewReader(data)); err != nil {
		return err
	}
	sig := ed25519.Sign(key, data)
	if err := add(BundleSignature, int64(len(sig)), bytes.NewReader(sig)); err != nil {
		return err
	}
	for _, f := range m.Files {
		in, err := os.Open(filepath.Join(dir, filepath.FromSlash(f.Name)))
		if err != nil {
			return err
		}
		err = add(f.Name, f.SizeBytes, in)
		in.Close()
		if err != nil {
			return err
		}
	}
	return tw.Close()
}
