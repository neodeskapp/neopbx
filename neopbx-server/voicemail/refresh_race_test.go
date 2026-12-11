package voicemail

import (
	"sync"
	"testing"
	"time"
)

// A refresh that read the settings before a change must not store them
// after a refresh that read the change: the menu would play the old
// settings until the next background step (#1154, #1166). Here a refresh
// stops right after it read the settings; the test changes a setting and
// refreshes while it waits, then lets it go on.
func TestARefreshNeverStoresOlderSettingsThanTheLastOne(t *testing.T) {
	h := newHarness(t)
	h.setSettings(func(s *Settings) { s.Callback = false })
	read := make(chan struct{})
	release := make(chan struct{})
	var once sync.Once
	h.svc.mu.Lock()
	h.svc.settingsRead = func() {
		first := false
		once.Do(func() { first = true })
		if first {
			close(read)
			<-release
		}
	}
	h.svc.mu.Unlock()
	stale := make(chan error, 1)
	go func() { stale <- h.svc.Refresh(h.ctx) }()
	<-read

	changed := make(chan struct{})
	go func() {
		defer close(changed)
		h.setSettings(func(s *Settings) { s.Callback = true })
	}()
	// The change's refresh either ends now (the stale one may then store
	// after it) or waits for the stale one to end first
	select {
	case <-changed:
	case <-time.After(500 * time.Millisecond):
	}
	close(release)
	if err := <-stale; err != nil {
		t.Fatal(err)
	}
	<-changed
	if !h.svc.current().settings.Callback {
		t.Fatal("the service holds call back off: a refresh that read the settings before the change stored them last")
	}
}
