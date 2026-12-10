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
	if !strings.Contains(got, "exten => "+anyNumber+",1,Set("+dialledVar) || !strings.Contains(got, " same => n,Hangup(34)") {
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
	// Every form of the number plan, none kept here by hand.
	for alias, n := range map[string]string{"0110": "110", "0112": "112", "+49112": "112", "+490112": "112",
		"0049110": "110", "00490112": "112", "+112": "112", "00112": "112", "#31#112": "112", "*31#+49110": "110"} {
		if !strings.Contains(got, "exten => "+alias+",1,Goto("+FailsafeEmergencyContext+","+n+",1)") {
			t.Errorf("%s does not reach %s", alias, n)
		}
	}
	if strings.Contains(got, "exten => 49112,") {
		t.Error("49112, a local number with an area code, reaches the emergency context")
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

func TestHintsGoIntoTheirDepartmentAndScopesIncludeOnlyTheirs(t *testing.T) {
	cfg := sampleConfig()
	cfg.Hints = append(cfg.Hints, Hint{Extension: "300", DeviceIDs: []string{"d2b3"}, Department: "3"})
	cfg.SubscribeScopes = append(cfg.SubscribeScopes, SubscribeScope{ID: "s2", Departments: []string{"3"}})
	got := extensionsOf(t, cfg)
	section := func(name string) string {
		i := strings.Index(got, "["+name+"]\n")
		if i < 0 {
			t.Fatalf("no context %s in:\n%s", name, got)
		}
		rest := got[i+len(name)+3:]
		if j := strings.Index(rest, "\n["); j >= 0 {
			rest = rest[:j]
		}
		return rest
	}
	if s := section("neopbx-hints-d3"); !strings.Contains(s, "exten => 300,hint,PJSIP/dev-d2b3") || strings.Contains(s, "exten => 100,") {
		t.Errorf("department 3 holds:\n%s", s)
	}
	if s := section("neopbx-hints-d2"); !strings.Contains(s, "exten => 100,hint,PJSIP/dev-d1a2&PJSIP/dev-w9c8&Stasis:ext-100,CustomPresence:100") {
		t.Errorf("department 2 holds:\n%s", s)
	}
	if s := section("neopbx-blf-s2"); !strings.Contains(s, "include => neopbx-hints-d3") || strings.Contains(s, "neopbx-hints-d2") {
		t.Errorf("scope s2 includes:\n%s", s)
	}
	if s := section("neopbx-blf-s1"); !strings.Contains(s, "include => neopbx-hints-d2") || !strings.Contains(s, "include => neopbx-hints-d3") {
		t.Errorf("scope s1 includes:\n%s", s)
	}
	if s := section(HintContext); strings.Contains(s, "exten => 300,") || strings.Contains(s, "exten => 100,") {
		t.Errorf("the general hint context holds department hints:\n%s", s)
	}
	files, err := Render(cfg)
	if err != nil {
		t.Fatal(err)
	}
	devs := string(files[FilePJSIPDevices])
	if !strings.Contains(devs, "subscribe_context = neopbx-blf-s1") || !strings.Contains(devs, "subscribe_context = "+HintContext) {
		t.Errorf("devices subscribe in the wrong contexts:\n%s", devs)
	}
}

func TestADeviceNeedsAKnownSubscribeScope(t *testing.T) {
	cfg := sampleConfig()
	cfg.Devices[0].SubscribeScope = "nope"
	cfg.SubscribeScopes = append(cfg.SubscribeScopes, SubscribeScope{ID: "s1"}, SubscribeScope{ID: "Bad", Departments: []string{"2", "2"}})
	err := Validate(cfg)
	for _, want := range []string{"devices[0].subscribe_scope", "subscribe_scopes[1].id", "subscribe_scopes[2].id", "subscribe_scopes[2].departments[1]"} {
		if err == nil || !strings.Contains(err.Error(), want) {
			t.Errorf("Validate did not refuse %s: %v", want, err)
		}
	}
}

func TestAHintWithoutDevicesFollowsTheCustomState(t *testing.T) {
	cfg := sampleConfig()
	cfg.Hints = append(cfg.Hints, Hint{Extension: "205", CustomState: true, Presence: true, Department: "2"})
	if got := extensionsOf(t, cfg); !strings.Contains(got, "exten => 205,hint,Stasis:ext-205,CustomPresence:205") {
		t.Errorf("no hint for 205 in:\n%s", got)
	}
	cfg.Hints[len(cfg.Hints)-1].CustomState = false
	if err := Validate(cfg); err == nil || !strings.Contains(err.Error(), "device_ids") {
		t.Errorf("a hint without devices and custom state passed: %v", err)
	}
}
