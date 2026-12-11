package provisioning

import (
	"strings"
	"testing"
	"time"
)

// TestASnomC520GetsTheURLOfItsOwnFile: the C520 has no MAC macro, so its
// URL names its own file with the MAC address written in, and its file
// sets that URL as its server address; the C620 keeps the {mac} form.
func TestASnomC520GetsTheURLOfItsOwnFile(t *testing.T) {
	e := newTestEnv(t)
	c520 := e.phone("000413aabb52", "snom-c520", "17")
	c620 := e.phone("000413aabb62", "snom-c620", "18")
	url, err := e.svc.PhoneURL(e.set, c520)
	if err != nil {
		t.Fatal(err)
	}
	if !strings.HasSuffix(url, "/snom-000413AABB52.xml") || strings.Contains(url, "{mac}") {
		t.Errorf("the C520's URL is %s", url)
	}
	got := e.get(e.own(c520, "snom-000413AABB52.xml", "snomC520/1.1.6.10 (MAC=000413AABB52)"))
	if got.status != 200 || one(t, vtechValues(t, []byte(got.body)), "provisioning.server_address") != url {
		t.Fatalf("own file: %d (%s)\n%s", got.status, e.lastFetch().Reason, got.body)
	}
	if url, err := e.svc.PhoneURL(e.set, c620); err != nil || !strings.HasSuffix(url, "/snom-{mac}.xml") {
		t.Errorf("the C620's URL is %s (%v)", url, err)
	}
}

// TestASnomC520FetchesThroughTheGuard: the names a C520 asks for on the
// MAC path, C520-WiMi.cfg and C520-WiMi_<MAC>.cfg, give an empty file and
// one that points at its own file, which goes to its own header, MAC
// address and first address only.
func TestASnomC520FetchesThroughTheGuard(t *testing.T) {
	e := newTestEnv(t)
	ph := e.phone("000413aabb52", "snom-c520", "17")
	ua := "snomC520/1.1.6.10 (MAC=000413AABB52)"
	if got := e.get(PhoneRequest{File: "C520-WiMi.cfg", UserAgent: ua, Secure: true}); got.status != 200 || strings.Contains(got.body, "=") {
		t.Errorf("C520-WiMi.cfg: %d\n%s", got.status, got.body)
	}
	got := e.get(PhoneRequest{File: "C520-WiMi_000413AABB52.cfg", UserAgent: ua, Secure: true})
	if s := vtechValues(t, []byte(got.body)); got.status != 200 || !strings.HasSuffix(one(t, s, "provisioning.server_address"), "/snom-000413AABB52.xml") || strings.Contains(got.body, "sip-pass") {
		t.Fatalf("C520-WiMi_<MAC>.cfg: %d (%s)\n%s", got.status, e.lastFetch().Reason, got.body)
	}
	file := "snom-000413AABB52.xml"
	if got := e.get(e.own(ph, file, strings.Replace(ua, "C520", "C620", 1))); got.status != 404 || e.lastFetch().Reason != ReasonUserAgent {
		t.Errorf("a C620's header: %d (%s)", got.status, e.lastFetch().Reason)
	}
	if got := e.get(e.own(ph, file, strings.Replace(ua, "BB52", "BB53", 1))); got.status != 404 || e.lastFetch().Reason != ReasonMAC {
		t.Errorf("another MAC address: %d (%s)", got.status, e.lastFetch().Reason)
	}
	e.clock.Add(25 * time.Hour)
	late := e.own(ph, file, ua)
	late.Address = "198.51.100.7"
	if got := e.get(late); got.status != 404 || e.lastFetch().Reason != ReasonFirstContact {
		t.Errorf("a new address after the window: %d (%s)", got.status, e.lastFetch().Reason)
	}
}

// TestTheSnomC520KeepsToWhatItHas: its web interface speaks en, fr and es,
// and its syslog server is an IPv4 address.
func TestTheSnomC520KeepsToWhatItHas(t *testing.T) {
	c, drivers := testDrivers(t)
	m := c.Model("snom-c520")
	mac := macFor("snom")
	render := func(p Profile) (map[string][]string, string) {
		t.Helper()
		r, err := drivers["snom"].Render(drivers["snom"].Files(m, mac)[0], RenderInput{Profile: &p, Model: m, MAC: mac})
		if err != nil {
			t.Fatal(err)
		}
		return vtechValues(t, r.Body), strings.Join(r.Warnings, "\n")
	}
	p := sampleProfile(m.ID, mac, 1)
	p.Keys = nil
	p.Language = "es"
	s, _ := render(p)
	if got := one(t, s, "user_pref.web_language"); got != "es" {
		t.Errorf("Spanish: web_language %q", got)
	}
	p.Language = "de"
	s, warnings := render(p)
	if len(s["user_pref.web_language"]) != 0 || !strings.Contains(warnings, "web interface has no de") {
		t.Errorf("German: web_language %v, warnings %s", s["user_pref.web_language"], warnings)
	}
	p.Syslog = &Syslog{Host: "2001:db8::514", Port: 514, Transport: TransportUDP, Level: 6}
	s, warnings = render(p)
	if len(s["log.syslog_server_address"]) != 0 || !strings.Contains(warnings, "IPv4") {
		t.Errorf("an IPv6 syslog server: %v, warnings %s", s["log.syslog_server_address"], warnings)
	}
	p.Syslog.Host = "192.0.2.14"
	if s, _ = render(p); one(t, s, "log.syslog_server_address") != "192.0.2.14" {
		t.Errorf("an IPv4 syslog server: %v", s["log.syslog_server_address"])
	}
}
