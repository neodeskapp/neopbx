package pbx

import (
	"context"
	"reflect"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/live"
)

// While a connection test holds a trunk, the engine keeps using it and the
// live listener hears that the test runs and nothing of the drop the
// test's own sign-in causes; when the hold ends, it hears what Asterisk
// says then.
func TestAHeldTrunkIsNoOutage(t *testing.T) {
	ctrl := &commandControl{answers: map[string]string{
		"pjsip show registrations": " trk-1/sip:sip.example.net   trk-1   Unregistered   (exp. 4s)\n" +
			" trk-2/sip:sip.example.org   trk-2   Rejected   (exp. 300s)\n",
	}}
	rec := &liveRecorder{devices: map[string]bool{}, trunks: map[string]live.Registration{}}
	s := NewControlOnly(ctrl, rec)
	ctx := context.Background()

	release := s.HoldTrunk("trk-1")
	again := s.HoldTrunk("trk-1")
	reg, err := s.RegistrationNow(ctx, "trk-1")
	if err != nil || reg != (RegistrationLine{Known: true, Status: "Unregistered", Next: 4}) {
		t.Fatalf("registration %+v %v", reg, err)
	}
	if s.trunkDown("1") {
		t.Error("the engine skips a trunk under test")
	}
	if !s.trunkDown("2") {
		t.Error("the engine uses a trunk that is down and not under test")
	}
	if _, heard := rec.trunk("trk-1"); heard {
		t.Error("the live listener heard the test's drop")
	}
	if _, heard := rec.trunk("trk-2"); !heard {
		t.Error("the live listener heard nothing of the other trunk")
	}
	again()
	if !s.underTest("trk-1") {
		t.Error("the first hold ended with the second")
	}
	ctrl.setAnswer("pjsip show registrations", " trk-1/sip:sip.example.net   trk-1   Registered   (exp. 3590s)\n")
	if _, err := s.RegistrationNow(ctx, "trk-1"); err != nil {
		t.Fatal(err)
	}
	release()
	release()
	if got, heard := rec.trunk("trk-1"); !heard || got.Status != "Registered" {
		t.Errorf("after the test the listener heard %+v (%v)", got, heard)
	}
	rec.mu.Lock()
	testing := rec.testing["trk-1"]
	rec.mu.Unlock()
	if !reflect.DeepEqual(testing, []bool{true, false}) {
		t.Errorf("the listener heard the test start and end as %v", testing)
	}
}

func TestRegistrationAndContactLinesAreRead(t *testing.T) {
	regs := ParseRegistrationLines(" <Registration/ServerURI..............................>  <Auth....................>  <Status.......>\n" +
		"==========================================================================================\n" +
		" trk-1/sip:sip.example.net:5060                        trk-1                       Registered       (exp. 3585s)\n" +
		" trk-2/sip:sip.example.org                             trk-2                       Rejected         (exp. 12s ago)\n" +
		" trk-3/sip:sip.example.com                             n/a                         Unregistered     (exp. 0s)\n")
	want := map[string]RegistrationLine{
		"trk-1": {Known: true, Status: "Registered", Next: 3585},
		"trk-2": {Known: true, Status: "Rejected", Next: -12},
		"trk-3": {Known: true, Status: "Unregistered"},
	}
	if !reflect.DeepEqual(regs, want) {
		t.Errorf("registrations %+v", regs)
	}
	contacts := ParseContactLines(contactsOutput)
	if c := contacts["trk-2"]; c != (Contact{Known: true, Status: "Avail", RTT: "12.430"}) {
		t.Errorf("trk-2 %+v", c)
	}
	if c := contacts["trk-1"]; c.Status != "NonQual" {
		t.Errorf("trk-1 %+v", c)
	}
}

// scriptControl answers "pjsip show registrations" from a script, one
// answer per look (the last one stays), and counts the sign-ins sent.
type scriptControl struct {
	commandControl
	looks []string
	sent  int
}

func (c *scriptControl) Command(ctx context.Context, command string) (string, error) {
	c.mu.Lock()
	switch command {
	case "pjsip show registrations":
		answer := c.looks[0]
		if len(c.looks) > 1 {
			c.looks = c.looks[1:]
		}
		c.mu.Unlock()
		return answer, nil
	case "pjsip send register trk-1":
		c.sent++
	}
	c.mu.Unlock()
	return c.commandControl.Command(ctx, command)
}

func registration(status, exp string) string {
	return " trk-1/sip:sip.example.net   trk-1   " + status + "   (exp. " + exp + ")\n"
}

// After a sign-in that got no answer, the watch sends it again while
// Asterisk shows it overdue (it dropped it, #898), not while it is still
// due, and stops once Asterisk has the provider's answer, also a refusal
// with its own retry, or after a few sends.
func TestWatchRegistrationSendsADroppedSignInAgain(t *testing.T) {
	for _, c := range []struct {
		name  string
		looks []string
		sends int
		steps int
	}{
		{"dropped, then answered", []string{registration("Unregistered", "30s ago"), registration("Unregistered", "4s"),
			registration("Unregistered", "2s ago"), registration("Registered", "118s")}, 1, 3},
		{"due in a few seconds", []string{registration("Registered", "9s"), registration("Unregistered", "3s"),
			registration("Registered", "119s")}, 0, 2},
		{"refused, Asterisk retries", []string{registration("Rejected", "300s")}, 0, 0},
		{"dropped every time", []string{registration("Unregistered", "40s ago")}, 5, 0},
	} {
		ctrl := &scriptControl{looks: c.looks}
		s := NewControlOnly(ctrl, nil)
		steps := 0
		s.watchRegistration(context.Background(), "trk-1", func(time.Duration) bool { steps++; return true })
		if ctrl.sent != c.sends {
			t.Errorf("%s: %d sign-ins sent, want %d", c.name, ctrl.sent, c.sends)
		}
		if c.steps > 0 && steps != c.steps {
			t.Errorf("%s: %d steps, want %d", c.name, steps, c.steps)
		}
		if steps > int(registrationWatchFor/registrationWatchEvery) {
			t.Errorf("%s: the watch went on for %d steps", c.name, steps)
		}
	}
}

// One watch runs per trunk, and the service's end ends it.
func TestWatchRegistrationRunsOncePerTrunk(t *testing.T) {
	ctrl := &scriptControl{looks: []string{registration("Unregistered", "1s")}}
	s := NewControlOnly(ctrl, nil)
	ctx, cancel := context.WithCancel(context.Background())
	s.life = ctx
	s.WatchRegistration("trk-1")
	s.WatchRegistration("trk-1")
	s.testMu.Lock()
	n := len(s.watching)
	s.testMu.Unlock()
	if n != 1 {
		t.Errorf("%d watches", n)
	}
	cancel()
	deadline := time.Now().Add(5 * time.Second)
	for {
		s.testMu.Lock()
		n = len(s.watching)
		s.testMu.Unlock()
		if n == 0 {
			break
		}
		if time.Now().After(deadline) {
			t.Fatal("the watch did not end with the service")
		}
		time.Sleep(10 * time.Millisecond)
	}
}
