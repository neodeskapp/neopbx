package meetings

import (
	"errors"
	"fmt"
	"testing"
	"time"
)

func (w *world) joinFrom(m *Meeting, ip, passcode string) error {
	_, err := w.svc.Join(w.ctx, m.Link, JoinRequest{Name: "Guest", Passcode: passcode, IP: ip})
	return err
}

// Wrong passcodes from many addresses slow a meeting down but never lock
// its real guests out (#580).
func TestWrongPasscodesFromEverywhereOnlySlowAMeetingDown(t *testing.T) {
	w := newWorld(t)
	anna := w.person("anna", w.department("Sales"), "user")
	m := w.instant(anna, Input{Passcode: str("4711")})
	wrong := 0
	for i := 0; i < 150; i++ {
		ip := fmt.Sprintf("198.51.100.%d", i%75+1)
		err := w.joinFrom(m, ip, "0000")
		switch {
		case errors.Is(err, ErrPasscodeWrong):
			wrong++
		case !errors.Is(err, ErrPasscodeAttempts):
			t.Fatalf("try %d: %v", i, err)
		}
		w.now = w.now.Add(time.Second)
	}
	// Once slowed down, every second try is too early.
	if wrong < 80 || wrong >= 150 {
		t.Fatalf("%d wrong passcodes counted of 150", wrong)
	}
	// Right after a wrong one the meeting waits two seconds, then a
	// guest with the right passcode comes in.
	if err := w.joinFrom(m, "198.51.100.200", "0000"); err != nil && !errors.Is(err, ErrPasscodeWrong) && !errors.Is(err, ErrPasscodeAttempts) {
		t.Fatal(err)
	}
	w.now = w.now.Add(2 * time.Second)
	if err := w.joinFrom(m, "203.0.113.5", "4711"); err != nil {
		t.Fatalf("a real guest after the flood: %v", err)
	}
}

// An IPv6 network /64 counts as one address, and the table of counts
// stays bounded however many addresses try (#580).
func TestPasscodeTriesCountPerNetworkAndTheirTableStaysBounded(t *testing.T) {
	w := newWorld(t)
	anna := w.person("anna", w.department("Sales"), "user")
	m := w.instant(anna, Input{Passcode: str("4711")})
	for i := 1; i <= attemptsPerAddress; i++ {
		if err := w.joinFrom(m, fmt.Sprintf("2001:db8:1:2::%x", i), "0000"); !errors.Is(err, ErrPasscodeWrong) {
			t.Fatalf("try %d: %v", i, err)
		}
		w.now = w.now.Add(2 * time.Second)
	}
	if err := w.joinFrom(m, "2001:db8:1:2:ffff::1", "4711"); !errors.Is(err, ErrPasscodeAttempts) {
		t.Fatalf("another address of the same /64: %v", err)
	}
	if err := w.joinFrom(m, "2001:db8:1:3::1", "4711"); err != nil {
		t.Fatalf("another /64: %v", err)
	}

	for i := 0; i < maxAttemptKeys+500; i++ {
		w.svc.allowAttempt(m.Link, fmt.Sprintf("2001:db8:%x:%x::1", i/65536, i%65536), true)
	}
	w.svc.mu.Lock()
	n := len(w.svc.attempts)
	w.svc.mu.Unlock()
	if n > maxAttemptKeys {
		t.Fatalf("%d entries in the table of tries, at most %d", n, maxAttemptKeys)
	}
}

func TestPasscodesCompareWhole(t *testing.T) {
	for _, c := range []struct {
		got, want string
		same      bool
	}{{"4711", "4711", true}, {"471", "4711", false}, {"47110", "4711", false}, {"", "4711", false}, {"0000", "4711", false}} {
		if sameCode(c.got, c.want) != c.same {
			t.Errorf("sameCode(%q, %q) = %v", c.got, c.want, !c.same)
		}
	}
}
