package provisioning

import (
	"context"
	"encoding/xml"
	"slices"
	"strconv"
	"strings"
	"testing"
	"time"
)

// snomDECTSetting is one setting of a DECT base's file: its part (global,
// server, extension), name, idx and value.
type snomDECTSetting struct {
	part, name, idx, value string
}

// parseSnomDECT reads a DECT base's file the way the guide lays it out:
// <settings> with <global>, <server> and <extension>, each a flat list of
// settings. A desk phone's file has none of the three and reads empty.
func parseSnomDECT(t *testing.T, body []byte) []snomDECTSetting {
	t.Helper()
	var root xmlNode
	if err := xml.Unmarshal(body, &root); err != nil {
		t.Fatalf("the settings file is no XML: %v\n%s", err, body)
	}
	if root.XMLName.Local != "settings" {
		t.Fatalf("the root is <%s>", root.XMLName.Local)
	}
	var out []snomDECTSetting
	for _, part := range root.Children {
		switch part.XMLName.Local {
		case "global", "server", "extension":
		default:
			continue
		}
		for _, s := range part.Children {
			if len(s.Children) > 0 {
				t.Fatalf("%s/%s holds elements", part.XMLName.Local, s.XMLName.Local)
			}
			var idx string
			for _, a := range s.Attrs {
				if a.Name.Local != "idx" {
					t.Fatalf("%s has an attribute %s", s.XMLName.Local, a.Name.Local)
				}
				idx = a.Value
			}
			out = append(out, snomDECTSetting{part.XMLName.Local, s.XMLName.Local, idx, s.Text})
		}
	}
	return out
}

// snomDECTValues maps "name" or "name/idx" to the values written.
func snomDECTValues(t *testing.T, body []byte) map[string][]string {
	t.Helper()
	out := map[string][]string{}
	for _, s := range parseSnomDECT(t, body) {
		key := s.name
		if s.idx != "" {
			key += "/" + s.idx
		}
		out[key] = append(out[key], s.value)
	}
	return out
}

func snomDECTFile(t *testing.T, model string, p Profile) (map[string][]string, []string) {
	t.Helper()
	c, drivers := testDrivers(t)
	m := c.Model(model)
	mac := macFor("snom")
	spec := drivers["snom"].Files(m, mac)[0]
	r, err := drivers["snom"].Render(spec, RenderInput{Profile: &p, Model: m, MAC: mac})
	if err != nil {
		t.Fatal(err)
	}
	return snomDECTValues(t, r.Body), r.Warnings
}

func want1(t *testing.T, s map[string][]string, key, want string) {
	t.Helper()
	if got := s[key]; len(got) != 1 || got[0] != want {
		t.Errorf("%s = %q, want %q", key, got, want)
	}
}

