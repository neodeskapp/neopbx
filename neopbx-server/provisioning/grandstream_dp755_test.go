package provisioning

import (
	"context"
	"strconv"
	"strings"
	"testing"
	"time"
)

// TestADP755BindsEachAccountToItsHandset: on a DP755 the base's device is
// account 1 on handset 1, and handsets 4 and 10 get accounts 2 and 3, each
// ringing on its own handset only (DP755 1.0.3.27, Account N / Account
// Assignment). The accounts past the lines are off, without a password,
// and ring on no handset.
func TestADP755BindsEachAccountToItsHandset(t *testing.T) {
	e := newTestEnv(t)
	e.store.AddDevice(Device{ID: "20", DepartmentID: 1, Username: "dev-20", Password: "sip-pass-20", Name: "Carla Weber", Extension: "220", Enabled: true})
	e.store.AddDevice(Device{ID: "21", DepartmentID: 1, Username: "dev-21", Password: "sip-pass-21", Name: "Dana Roth", Extension: "221", Enabled: true})
	ph := e.phone("00005e005355", "grandstream-dp755", "17")
	ph.Handsets = []Handset{{Slot: 10, DeviceID: "21"}, {Slot: 4, DeviceID: "20"}}
	if err := e.store.UpdatePhone(context.Background(), ph); err != nil {
		t.Fatal(err)
	}
	ph = e.reload(ph.ID)
	files, err := e.svc.Preview(context.Background(), e.set, ph)
	if err != nil || len(files) != 1 {
		t.Fatalf("%v %v", files, err)
	}
	_, params := grandstreamParameters(t, []byte(files[0].Content))
	want := map[string]string{
		// Accounts 1 to 3: their own SIP settings blocks (the preview masks
		// the passwords)
		"P271": "1", "P35": "dev-17", "P34": "********",
		"P401": "1", "P404": "dev-20", "P406": "********",
		"P501": "1", "P504": "dev-21", "P506": "********",
		// Account 20 is off without a password
		"P31201": "0", "P31206": "",
		// Ringing mode: the handset itself
		"P27080": "1", "P27081": "4", "P27082": "10", "P27083": "103", "P27099": "103",
		// Handset names
		"P27020": "201", "P27023": "220", "P27029": "221",
	}
	for k, v := range want {
		if got := one(t, params, k); got != v {
			t.Errorf("%s = %q, want %q", k, got, v)
		}
	}
	// HS h of account a is P31700 + 20(h-1) + (a-1): exactly one per
	// account in use, none for the others
	ringsOn := map[int]int{1: 1, 2: 4, 3: 10}
	for a := 1; a <= 20; a++ {
		for h := 1; h <= 10; h++ {
			key := "P" + strconv.Itoa(31700+20*(h-1)+a-1)
			wantOn := "0"
			if ringsOn[a] == h {
				wantOn = "1"
			}
			if got := one(t, params, key); got != wantOn {
				t.Errorf("account %d on handset %d (%s) = %s, want %s", a, h, key, got, wantOn)
			}
		}
	}
	if len(params["P27021"]) != 0 {
		t.Error("a handset without a line got a name")
	}
	if len(params["P4300"]) != 0 || len(params["P4060"]) != 0 {
		t.Error("the DP755 got the DP750's handset or shared account settings")
	}
}

// TestADP755FetchesThroughTheGuard: the DP755's own file goes to its own
// header and MAC address only, and not to a new address after the window.
func TestADP755FetchesThroughTheGuard(t *testing.T) {
	e := newTestEnv(t)
	ph := e.phone("00005e005355", "grandstream-dp755", "17")
	file := "cfg00005e005355.xml"
	ua := "Grandstream DP755 1.0.3.27 00:00:5E:00:53:55"
	if got := e.get(e.own(ph, file, ua)); got.status != 200 || !strings.Contains(got.body, "<P34>sip-pass-17</P34>") {
		t.Fatalf("own file: %d (%s)", got.status, e.lastFetch().Reason)
	}
	if got := e.get(e.own(ph, file, strings.Replace(ua, "DP755", "DP752", 1))); got.status != 404 || e.lastFetch().Reason != ReasonUserAgent {
		t.Errorf("a DP752's header: %d (%s)", got.status, e.lastFetch().Reason)
	}
	if got := e.get(e.own(ph, file, strings.Replace(ua, "53:55", "53:56", 1))); got.status != 404 || e.lastFetch().Reason != ReasonMAC {
		t.Errorf("another MAC address: %d (%s)", got.status, e.lastFetch().Reason)
	}
	e.clock.Add(25 * time.Hour)
	late := e.own(ph, file, ua)
	late.Address = "198.51.100.7"
	if got := e.get(late); got.status != 404 || e.lastFetch().Reason != ReasonFirstContact {
		t.Errorf("a new address after the window: %d (%s)", got.status, e.lastFetch().Reason)
	}
}
