package lines

import (
	"errors"
	"sync"
	"time"
)

// The refusals of a TestGate.
var (
	// ErrTestRunning: a test of the same line runs.
	ErrTestRunning = errors.New("lines: a test of this line runs")
	// ErrTestTooSoon: the line was tested a moment ago, or too many tests
	// run at once; TooSoon says when to try again.
	ErrTestTooSoon = errors.New("lines: too many tests")
)

// TooSoon is ErrTestTooSoon with the time to wait.
type TooSoon struct{ RetryAfter time.Duration }

func (e TooSoon) Error() string { return ErrTestTooSoon.Error() }
func (e TooSoon) Unwrap() error { return ErrTestTooSoon }

// TestGate lets one connection test of a line run at a time, a line be
// tested again only TestGap after its last test started, and at most
// TestsAtOnce tests run on the server at once: each test sends the
// line's sign-in again and holds a request for up to MaxTestTime.
type TestGate struct {
	// Now stands in for the clock in tests; nil takes the real one.
	Now func() time.Time

	mu      sync.Mutex
	running map[string]bool
	started map[string]time.Time
}

// TestGap is how long after a test of a line started the next may start.
const TestGap = 10 * time.Second

// TestsAtOnce is how many tests may run on the server at once.
const TestsAtOnce = 4

// Start lets a test of the line begin, or says why not. done ends it.
func (g *TestGate) Start(trunkID string) (done func(), err error) {
	now := time.Now
	if g.Now != nil {
		now = g.Now
	}
	g.mu.Lock()
	defer g.mu.Unlock()
	if g.running == nil {
		g.running, g.started = map[string]bool{}, map[string]time.Time{}
	}
	if g.running[trunkID] {
		return nil, ErrTestRunning
	}
	t := now()
	if last, ok := g.started[trunkID]; ok && t.Sub(last) < TestGap {
		return nil, TooSoon{RetryAfter: TestGap - t.Sub(last)}
	}
	if len(g.running) >= TestsAtOnce {
		return nil, TooSoon{RetryAfter: TestGap}
	}
	for id, at := range g.started {
		if t.Sub(at) >= TestGap && !g.running[id] {
			delete(g.started, id)
		}
	}
	g.running[trunkID], g.started[trunkID] = true, t
	var once sync.Once
	return func() {
		once.Do(func() {
			g.mu.Lock()
			delete(g.running, trunkID)
			g.mu.Unlock()
		})
	}, nil
}
