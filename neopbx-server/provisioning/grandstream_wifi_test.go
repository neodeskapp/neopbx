package provisioning

import (
	"strings"
	"testing"
)

// TestGrandstreamHotelAndWiFiPhonesLeaveOutWhatTheyLack: the GHP6xx gets
// no language, phone book or keys, the Wi-Fi phones no LLDP or Ethernet
// VLAN, the WP810/822/825 writes SRTP off as "No", seven vocoders and its
// own language code; each names what it left out.
func TestGrandstreamHotelAndWiFiPhonesLeaveOutWhatTheyLack(t *testing.T) {
	c, drivers := testDrivers(t)
	d := drivers["grandstream"]
	mac := macFor("grandstream")
	render := func(id string, change func(*Profile)) (map[string][]string, []string) {
		t.Helper()
		m := c.Model(id)
		p := sampleProfile(id, mac, 2)
		p.Keys = []Key{{Index: 1, Kind: KeyBLF, Value: "202"}}
		change(&p)
		r, err := d.Render(d.Files(m, mac)[0], RenderInput{Profile: &p, Model: m, MAC: mac})
		if err != nil {
			t.Fatalf("%s: %v", id, err)
		}
		_, params := grandstreamParameters(t, r.Body)
		return params, r.Warnings
	}
	has := func(ws []string, s string) bool {
		for _, w := range ws {
			if strings.Contains(w, s) {
				return true
			}
		}
		return false
	}
	ghp, warns := render("grandstream-ghp621w", func(*Profile) {})
	for _, name := range []string{"language.gui", "phonebook.download.mode", "pks.vpk.1.keyMode"} {
		if len(ghp[name]) != 0 {
			t.Errorf("the GHP621W writes %s", name)
		}
	}
	if !has(warns, "language") || !has(warns, "phone book") || !has(warns, "programmable keys") {
		t.Errorf("the GHP621W does not say what it left out: %v", warns)
	}
	wp, warns := render("grandstream-wp825", func(p *Profile) {
		p.Server.SRTP, p.Server.Transport = SRTPOff, TransportUDP
		p.Language = "cs"
	})
	if one(t, wp, "account.1.audio.srtpMode") != "No" || one(t, wp, "language.gui") != "cs" ||
		len(wp["account.1.codec.choice.8"]) != 0 || len(wp["account.1.codec.choice.7"]) != 1 {
		t.Errorf("WP825: srtp %s, language %s, codec 8 %v", one(t, wp, "account.1.audio.srtpMode"), one(t, wp, "language.gui"), wp["account.1.codec.choice.8"])
	}
	if len(wp["network.lldp.enable"]) != 0 || !has(warns, "VLAN") {
		t.Errorf("the WP825 writes LLDP or keeps quiet about the VLAN: %v", warns)
	}
	wp826, _ := render("grandstream-wp826", func(p *Profile) { p.Server.SRTP, p.Server.Transport = SRTPOff, TransportUDP })
	if one(t, wp826, "account.1.audio.srtpMode") != "Disabled" || one(t, wp826, "account.3.enable") != "No" {
		t.Errorf("WP826: srtp %s", one(t, wp826, "account.1.audio.srtpMode"))
	}
}

func TestGrandstreamHotelAndWiFiUserAgents(t *testing.T) {
	_, drivers := testDrivers(t)
	for header, model := range map[string]string{
		"Grandstream GHP621W 1.0.1.101 00:00:5E:00:53:02": "GHP621W",
		"Grandstream WP826 1.0.3.44":                      "WP826",
		"Grandstream WP810 1.0.11.86":                     "WP810",
	} {
		ua, ok := drivers["grandstream"].ParseUserAgent(header)
		if !ok || ua.Model != model {
			t.Errorf("%q: %+v %t", header, ua, ok)
		}
	}
}
