package pbx

import (
	"context"
	"reflect"
	"testing"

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
