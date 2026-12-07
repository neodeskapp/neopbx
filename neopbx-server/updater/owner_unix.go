//go:build unix

package updater

import (
	"os"
	"syscall"
)

// giveFolderOwner gives f the owner and group of dir when root runs this;
// for any other account it does nothing.
func giveFolderOwner(f *os.File, dir string) error {
	if os.Geteuid() != 0 {
		return nil
	}
	info, err := os.Stat(dir)
	if err != nil {
		return err
	}
	st, ok := info.Sys().(*syscall.Stat_t)
	if !ok {
		return nil
	}
	return f.Chown(int(st.Uid), int(st.Gid))
}