// TestSnomDECTBaseConfigurationFile: account n is handset n's, whatever
// the order and gaps of the handsets; every other account of the base is
// off without a password; the M300 alone gets its handset mask.
func TestSnomDECTBaseConfigurationFile(t *testing.T) {
	c, _ := testDrivers(t)
	mac := macFor("snom")
	p := sampleProfile("snom-m900", mac, 2)
	p.Server.Transport, p.Server.Port, p.Server.SRTP = TransportTLS, 5061, SRTPOptional
	p.Lines[0].Handset = 1
	p.Lines[1].Handset = 5
	p.Lines[1].AutoAnswer = false
	p.Lines = append(p.Lines, Line{Label: "203", DisplayName: "Mia", User: "dev-19", Password: "sip-pass-19", Extension: "203", Handset: 1000})
	p.Codecs = []string{CodecOpus, CodecG722, CodecPCMA, CodecPCMU, CodecG729}
	p.Keys = nil
	s, warnings := snomDECTFile(t, "snom-m900", p)
	for key, want := range map[string]string{
		"srv_sip_transport/1":            "tls",
		"user_outbound/1":                "pbx.example.com:5061",
		"user_srtp/1":                    "on",
		"srv_srtp_auth/1":                "on",
		"codec_priority_list/1":          "g722,pcma,pcmu,g729",
		"subscr_sip_hs_idx/1":            "1",
		"user_name/1":                    "dev-17",
		"user_pass/1":                    "sip-pass-17",
		"subscr_sip_hs_idx/5":            "5",
		"subscr_sip_ua_data_server_id/5": "1",
		"user_active/5":                  "on",
		"user_name/5":                    "dev-18",
		"user_pname/5":                   "dev-18",
		"user_pass/5":                    "sip-pass-18",
		"user_pass/1000":                 "sip-pass-19",
		// A slot without a handset: off, no mapping, no password
		"user_active/2":       "off",
		"user_pass/2":         "",
		"subscr_sip_hs_idx/2": "",
		"user_active/999":     "off",
		"setting_server":      p.ProvisioningURL,
	} {
		want1(t, s, key, want)
	}
	// A free slot keeps no login name of whoever had it before
	for _, key := range []string{"user_name/2", "user_pname/2", "user_realname/2", "subscr_sip_line_name/2", "user_mailnumber/2"} {
		want1(t, s, key, "")
	}
	// What a person may have set by hand on the base for an account goes
	// back to the default, on handsets in use and free slots alike, so it
	// carries over to nobody who gets the handset next
	for _, n := range []string{"1", "2", "5", "1000"} {
		for key, want := range map[string]string{"fwd_all_enabled": "off", "fwd_busy_enabled": "off", "fwd_time_enabled": "off",
			"fwd_all_target": "", "fwd_busy_target": "", "fwd_time_target": "", "subscr_sip_pincode_dialout": "",
			"subscr_sip_ua_pref_outg_sip_id": "", "user_shared_line": "0"} {
			want1(t, s, key+"/"+n, want)
		}
	}
	// user_mailnumber runs from 1 to 200 in the guide
	for _, n := range []string{"201", "1000"} {
		if _, ok := s["user_mailnumber/"+n]; ok {
			t.Errorf("user_mailnumber is written for account %s", n)
		}
	}
	for key := range s {
		if strings.HasPrefix(key, "subscr_sip_ua_subscribed_hs/") {
			t.Fatalf("the M900 gets the M300's handset mask: %s", key)
		}
	}
	for n := 1; n <= c.Model("snom-m900").DECTHandsets; n++ {
		for _, name := range []string{"user_active", "subscr_sip_hs_idx", "fwd_all_enabled", "subscr_sip_ua_pref_outg_sip_id"} {
			if got := len(s[name+"/"+strconv.Itoa(n)]); got != 1 {
				t.Fatalf("%s of account %d is written %d times", name, n, got)
			}
		}
	}
	if !slices.ContainsFunc(warnings, func(w string) bool { return strings.Contains(w, "timer") }) {
		t.Errorf("no warning about the missing resync timer: %v", warnings)
	}

	// The M300 subscribes each handset to its own account
	p3 := sampleProfile("snom-m300", mac, 2)
	p3.Lines[0].Handset, p3.Lines[1].Handset = 1, 5
	s3, _ := snomDECTFile(t, "snom-m300", p3)
	want1(t, s3, "subscr_sip_ua_subscribed_hs/1", "1")
	want1(t, s3, "subscr_sip_ua_subscribed_hs/5", "16")
	want1(t, s3, "subscr_sip_ua_subscribed_hs/2", "")
	if _, ok := s3["user_active/21"]; ok {
		t.Error("the M300 gets a 21st account")
	}

	// A handset past the base's slots is refused
	p3.Lines[1].Handset = 21
	_, drivers := testDrivers(t)
	m := c.Model("snom-m300")
	if _, err := drivers["snom"].Render(drivers["snom"].Files(m, mac)[0], RenderInput{Profile: &p3, Model: m, MAC: mac}); err == nil {
		t.Error("handset 21 on an M300 was written")
	}
}

