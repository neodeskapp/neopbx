package backup

import (
	"errors"
	"fmt"
	"os"
	"path/filepath"

	"golang.org/x/sys/unix"
)

// LockFile is the file in the data folder a running server holds a lock
// on, so a restore cannot swap its files under it.
const LockFile = ".lock"

// ErrLocked is the error when another process holds the lock: a server
// runs on the data folder, or a restore does.
var ErrLocked = errors.New("another NeoPBX process uses the data folder")

// Lock is a lock on the data folder.
type Lock struct{ f *os.File }

// LockDataDir takes the data folder's lock without waiting: shared for a
// running server, exclusive for a restore. ErrLocked when a process holds
// it the other way.
func LockDataDir(dataDir string, exclusive bool) (*Lock, error) {
	if err := os.MkdirAll(dataDir, 0o750); err != nil {
		return nil, err
	}
	f, err := os.OpenFile(filepath.Join(dataDir, LockFile), os.O_RDWR|os.O_CREATE, 0o600)
	if err != nil {
		return nil, err
	}
	l := &Lock{f: f}
	if err := l.take(exclusive); err != nil {
		f.Close()
		return nil, err
	}
	return l, nil
}

func (l *Lock) take(exclusive bool) error {
	how := unix.LOCK_SH
	if exclusive {
		how = unix.LOCK_EX
	}
	if err := unix.Flock(int(l.f.Fd()), how|unix.LOCK_NB); err != nil {
		if errors.Is(err, unix.EWOULDBLOCK) {
			return ErrLocked
		}
		return fmt.Errorf("lock the data folder: %w", err)
	}
	return nil
}

// Share turns an exclusive lock into a shared one: the server applied a
// pending restore and runs on.
func (l *Lock) Share() error { return l.take(false) }

// Release gives the lock up.
func (l *Lock) Release() {
	if l == nil || l.f == nil {
		return
	}
	_ = unix.Flock(int(l.f.Fd()), unix.LOCK_UN)
	_ = l.f.Close()
	l.f = nil
}
