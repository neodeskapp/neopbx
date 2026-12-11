package provisioning

import (
	"regexp"
	"strings"
	"testing"
	"time"
)

// TestEveryFanvilFamilyFetchesThroughTheGuard: a phone of each Fanvil
// family fetches its own file with a User-Agent of the documented form,
// gets every account it holds, and the guard refuses another model's
// header, another MAC address and a new address after the window.
func TestEveryFanvilFamilyFetchesThroughTheGuard(t *testing.T) {
	for _, tc := range []struct{ model, ua string }{
		{"fanvil-x1sp", "Fanvil X1SP 2.4.12.2 00:00:5E:00:53:01"},
		{"fanvil-x301w", "Fanvil X301W 2.12.24.19 00:00:5E:00:53:01"},
		{"fanvil-x3upro", "Fanvil X3U Pro 2.12.22.2 00:00:5E:00:53:01"},
		{"fanvil-x5urv2", "Fanvil X5U-R-V2 2.12.26.4 00:00:5E:00:53:01"},
		{"fanvil-v62pro", "Fanvil V62 Pro 2.12.24.11 00:00:5E:00:53:01"},
		{"fanvil-v66", "Fanvil V66 2.12.20.74 00:00:5E:00:53:01"},
		{"fanvil-h602w", "Fanvil H602W 2.12.24.4 00:00:5E:00:53:01"},
		{"fanvil-i63", "Fanvil i63 2.12.56 00:00:5E:00:53:01"},
		{"fanvil-i64", "Fanvil i64 2.12.56 00:00:5E:00:53:01"},
		{"fanvil-i10sd", "Fanvil i10SD 2.12.24 00:00:5E:00:53:01"},
		{"fanvil-i12", "Fanvil i12 2.12.24 00:00:5E:00:53:01"},
	} {
		t.Run(tc.model, func(t *testing.T) {
			e := newTestEnv(t)
			ph := e.phone(macFor("fanvil"), tc.model, "17")
			m := e.svc.Catalog.Model(tc.model)
			file := ph.MAC + ".cfg"
			got := e.get(e.own(ph, file, tc.ua))
			if got.status != 200 || !strings.Contains(got.body, "SIP1 Register Pswd :sip-pass-17") {
				t.Fatalf("own file: %d (%s)", got.status, e.lastFetch().Reason)
			}
			if n := strings.Count(got.body, " Enable Reg :"); n != m.Lines {
				t.Errorf("the %s holds %d accounts, the file writes %d", m.Name, m.Lines, n)
			}
			other := strings.Replace(tc.ua, "Fanvil "+m.Name, "Fanvil X303", 1)
			if other == tc.ua {
				other = "Fanvil X303 2.12.24.19 00:00:5E:00:53:01"
			}
			if got := e.get(e.own(ph, file, other)); got.status != 404 || e.lastFetch().Reason != ReasonUserAgent {
				t.Errorf("another model's header: %d (%s)", got.status, e.lastFetch().Reason)
			}
			otherMAC := strings.Replace(tc.ua, "00:00:5E:00:53:01", "00:00:5E:00:53:09", 1)
			if got := e.get(e.own(ph, file, otherMAC)); got.status != 404 || e.lastFetch().Reason != ReasonMAC {
				t.Errorf("another MAC address: %d (%s)", got.status, e.lastFetch().Reason)
			}
			e.clock.Add(25 * time.Hour)
			req := e.own(ph, file, tc.ua)
			req.Address = "198.51.100.7"
			if got := e.get(req); got.status != 404 || e.lastFetch().Reason != ReasonFirstContact {
				t.Errorf("a new address after the window: %d (%s)", got.status, e.lastFetch().Reason)
			}
		})
	}
}

var _ = readsFirmwareSettings("fanvil", func(t *testing.T, body []byte) []string {
	var out []string
	for name := range fanvilParameters(t, body) {
		out = append(out, fanvilLineNumber.ReplaceAllString(name, "SIPN "))
	}
	return out
})

var fanvilLineNumber = regexp.MustCompile(`^SIP[0-9]+ `)
