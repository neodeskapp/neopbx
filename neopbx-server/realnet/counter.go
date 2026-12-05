package realnet

import (
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"os"
	"time"
)

// ErrCapReached refuses a call once the day's test calls are used up.
var ErrCapReached = errors.New("realnet: the daily cap of test calls is reached")

// Counter counts the test calls of a day (UTC) in a file, so the cap
// holds across runs, also when two run at once.
type Counter struct {
	Path string
	Cap  int
	Now  func() time.Time
}

type counted struct {
	Day   string `json:"day"`
	Calls int    `json:"calls"`
}

func (c *Counter) today() string {
	now := time.Now
	if c.Now != nil {
		now = c.Now
	}
	return now().UTC().Format("2006-01-02")
}

// open opens the counter file locked for this process; close unlocks it.
func (c *Counter) open() (*os.File, counted, error) {
	f, err := os.OpenFile(c.Path, os.O_RDWR|os.O_CREATE, 0o600)
	if err != nil {
		return nil, counted{}, err
	}
	if err := lockFile(f); err != nil {
		f.Close()
		return nil, counted{}, err
	}
	st, err := f.Stat()
	if err != nil || st.Mode().Perm()&0o077 != 0 {
		f.Close()
		return nil, counted{}, fmt.Errorf("the counter %s may be read or written by others; run chmod 600 on it", c.Path)
	}
	raw, err := io.ReadAll(f)
	if err != nil {
		f.Close()
		return nil, counted{}, err
	}
	var n counted
	if len(raw) > 0 {
		if err := json.Unmarshal(raw, &n); err != nil {
			// A counter that does not read counts as full: better no call
			// than one over the cap.
			f.Close()
			return nil, counted{}, fmt.Errorf("the counter %s does not read (%v); remove it to start the count again", c.Path, err)
		}
	}
	if n.Day != c.today() {
		n = counted{Day: c.today()}
	}
	return f, n, nil
}

// Used returns the calls made today.
func (c *Counter) Used() (int, error) {
	if _, err := os.Lstat(c.Path); os.IsNotExist(err) {
		return 0, nil
	}
	f, n, err := c.open()
	if err != nil {
		return 0, err
	}
	defer f.Close()
	return n.Calls, nil
}

// Take counts one call, before it is dialled, and returns the calls of
// the day with it. It fails with ErrCapReached, and counts nothing, when
// the day's calls are used up.
func (c *Counter) Take() (int, error) {
	if c.Cap < 1 || c.Cap > MaxDailyCap {
		return 0, fmt.Errorf("realnet: a daily cap of %d is outside 1 to %d", c.Cap, MaxDailyCap)
	}
	f, n, err := c.open()
	if err != nil {
		return 0, err
	}
	defer f.Close()
	if n.Calls >= c.Cap {
		return n.Calls, ErrCapReached
	}
	n.Calls++
	data, _ := json.Marshal(n)
	if err := f.Truncate(0); err != nil {
		return 0, err
	}
	if _, err := f.WriteAt(append(data, '\n'), 0); err != nil {
		return 0, err
	}
	if err := f.Sync(); err != nil {
		return 0, err
	}
	return n.Calls, nil
}
