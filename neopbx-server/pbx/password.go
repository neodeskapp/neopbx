package pbx

import (
	"crypto/rand"
	"encoding/hex"
	"errors"
	"fmt"
	"io/fs"
	"os"
	"path/filepath"
	"strings"
)

// ARIPasswordFile is the file in the data folder that holds the password
// of Asterisk's ARI user.
const ARIPasswordFile = "ari-password"

// LoadARIPassword returns the ARI password kept in dataDir, and makes it
// (64 hex characters from the system's random source, mode 0600) when the
// file does not exist yet. The password goes into ari.conf and nowhere
// else: no log, no answer, no error names it.
func LoadARIPassword(dataDir string) (string, error) {
	path := filepath.Join(dataDir, ARIPasswordFile)
	if b, err := os.ReadFile(path); err == nil {
		if p := strings.TrimSpace(string(b)); len(p) >= 32 && !strings.ContainsAny(p, " \t\r\n") {
			return p, nil
		}
		return "", fmt.Errorf("%s does not hold a password of at least 32 characters: remove it and a new one is made", path)
	} else if !errors.Is(err, fs.ErrNotExist) {
		return "", err
	}
	raw := make([]byte, 32)
	if _, err := rand.Read(raw); err != nil {
		return "", err
	}
	password := hex.EncodeToString(raw)
	f, err := os.OpenFile(path, os.O_WRONLY|os.O_CREATE|os.O_EXCL, 0o600)
	if err != nil {
		if errors.Is(err, fs.ErrExist) {
			return LoadARIPassword(dataDir)
		}
		return "", err
	}
	if _, err := f.WriteString(password + "\n"); err != nil {
		f.Close()
		_ = os.Remove(path)
		return "", err
	}
	if err := f.Close(); err != nil {
		_ = os.Remove(path)
		return "", err
	}
	return password, nil
}
