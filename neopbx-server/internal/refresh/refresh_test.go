package refresh

import (
	"context"
	"errors"
	"sync"
	"sync/atomic"
	"testing"
	"time"
)

// source is a store whose reads a test can hold and fail.
type source struct {
	mu   sync.Mutex
	val  int
	err  error
	hold chan struct{}
}

func (s *source) load(ctx context.Context) (int, error) {
	s.mu.Lock()
	hold, v, err := s.hold, s.val, s.err
	s.mu.Unlock()
	if hold != nil {
		select {
		case <-hold:
		case <-ctx.Done():
			return 0, ctx.Err()
		}
	}
	return v, err
}

func (s *source) set(v int, err error, hold chan struct{}) {
	s.mu.Lock()
	s.val, s.err, s.hold = v, err, hold
	s.mu.Unlock()
}

func eventually(t *testing.T, what string, cond func() bool) {
	t.Helper()
	deadline := time.Now().Add(20 * time.Second)
	for !cond() {
		if time.Now().After(deadline) {
			t.Fatalf("timed out waiting for %s", what)
		}
		time.Sleep(2 * time.Millisecond)
	}
}

// With Run going a question never waits for the store: while a reading
// hangs, the last good one answers, and the new one is swapped in when it
// is complete (#383).
func TestAQuestionNeverWaitsForTheStore(t *testing.T) {
	src := &source{val: 1}
	c := New("test", src.load)
	ctx, cancel := context.WithCancel(context.Background())
	done := make(chan struct{})
	go func() { defer close(done); c.Run(ctx) }()
	t.Cleanup(func() { cancel(); <-done })
	eventually(t, "Run", func() bool { c.mu.Lock(); defer c.mu.Unlock(); return c.running })
	if v, err := c.Fresh(ctx); err != nil || v != 1 {
		t.Fatalf("first reading %d %v", v, err)
	}
	hold := make(chan struct{})
	src.set(2, nil, hold)
	reads := c.Reads()
	c.Invalidate()
	var answered atomic.Bool
	go func() {
		qctx, qcancel := context.WithTimeout(context.Background(), time.Second)
		defer qcancel()
		if v, err := c.Get(qctx); err == nil && v == 1 {
			answered.Store(true)
		}
	}()
	eventually(t, "an answer from the last reading", answered.Load)
	if c.Reads() != reads {
		t.Fatal("the reading finished although the store holds it")
	}
	close(hold)
	eventually(t, "the new reading", func() bool { v, _ := c.Get(ctx); return v == 2 })
}

// A failed reading keeps the last good one, and Run tries again.
func TestAFailedReadingKeepsTheLastOne(t *testing.T) {
	src := &source{val: 1}
	c := New("test", src.load)
	if v, err := c.Get(context.Background()); err != nil || v != 1 {
		t.Fatalf("without Run: %d %v", v, err)
	}
	src.set(5, errors.New("database down"), nil)
	c.Invalidate()
	if v, err := c.Get(context.Background()); err != nil || v != 1 {
		t.Fatalf("after a failed reading: %d %v", v, err)
	}
	src.set(5, nil, nil)
	ctx, cancel := context.WithCancel(context.Background())
	done := make(chan struct{})
	go func() { defer close(done); c.Run(ctx) }()
	t.Cleanup(func() { cancel(); <-done })
	if v, err := c.Fresh(ctx); err != nil || v != 5 {
		t.Fatalf("after the store is back: %d %v", v, err)
	}
}
