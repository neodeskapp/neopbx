package clock

import (
	"sync"
	"testing"
	"time"
)

var start = time.Date(2026, 12, 5, 9, 0, 0, 0, time.UTC)

func TestManualTimersFireInDeadlineOrderWithTheirOwnTime(t *testing.T) {
	m := NewManual(start)
	var got []string
	var at []time.Time
	m.AfterFunc(3*time.Second, func() { got = append(got, "c"); at = append(at, m.Now()) })
	m.AfterFunc(1*time.Second, func() { got = append(got, "a"); at = append(at, m.Now()) })
	m.AfterFunc(1*time.Second, func() { got = append(got, "b"); at = append(at, m.Now()) })
	m.AfterFunc(10*time.Second, func() { got = append(got, "late") })

	m.Advance(5 * time.Second)

	if want := []string{"a", "b", "c"}; !equal(got, want) {
		t.Fatalf("fired %v, want %v", got, want)
	}
	if !at[0].Equal(start.Add(time.Second)) || !at[2].Equal(start.Add(3*time.Second)) {
		t.Errorf("callbacks saw times %v", at)
	}
	if !m.Now().Equal(start.Add(5 * time.Second)) {
		t.Errorf("clock at %v after Advance", m.Now())
	}
	if m.Waiting() != 1 {
		t.Errorf("%d timers wait, want 1", m.Waiting())
	}
}

func TestManualTimerMadeInACallbackFiresInTheSameStep(t *testing.T) {
	m := NewManual(start)
	var fired []time.Duration
	m.AfterFunc(time.Second, func() {
		fired = append(fired, m.Now().Sub(start))
		m.AfterFunc(2*time.Second, func() { fired = append(fired, m.Now().Sub(start)) })
	})
	m.Advance(4 * time.Second)
	if len(fired) != 2 || fired[0] != time.Second || fired[1] != 3*time.Second {
		t.Fatalf("fired at %v, want [1s 3s]", fired)
	}
}

func TestManualStopAndReset(t *testing.T) {
	m := NewManual(start)
	n := 0
	tm := m.AfterFunc(time.Second, func() { n++ })
	if !tm.Stop() {
		t.Fatal("Stop of a waiting timer returned false")
	}
	if tm.Stop() {
		t.Fatal("second Stop returned true")
	}
	m.Advance(2 * time.Second)
	if n != 0 {
		t.Fatal("stopped timer fired")
	}
	tm.Reset(time.Second)
	m.Advance(999 * time.Millisecond)
	if n != 0 {
		t.Fatal("reset timer fired early")
	}
	m.Advance(time.Millisecond)
	if n != 1 {
		t.Fatalf("reset timer fired %d times, want 1", n)
	}
}

func TestManualChannelTimerAndTicker(t *testing.T) {
	m := NewManual(start)
	tm := m.NewTimer(time.Second)
	select {
	case <-tm.C():
		t.Fatal("timer fired before the clock moved")
	default:
	}
	m.Advance(time.Second)
	select {
	case got := <-tm.C():
		if !got.Equal(start.Add(time.Second)) {
			t.Errorf("timer sent %v", got)
		}
	default:
		t.Fatal("timer did not fire")
	}

	tk := m.NewTicker(time.Second)
	defer tk.Stop()
	for i := range 3 {
		m.Advance(time.Second)
		select {
		case <-tk.C():
		default:
			t.Fatalf("ticker did not tick in second %d", i+1)
		}
	}
	if _, ok := m.Next(); !ok {
		t.Error("ticker no longer waits")
	}
}

func TestManualIsSafeFromSeveralGoroutines(t *testing.T) {
	m := NewManual(start)
	var mu sync.Mutex
	n := 0
	var wg sync.WaitGroup
	for range 8 {
		wg.Add(1)
		go func() {
			defer wg.Done()
			for range 50 {
				m.AfterFunc(time.Millisecond, func() { mu.Lock(); n++; mu.Unlock() })
				m.Advance(time.Millisecond)
			}
		}()
	}
	wg.Wait()
	m.Advance(time.Second)
	if n != 400 {
		t.Fatalf("%d callbacks ran, want 400", n)
	}
}

func TestRealClockTimerFires(t *testing.T) {
	c := Real()
	done := make(chan struct{})
	c.AfterFunc(time.Millisecond, func() { close(done) })
	select {
	case <-done:
	case <-time.After(5 * time.Second):
		t.Fatal("real AfterFunc did not fire")
	}
	if c.Now().IsZero() {
		t.Fatal("real Now is zero")
	}
}

func equal(a, b []string) bool {
	if len(a) != len(b) {
		return false
	}
	for i := range a {
		if a[i] != b[i] {
			return false
		}
	}
	return true
}
