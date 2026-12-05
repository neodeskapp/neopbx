package astconf

import (
	"strings"
	"testing"
)

func extensionsOf(t *testing.T, cfg Config) string {
	t.Helper()
	files, err := Render(cfg)
	if err != nil {
		t.Fatal(err)
	}
	return string(files[FileExtensions])
}

func TestFailsafeWithoutEmergencyRouteRefusesEverything(t *testing.T) {
	cfg := sampleConfig()
	cfg.Emergency.Route = nil
	for i := range cfg.Devices {
		cfg.Devices[i].EmergencyRoute = nil
	}
	got := extensionsOf(t, cfg)
	if strings.Contains(got, "["+FailsafeEmergencyContext+"]") {
		t.Error("an emergency context without an emergency route")
	}
	if strings.Contains(got, "exten => 112,") {
		t.Error("112 has a route without an emergency route")
	}
	if !strings.Contains(got, "exten => "+anyNumber+",1,Hangup(34)") {
		t.Error("the failsafe does not refuse other numbers")
	}
}

// A department's own emergency route is enough for the failsafe: the
// server needs no emergency trunk for it (#238).
func TestFailsafeEmergencyWithOnlyADevicesRoute(t *testing.T) {
	cfg := sampleConfig()
	cfg.Emergency.Route = nil
	cfg.Devices[0].EmergencyRoute, cfg.Devices[1].EmergencyRoute = nil, nil
	if err := Validate(cfg); err != nil {
		t.Fatal(err)
	}
	got := extensionsOf(t, cfg)
	if !strings.Contains(got, "exten => 112,1,Goto("+FailsafeEmergencyContext+",${EXTEN},1)") {
		t.Fatal("112 does not reach the emergency context")
	}
	i := strings.Index(got, "["+FailsafeEmergencyContext+"]")
	if strings.Contains(got[i:], "Set("+EmergencyTrunkVar+"1=") {
		t.Error("a server route without trunks sets a trunk")
	}
}

func TestFailsafeEmergencyNumbersComeFromTheCountries(t *testing.T) {
	cfg := sampleConfig()
	cfg.Emergency.Numbers = []string{"19222"}
	got := extensionsOf(t, cfg)
	for _, n := range []string{"110", "112", "19222"} {
		if !strings.Contains(got, "exten => "+n+",1,Goto("+FailsafeEmergencyContext+",${EXTEN},1)") {
			t.Errorf("%s does not reach the emergency context", n)
		}
		if !strings.Contains(got, "exten => "+n+`,1,GotoIf($["${`+EmergencyTrunkVar+`1}" != ""]?route)`) {
			t.Errorf("%s has no emergency route", n)
		}
	}
	for alias, n := range map[string]string{"0110": "110", "0112": "112"} {
		if !strings.Contains(got, "exten => "+alias+",1,Goto("+FailsafeEmergencyContext+","+n+",1)") {
			t.Errorf("%s does not reach %s", alias, n)
		}
	}
}

// The server's route is the default of every device without its own, and
// the failsafe tries its trunks in turn until one answers.
func TestFailsafeEmergencyTriesEveryTrunkOfTheRoute(t *testing.T) {
	got := extensionsOf(t, sampleConfig())
	i := strings.Index(got, "exten => 112,1,")
	if i < 0 {
		t.Fatal("no emergency route for 112")
	}
	route := got[i:]
	route = route[:strings.Index(route, "(done),Hangup()")]
	for _, want := range []string{
		"Set(" + EmergencyTrunkVar + "1=trk-t1)",
		"Set(" + EmergencyCallerIDVar + "1=+49305550100)",
		"Set(" + EmergencyTrunkVar + "2=trk-t2)",
		"(next),Set(NPBX_TRUNK=${" + EmergencyTrunkVar + "${NPBX_HOP}})",
		`GotoIf($["${NPBX_TRUNK}" = ""]?none)`,
		"Set(CALLERID(num)=${" + EmergencyCallerIDVar + "${NPBX_HOP}})",
		"Set(CALLERID(num-pres)=allowed)",
		"Dial(PJSIP/${EXTEN}@${NPBX_TRUNK})",
		`GotoIf($["${DIALSTATUS}" = "ANSWER"]?done)`,
		"Set(NPBX_HOP=$[${NPBX_HOP} + 1])",
		"Goto(next)",
		"(none),Hangup(34)",
	} {
		if !strings.Contains(route, want) {
			t.Errorf("the route of 112 lacks %s:\n%s", want, route)
		}
	}
	// The second trunk has no caller ID of its own: none is set for it.
	if strings.Contains(route, EmergencyCallerIDVar+"2=") {
		t.Error("a caller ID for a hop without one")
	}
}

func TestFailsafeWithoutFallbackRefusesInbound(t *testing.T) {
	cfg := sampleConfig()
	cfg.InboundFallback = InboundFallback{}
	got := extensionsOf(t, cfg)
	i := strings.Index(got, "["+FailsafeInboundContext+"]")
	if i < 0 {
		t.Fatal("no inbound failsafe context")
	}
	if !strings.Contains(got[i:], "exten => s,1,Hangup(34)") {
		t.Errorf("inbound failsafe without a fallback:\n%s", got[i:])
	}
}

func TestDevicesWithTheirOwnEmergencyRouteSetIt(t *testing.T) {
	vars := func(cfg Config) map[string][]string {
		files, err := Render(cfg)
		if err != nil {
			t.Fatal(err)
		}
		out := map[string][]string{}
		for _, l := range parseConf(t, files[FilePJSIPDevices]) {
			if l.Name == "set_var" {
				out[l.Section] = append(out[l.Section], l.Value)
			}
		}
		return out
	}
	// d2b3's department has its own trunk first, then the server's.
	got := vars(sampleConfig())["dev-d2b3"]
	want := []string{EmergencyTrunkVar + "1=trk-t4", EmergencyCallerIDVar + "1=+493023125001",
		EmergencyTrunkVar + "2=trk-t1", EmergencyCallerIDVar + "2=+493023125001"}
	if strings.Join(got, " ") != strings.Join(want, " ") {
		t.Fatalf("dev-d2b3 set_var: %v, want %v", got, want)
	}
	// Without a route of its own a device sets nothing and takes the
	// server's in the dialplan.
	cfg := sampleConfig()
	cfg.Devices[2].EmergencyRoute = nil
	if got := vars(cfg)["dev-d2b3"]; len(got) != 0 {
		t.Fatalf("dev-d2b3 set_var without a route: %v", got)
	}
}
