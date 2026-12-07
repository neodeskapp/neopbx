// Command releasesign makes the signing key of NeoPBX releases and signs a
// release's files (docs/updates.md).
//
//	releasesign keygen -out DIR
//	    writes DIR/release-signing-key.pem (the secret RELEASE_SIGNING_KEY,
//	    mode 0600) and DIR/release-key.pub (the public key for
//	    updater/release-key.pub and install/install.sh)
//	releasesign sign -dir DIST -version X.Y.Z -commit SHA [-prerelease]
//	    reads the key from the variable RELEASE_SIGNING_KEY, the binaries
//	    neopbx-server-<os>-<arch> in DIST, and writes manifest.json,
//	    manifest.json.sig, SHA256SUMS and SHA256SUMS.sig there. Every other
//	    regular file in DIST goes into SHA256SUMS too.
//	releasesign verify -dir DIST -key FILE
//	    checks both signatures and every sum, as the server and the
//	    installers do
package main

import (
	"crypto/ed25519"
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"flag"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"sort"
	"strings"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/updater"
)

func main() {
	os.Exit(run(os.Args[1:], os.Getenv, os.Stdout, os.Stderr))
}

func run(args []string, getenv func(string) string, stdout, stderr io.Writer) int {
	if len(args) == 0 {
		fmt.Fprintln(stderr, "usage: releasesign keygen|sign|verify ...")
		return 2
	}
	var err error
	switch args[0] {
	case "keygen":
		err = keygen(args[1:], stdout)
	case "sign":
		err = sign(args[1:], getenv, stdout)
	case "verify":
		err = verify(args[1:], stdout)
	default:
		err = fmt.Errorf("unknown command %q", args[0])
	}
	if err != nil {
		fmt.Fprintf(stderr, "releasesign: %v\n", err)
		return 1
	}
	return 0
}

func keygen(args []string, stdout io.Writer) error {
	fs := flag.NewFlagSet("keygen", flag.ContinueOnError)
	out := fs.String("out", "", "folder for the two files")
	if err := fs.Parse(args); err != nil {
		return err
	}
	if *out == "" {
		return errors.New("-out is needed")
	}
	pub, priv, err := ed25519.GenerateKey(rand.Reader)
	if err != nil {
		return err
	}
	privPEM, err := updater.PrivateKeyPEM(priv)
	if err != nil {
		return err
	}
	pubPEM, err := updater.PublicKeyPEM(pub)
	if err != nil {
		return err
	}
	keyPath := filepath.Join(*out, "release-signing-key.pem")
	f, err := os.OpenFile(keyPath, os.O_WRONLY|os.O_CREATE|os.O_EXCL, 0o600)
	if err != nil {
		return err
	}
	if _, err := f.Write(privPEM); err != nil {
		f.Close()
		return err
	}
	if err := f.Close(); err != nil {
		return err
	}
	if err := os.WriteFile(filepath.Join(*out, "release-key.pub"), pubPEM, 0o644); err != nil {
		return err
	}
	fmt.Fprintf(stdout, "Wrote %s (secret) and %s\n", keyPath, filepath.Join(*out, "release-key.pub"))
	return nil
}

