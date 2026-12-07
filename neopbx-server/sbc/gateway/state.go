// Package gateway is the remote site gateway, neopbx-sbc (docs/sbc.md): it
// pairs with the server once, keeps the tunnel up, and serves the site's
// phones on the LAN: SIP and audio through the tunnel, provisioning
// connections passed through unread, and SIP plug and play.
package gateway

import (
	"encoding/json"
	"errors"
	"fmt"
	"io/fs"
	"os"
	"path/filepath"

	"github.com/neodeskapp/neopbx/neopbx-server/sbc"
)

// StateFile is the gateway's state in its folder.
const StateFile = "state.json"

// State is what the gateway keeps between starts: where the server is,
// its secret, the pins of the server's certificate and the last settings.
// The file holds the secret, so it is 0600 in a folder of 0700.
type State struct {
	// Server is the console's address, https://pbx.example.com.
	Server     string       `json:"server"`
	SiteID     string       `json:"site_id"`
	SiteName   string       `json:"site_name"`
	Secret     string       `json:"secret"`
	TunnelPort int          `json:"tunnel_port"`
	Pins       []string     `json:"pins"`
	Settings   sbc.Settings `json:"settings"`
}

// ErrNotPaired is a folder without state.
var ErrNotPaired = errors.New("the gateway is not paired: run neopbx-sbc pair first")

// LoadState reads the state; a file that others may read is refused.
func LoadState(dir string) (State, error) {
	var s State
	path := filepath.Join(dir, StateFile)
	info, err := os.Stat(path)
	if errors.Is(err, fs.ErrNotExist) {
		return s, ErrNotPaired
	}
	if err != nil {
		return s, err
	}
	if info.Mode().Perm()&0o077 != 0 {
		return s, fmt.Errorf("%s may be read by others (mode %o): chmod 600 %s", path, info.Mode().Perm(), path)
	}
	b, err := os.ReadFile(path)
	if err != nil {
		return s, err
	}
	if err := json.Unmarshal(b, &s); err != nil {
		return s, fmt.Errorf("%s: %w", path, err)
	}
	if s.Server == "" || s.Secret == "" {
		return s, ErrNotPaired
	}
	return s, nil
}

// SaveState writes the state through a temporary file, 0600 in a folder
// of 0700.
func SaveState(dir string, s State) error {
	if err := os.MkdirAll(dir, 0o700); err != nil {
		return err
	}
	if err := os.Chmod(dir, 0o700); err != nil {
		return err
	}
	b, err := json.MarshalIndent(s, "", "  ")
	if err != nil {
		return err
	}
	tmp, err := os.CreateTemp(dir, ".state-*")
	if err != nil {
		return err
	}
	defer os.Remove(tmp.Name())
	if err := tmp.Chmod(0o600); err != nil {
		tmp.Close()
		return err
	}
	if _, err := tmp.Write(append(b, '\n')); err != nil {
		tmp.Close()
		return err
	}
	if err := tmp.Sync(); err != nil {
		tmp.Close()
		return err
	}
	if err := tmp.Close(); err != nil {
		return err
	}
	return os.Rename(tmp.Name(), filepath.Join(dir, StateFile))
}