// TestASnomDECTBaseFetchesThroughTheGuard: an M900 on the MAC path asks for
// snomM900.htm and snomM900-<MAC>.htm, is sent on to its own file, which
// carries its handsets' logins, and the guard refuses another model's
// header, another MAC address and a new address after the window.
func TestASnomDECTBaseFetchesThroughTheGuard(t *testing.T) {
	e := newTestEnv(t)
	e.store.AddDevice(Device{ID: "19", DepartmentID: 1, Username: "dev-19", Password: "sip-pass-19", Name: "Mia", Extension: "203", Enabled: true})
	ph := e.phone("000413aabb01", "snom-m900", "17")
	ph.Handsets = []Handset{{Slot: 7, DeviceID: "19"}}
	if err := e.store.UpdatePhone(context.Background(), ph); err != nil {
		t.Fatal(err)
	}
	ph = e.reload(ph.ID)
	ua := "Mozilla/69.0 (compatible; Snom M900 4.50.0005 000413AABB01)"
	if got := e.get(PhoneRequest{File: "snomM900.htm", UserAgent: ua, Secure: true}); got.status != 200 || strings.Contains(got.body, "sip-pass") || !strings.Contains(got.body, "<global>") {
		t.Fatalf("snomM900.htm: %d\n%s", got.status, got.body)
	}
	got := e.get(PhoneRequest{File: "snomM900-000413AABB01.htm", UserAgent: ua, Secure: true})
	if got.status != 200 || strings.Contains(got.body, "sip-pass") || !strings.Contains(got.body, "<file url=\"https://pbx.example.com/provisioning/"+ph.ID+"/") {
		t.Fatalf("the bootstrap: %d (%s)\n%s", got.status, e.lastFetch().Reason, got.body)
	}
	file := "snom-000413AABB01.xml"
	own := e.get(e.own(ph, file, ua))
	if own.status != 200 {
		t.Fatalf("own file: %d (%s)", own.status, e.lastFetch().Reason)
	}
	s := snomDECTValues(t, []byte(own.body))
	want1(t, s, "user_pass/1", "sip-pass-17")
	want1(t, s, "user_pass/7", "sip-pass-19")
	want1(t, s, "subscr_sip_hs_idx/7", "7")
	want1(t, s, "user_active/2", "off")
	if got := e.get(e.own(ph, file, strings.Replace(ua, "M900", "M700", 1))); got.status != 404 || e.lastFetch().Reason != ReasonUserAgent {
		t.Errorf("an M700's header: %d (%s)", got.status, e.lastFetch().Reason)
	}
	if got := e.get(e.own(ph, file, "Mozilla/4.0 (compatible; snomD385-SIP 10.1.159.12 1.1.5 000413AABB01 SXM:0 UXM:0 UXMC:0)")); got.status != 404 || e.lastFetch().Reason != ReasonUserAgent {
		t.Errorf("a desk phone's header: %d (%s)", got.status, e.lastFetch().Reason)
	}
	if got := e.get(e.own(ph, file, strings.Replace(ua, "000413AABB01", "000413AABB02", 1))); got.status != 404 || e.lastFetch().Reason != ReasonMAC {
		t.Errorf("another MAC address: %d (%s)", got.status, e.lastFetch().Reason)
	}
	e.clock.Add(25 * time.Hour)
	late := e.own(ph, file, ua)
	late.Address = "198.51.100.7"
	if got := e.get(late); got.status != 404 || e.lastFetch().Reason != ReasonFirstContact {
		t.Errorf("a new address after the window: %d (%s)", got.status, e.lastFetch().Reason)
	}
}

// The DECT file's free text goes through the same injections as the
// desk phones' (TestInjectedValuesAreRefusedOrWrittenIntact checks one
// model per vendor, the D385)
func TestSnomDECTFileKeepsInjectedValuesIntact(t *testing.T) {
	c, drivers := testDrivers(t)
	m := c.Model("snom-m400")
	d := drivers["snom"]
	mac := macFor("snom")
	fields := map[string]func(p *Profile, v string){
		"label":          func(p *Profile, v string) { p.Lines[0].Label = v },
		"display_name":   func(p *Profile, v string) { p.Lines[0].DisplayName = v },
		"password":       func(p *Profile, v string) { p.Lines[0].Password = v },
		"admin_password": func(p *Profile, v string) { p.AdminPassword = v },
	}
	read := func(t *testing.T, body []byte) map[string][]string { return snomDECTValues(t, body) }
	want := structure(t, d, m, mac, sampleProfile(m.ID, mac, 1), read)
	for name, set := range fields {
		for _, inj := range injections {
			p := sampleProfile(m.ID, mac, 1)
			set(&p, inj)
			if err := p.Validate(); err != nil || refusedByDriver(d, m, mac, p) {
				continue
			}
			got, values := structureAndValues(t, d, m, mac, p, read)
			if got != want {
				t.Errorf("%s with %q changed the file's structure:\n%s", name, inj, lineDiff(want, got))
			}
			if !values[inj] {
				t.Errorf("%s with %q: the value did not come back intact", name, inj)
			}
		}
	}
}

func TestSnomDECTUserAgents(t *testing.T) {
	_, drivers := testDrivers(t)
	for header, want := range map[string]UserAgent{
		"Mozilla/69.0 (compatible; Snom M900 4.50.0005 000413AABB01)": {Model: "M900", Firmware: "4.50.0005", MAC: "000413aabb01"},
		"Mozilla/69.0 (compatible; Snom M300 4.50.0005 000413AABB02)": {Model: "M300", Firmware: "4.50.0005", MAC: "000413aabb02"},
		// SIP, from the PnP SUBSCRIBE ("PNP")
		"Snom M700/04.50.0005 (MAC=000413AABB03; SER= 00000; HW=255)": {Model: "M700", Firmware: "04.50.0005", MAC: "000413aabb03"},
	} {
		got, ok := drivers["snom"].ParseUserAgent(header)
		if !ok || got != want {
			t.Errorf("%q: %+v (%t), want %+v", header, got, ok, want)
		}
	}
}