func sign(args []string, getenv func(string) string, stdout io.Writer) error {
	fs := flag.NewFlagSet("sign", flag.ContinueOnError)
	dir := fs.String("dir", "", "folder of the release's files")
	version := fs.String("version", "", "the release's version")
	commit := fs.String("commit", "", "the release's commit")
	pre := fs.Bool("prerelease", false, "a pre-release")
	if err := fs.Parse(args); err != nil {
		return err
	}
	raw := getenv("RELEASE_SIGNING_KEY")
	if strings.TrimSpace(raw) == "" {
		return errors.New("RELEASE_SIGNING_KEY is empty: a release is never published unsigned")
	}
	key, err := updater.ParsePrivateKey([]byte(raw))
	if err != nil {
		return fmt.Errorf("RELEASE_SIGNING_KEY: %w", err)
	}
	if *dir == "" || *version == "" {
		return errors.New("-dir and -version are needed")
	}
	entries, err := os.ReadDir(*dir)
	if err != nil {
		return err
	}
	m := updater.Manifest{SchemaVersion: 1, Product: updater.Product, Version: *version, Commit: *commit,
		CreatedAt: time.Now().UTC().Truncate(time.Second), Prerelease: *pre, Files: []updater.File{}}
	sums := map[string]string{}
	for _, e := range entries {
		name := e.Name()
		if !e.Type().IsRegular() || name == updater.ManifestName || name == updater.ManifestSigName ||
			name == updater.SumsName || name == updater.SumsSigName {
			continue
		}
		sum, size, err := fileSum(filepath.Join(*dir, name))
		if err != nil {
			return err
		}
		sums[name] = sum
		if rest, ok := strings.CutPrefix(name, updater.Product+"-"); ok {
			goos, goarch, ok := strings.Cut(rest, "-")
			if ok && !strings.Contains(goarch, ".") {
				m.Files = append(m.Files, updater.File{Name: name, OS: goos, Arch: goarch, SizeBytes: size, SHA256: sum})
			}
		}
	}
	sort.Slice(m.Files, func(i, j int) bool { return m.Files[i].Name < m.Files[j].Name })
	data, err := json.MarshalIndent(m, "", "  ")
	if err != nil {
		return err
	}
	if _, err := updater.ParseManifest(data); err != nil {
		return err
	}
	sums[updater.ManifestName] = hex.EncodeToString(sha256Of(data))
	sumsText := updater.Sums(sums)
	for name, content := range map[string][]byte{
		updater.ManifestName:    data,
		updater.ManifestSigName: ed25519.Sign(key, data),
		updater.SumsName:        sumsText,
		updater.SumsSigName:     ed25519.Sign(key, sumsText),
	} {
		if err := os.WriteFile(filepath.Join(*dir, name), content, 0o644); err != nil {
			return err
		}
	}
	fmt.Fprintf(stdout, "Signed %s: %d binaries, %d files in %s\n", *version, len(m.Files), len(sums), updater.SumsName)
	return nil
}

func verify(args []string, stdout io.Writer) error {
	fs := flag.NewFlagSet("verify", flag.ContinueOnError)
	dir := fs.String("dir", "", "folder of the release's files")
	keyFile := fs.String("key", "", "the public key (PEM)")
	if err := fs.Parse(args); err != nil {
		return err
	}
	text, err := os.ReadFile(*keyFile)
	if err != nil {
		return err
	}
	keys, err := updater.ParseKeys(text)
	if err != nil {
		return err
	}
	read := func(name string) ([]byte, error) { return os.ReadFile(filepath.Join(*dir, name)) }
	data, err := read(updater.ManifestName)
	if err != nil {
		return err
	}
	sig, err := read(updater.ManifestSigName)
	if err != nil {
		return err
	}
	m, err := updater.Verify(data, sig, keys)
	if err != nil {
		return err
	}
	sumsText, err := read(updater.SumsName)
	if err != nil {
		return err
	}
	sumsSig, err := read(updater.SumsSigName)
	if err != nil {
		return err
	}
	if !updater.Signed(sumsText, sumsSig, keys) {
		return updater.ErrBadSignature
	}
	sums, err := updater.ParseSums(sumsText)
	if err != nil {
		return err
	}
	for name, want := range sums {
		got, _, err := fileSum(filepath.Join(*dir, name))
		if err != nil {
			return err
		}
		if got != want {
			return fmt.Errorf("%s does not match %s", name, updater.SumsName)
		}
	}
	for _, f := range m.Files {
		if sums[f.Name] != f.SHA256 {
			return fmt.Errorf("%s: the manifest and %s differ", f.Name, updater.SumsName)
		}
	}
	fmt.Fprintf(stdout, "%s %s: signatures and %d sums check\n", m.Product, m.Version, len(sums))
	return nil
}

func fileSum(path string) (string, int64, error) {
	f, err := os.Open(path)
	if err != nil {
		return "", 0, err
	}
	defer f.Close()
	h := sha256.New()
	n, err := io.Copy(h, f)
	if err != nil {
		return "", 0, err
	}
	return hex.EncodeToString(h.Sum(nil)), n, nil
}

func sha256Of(b []byte) []byte {
	s := sha256.Sum256(b)
	return s[:]
}
