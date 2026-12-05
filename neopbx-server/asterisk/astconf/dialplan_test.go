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

func TestFailsafeWithoutEmergencyTrunkRefusesEverything(t *testing.T) {
	cfg := sampleConfig()
	cfg.Emergency.TrunkID = ""
	cfg.Devices[2].EmergencyTrunkID = ""
	got := extensionsOf(t, cfg)
	if strings.Contains(got, "["+FailsafeEmergencyContext+"]") {
		t.Error("an emergency context without an emergency trunk")
	}
	if strings.Contains(got, "exten => 112,") {
		t.Error("112 has a route without an emergency trunk")
	}
	if !strings.Contains(got, "exten => "+anyNumber+",1,Hangup(34)") {
		t.Error("the failsafe does not refuse other numbers")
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
		if !strings.Contains(got, "exten => "+n+",1,Set("+EmergencyTrunkVar+"=${IF(") {
			t.Errorf("%s has no emergency route", n)
		}
	}
	if !strings.Contains(got, `?trk-t1:${`+EmergencyTrunkVar+`})`) || !strings.Contains(got, "Dial(PJSIP/${EXTEN}@${"+EmergencyTrunkVar+"})") {
		t.Error("emergency calls do not go out through the emergency trunk")
	}
	for alias, n := range map[string]string{"0110": "110", "0112": "112"} {
		if !strings.Contains(got, "exten => "+alias+",1,Goto("+FailsafeEmergencyContext+","+n+",1)") {
			t.Errorf("%s does not reach %s", alias, n)
		}
	}
	if !strings.Contains(got, "Set(NPBX_EMERGENCY_CALLERID=+49305550100)") {
		t.Error("the server's emergency caller ID is not the fallback")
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

func TestDevicesWithoutOwnEmergencyCallerIDGetTheServers(t *testing.T) {
	files, err := Render(sampleConfig())
	if err != nil {
		t.Fatal(err)
	}
	vars := map[string][]string{}
	for _, l := range parseConf(t, files[FilePJSIPDevices]) {
		if l.Name == "set_var" {
			vars[l.Section] = append(vars[l.Section], l.Value)
		}
	}
	// d1a2 has its own caller ID, w9c8 too; d2b3 has its department's
	// trunk and caller ID. A device without either gets the server's.
	if got := vars["dev-d2b3"]; len(got) != 2 || got[0] != EmergencyCallerIDVar+"=+493023125001" || got[1] != EmergencyTrunkVar+"=trk-t4" {
		t.Fatalf("dev-d2b3 set_var: %v", got)
	}
	cfg := sampleConfig()
	cfg.Devices[2].EmergencyCallerID = ""
	cfg.Devices[2].EmergencyTrunkID = ""
	files, err = Render(cfg)
	if err != nil {
		t.Fatal(err)
	}
	vars = map[string][]string{}
	for _, l := range parseConf(t, files[FilePJSIPDevices]) {
		if l.Name == "set_var" {
			vars[l.Section] = append(vars[l.Section], l.Value)
		}
	}
	if got := vars["dev-d2b3"]; len(got) != 1 || got[0] != EmergencyCallerIDVar+"=+49305550100" {
		t.Fatalf("dev-d2b3 set_var without its own: %v", got)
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
