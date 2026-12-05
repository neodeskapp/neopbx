package calls

import (
	"strings"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/astconf"
)

func TestTrunksOutsideTheSandboxAreRefused(t *testing.T) {
	sim := "192.168.48.3"
	ok := astconf.Defaults()
	ok.Trunks = []astconf.Trunk{{ID: "addr", Host: sim}, {ID: "reg", Host: sim, Match: []string{sim}}}
	if err := CheckTrunkHosts(ok, []string{sim}); err != nil {
		t.Fatalf("trunks to the simulator: %v", err)
	}
	for _, tc := range []struct{ host, match string }{
		{"192.0.2.1", ""},
		{"sip.example.com", ""},
		{sim, "192.0.2.0/24"},
		{sim, "198.51.100.7"},
	} {
		cfg := astconf.Defaults()
		cfg.Trunks = []astconf.Trunk{{ID: "real", Host: tc.host}}
		if tc.match != "" {
			cfg.Trunks[0].Match = []string{tc.match}
		}
		err := CheckTrunkHosts(cfg, []string{sim})
		if err == nil || !strings.Contains(err.Error(), "not the carrier simulator") {
			t.Errorf("host %s match %s: %v", tc.host, tc.match, err)
		}
	}
}

func TestHasAppReadsTheSessionList(t *testing.T) {
	const header = "Connection ID                         Type            RemoteAddr                       State Apps            \n" +
		"------------------------------------- --------------- -------------------------------- ----- ----------------\n"
	up := header + "d27fb4d9-43dd-4dd0-a3fc-42aaf0d2a7d2  inbound         192.168.48.2:42620               Up    neopbx\n"
	other := header + "d27fb4d9-43dd-4dd0-a3fc-42aaf0d2a7d2  inbound         192.168.48.2:42620               Up    other,neopbx2\n"
	if !hasApp(up) {
		t.Error("a session of the application was not found")
	}
	if hasApp(header) || hasApp(other) {
		t.Error("a session was found where there is none of the application")
	}
}
