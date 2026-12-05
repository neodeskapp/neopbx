package gate

import "testing"

func TestEveryGateIsClosed(t *testing.T) {
	if HidePoweredBy() {
		t.Fatal("HidePoweredBy is open without a test opening it")
	}
}

func TestOpenHidePoweredByLastsForTheTest(t *testing.T) {
	t.Run("open", func(t *testing.T) {
		OpenHidePoweredBy(t)
		if !HidePoweredBy() {
			t.Fatal("the gate did not open")
		}
	})
	if HidePoweredBy() {
		t.Fatal("the gate stayed open after the test that opened it")
	}
}
