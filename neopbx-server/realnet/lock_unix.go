//go:build unix

package realnet

import (
	"os"
	"syscall"
)

// lockFile takes an exclusive lock on f until it is closed.
func lockFile(f *os.File) error { return syscall.Flock(int(f.Fd()), syscall.LOCK_EX) }

// ownedByMe refuses a file another user owns.
func ownedByMe(st os.FileInfo) error {
	if sys, ok := st.Sys().(*syscall.Stat_t); ok && int(sys.Uid) != os.Getuid() {
		return errOtherOwner
	}
	return nil
}
