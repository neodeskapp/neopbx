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
		if !strings.Contains(got, "exten => "+n+",1,GotoIf(") {
			t.Errorf("%s has no emergency route", n)
		}
	}
	if !strings.Contains(got, "Dial(PJSIP/${EXTEN}@trk-t1)") {
		t.Error("emergency calls do not go out through the emergency trunk")
	}
	if !strings.Contains(got, "Set(NEOPBX_EMERGENCY_CALLERID=+49305550100)") {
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
	var d2b3 []confLine
	for _, l := range parseConf(t, files[FilePJSIPDevices]) {
		if l.Section == "dev-d2b3" && l.Name == "set_var" {
			d2b3 = append(d2b3, l)
		}
	}
	if len(d2b3) != 1 || d2b3[0].Value != EmergencyCallerIDVar+"=+49305550100" {
		t.Fatalf("dev-d2b3 set_var: %v", d2b3)
	}
}
