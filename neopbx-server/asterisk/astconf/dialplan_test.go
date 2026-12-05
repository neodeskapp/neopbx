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
