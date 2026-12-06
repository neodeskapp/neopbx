package hotdesk

import (
	"sync"
	"testing"
	"time"
)

// The engine starts a phone's write while a test may be waiting for the
// ones before (the race detector refuses that with a sync.WaitGroup), and
// Wait returns only once every started write is done.
func TestWaitTakesWritesThatStartWhileItWaits(t *testing.T) {
	var engine sync.WaitGroup
	for i := 0; i < 50; i++ {
		engine.Add(1)
		go func() {
			defer engine.Done()
			writeStarted()
			time.Sleep(time.Millisecond)
			writeDone()
		}()
		Wait()
	}
	engine.Wait()
	writeStarted()
	done := make(chan struct{})
	go func() { Wait(); close(done) }()
	select {
	case <-done:
		t.Fatal("Wait returned while a write was running")
	case <-time.After(50 * time.Millisecond):
	}
	writeDone()
	select {
	case <-done:
	case <-time.After(5 * time.Second):
		t.Fatal("Wait did not return after the last write")
	}
}
