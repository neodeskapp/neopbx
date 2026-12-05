package certs

import (
	"crypto"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/x509"
	"encoding/json"
	"encoding/pem"
	"errors"
	"fmt"
	"io/fs"
	"os"
	"path/filepath"
)

// Dir is the folder in the data folder that holds the certificates.
const Dir = "certs"

// The files of a source's folder in the store.
const (
	CertFile = "cert.pem"
	KeyFile  = "key.pem"
)

// Store keeps the certificates in the data folder, one folder per source
// (DATA_DIR/certs/<source>/cert.pem and key.pem), and the ACME account.
// The folders have mode 0700 and every file 0600. Nothing of it goes into
// the database.
type Store struct {
	dir string
}

// NewStore returns the store in dataDir.
func NewStore(dataDir string) *Store {
	return &Store{dir: filepath.Join(dataDir, Dir)}
}

// Path is the store's folder.
func (s *Store) Path() string { return s.dir }

func (s *Store) sourceDir(src Source) string { return filepath.Join(s.dir, string(src)) }

// Load reads a source's certificate. It returns (nil, nil) when the
// source has none.
func (s *Store) Load(src Source) (*Bundle, error) {
	dir := s.sourceDir(src)
	certPEM, err := os.ReadFile(filepath.Join(dir, CertFile))
	if errors.Is(err, fs.ErrNotExist) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	keyPEM, err := os.ReadFile(filepath.Join(dir, KeyFile))
	if errors.Is(err, fs.ErrNotExist) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	return Parse(certPEM, keyPEM)
}

// Save writes a source's certificate: the key first, then the
// certificate, each through a temporary file that is renamed into place.
func (s *Store) Save(src Source, b *Bundle) error {
	dir := s.sourceDir(src)
	if err := mkdirPrivate(dir); err != nil {
		return err
	}
	if err := writeAtomic(filepath.Join(dir, KeyFile), b.KeyPEM, 0o600); err != nil {
		return err
	}
	return writeAtomic(filepath.Join(dir, CertFile), b.CertPEM, 0o600)
}

// Remove deletes a source's certificate.
func (s *Store) Remove(src Source) error {
	err := os.RemoveAll(s.sourceDir(src))
	if err != nil && !errors.Is(err, fs.ErrNotExist) {
		return err
	}
	return nil
}

func mkdirPrivate(dir string) error {
	if err := os.MkdirAll(dir, 0o700); err != nil {
		return fmt.Errorf("make %s: %w", dir, err)
	}
	return nil
}

// The ACME account's files in the acme folder.
const (
	accountKeyFile  = "account.key"
	accountFile     = "account.json"
	acmeStateFile   = "state.json"
	accountKeyBlock = "EC PRIVATE KEY"
)

// account is what the store keeps of an ACME account besides its key.
type account struct {
	// Directory is the directory the account belongs to. Another
	// directory needs another account.
	Directory string `json:"directory"`
	URL       string `json:"url"`
	Email     string `json:"email"`
}

// AccountKey reads the ACME account key, or makes and saves one (ECDSA
// P-256) when there is none.
func (s *Store) AccountKey() (crypto.Signer, error) {
	dir := s.sourceDir(SourceACME)
	path := filepath.Join(dir, accountKeyFile)
	data, err := os.ReadFile(path)
	if err == nil {
		block, _ := pem.Decode(data)
		if block == nil {
			return nil, fmt.Errorf("%s holds no PEM block: remove it and a new account is made", path)
		}
		k, err := x509.ParseECPrivateKey(block.Bytes)
		if err != nil {
			return nil, fmt.Errorf("%s: %w", path, err)
		}
		return k, nil
	}
	if !errors.Is(err, fs.ErrNotExist) {
		return nil, err
	}
	k, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		return nil, err
	}
	der, err := x509.MarshalECPrivateKey(k)
	if err != nil {
		return nil, err
	}
	if err := mkdirPrivate(dir); err != nil {
		return nil, err
	}
	if err := writeAtomic(path, pem.EncodeToMemory(&pem.Block{Type: accountKeyBlock, Bytes: der}), 0o600); err != nil {
		return nil, err
	}
	return k, nil
}

func (s *Store) loadJSON(name string, v any) error {
	data, err := os.ReadFile(filepath.Join(s.sourceDir(SourceACME), name))
	if errors.Is(err, fs.ErrNotExist) {
		return nil
	}
	if err != nil {
		return err
	}
	return json.Unmarshal(data, v)
}

func (s *Store) saveJSON(name string, v any) error {
	data, err := json.MarshalIndent(v, "", "  ")
	if err != nil {
		return err
	}
	dir := s.sourceDir(SourceACME)
	if err := mkdirPrivate(dir); err != nil {
		return err
	}
	return writeAtomic(filepath.Join(dir, name), append(data, '\n'), 0o600)
}

// writeAtomic writes data to a file beside path, flushes it and renames it
// over path, so a reader sees the old file or the whole new one.
func writeAtomic(path string, data []byte, perm fs.FileMode) error {
	tmp, err := os.CreateTemp(filepath.Dir(path), "."+filepath.Base(path)+".*")
	if err != nil {
		return fmt.Errorf("write %s: %w", path, err)
	}
	name := tmp.Name()
	_, werr := tmp.Write(data)
	serr := tmp.Sync()
	cerr := tmp.Close()
	if err := errors.Join(werr, serr, cerr, os.Chmod(name, perm)); err != nil {
		os.Remove(name)
		return fmt.Errorf("write %s: %w", path, err)
	}
	if err := os.Rename(name, path); err != nil {
		os.Remove(name)
		return fmt.Errorf("write %s: %w", path, err)
	}
	return nil
}
