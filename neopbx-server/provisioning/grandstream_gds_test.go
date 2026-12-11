package provisioning

import (
	"strings"
	"testing"
	"time"
)

// TestAGDSDoorRingsTheNumberOfItsKey: the bell of a GDS3710, GDS3712,
// GDS3702 or GDS3705 calls what key 1 dials, as a SIP number where the
// model has the switch; the station answers by itself as line 1 says;
// none of the settings their templates lack (registration, label,
// certificate chain, per-account auto answer, the hostname check) is
// written; and a key 1 left out keeps the number set on the station.
func TestAGDSDoorRingsTheNumberOfItsKey(t *testing.T) {
	c, drivers := testDrivers(t)
	d := drivers["grandstream"]
	mac := macFor("grandstream")
	for _, id := range []string{"grandstream-gds3710", "grandstream-gds3712", "grandstream-gds3702", "grandstream-gds3705"} {
		t.Run(id, func(t *testing.T) {
			m := c.Model(id)
			p := sampleProfile(m.ID, mac, 2)
			p.Keys = []Key{{Index: 1, Kind: KeySpeedDial, Value: "600"}}
			p.Lines[0].AutoAnswer = true
			r, err := d.Render(d.Files(m, mac)[0], RenderInput{Profile: &p, Model: m, MAC: mac})
			if err != nil {
				t.Fatal(err)
			}
			_, params := grandstreamParameters(t, r.Body)
			want := map[string]string{"P10462": "600", "P14580": "0", "P35": "dev-17", "P404": "dev-18", "P501": "0", "P601": "0"}
			if m.Vars["call_mode"] == "yes" {
				want["P14856"] = "1"
			}
			for name, v := range want {
				if got := one(t, params, name); got != v {
					t.Errorf("%s = %q, want %q", name, got, v)
				}
			}
			for _, name := range []string{"P31", "P410", "P270", "P417", "P2367", "P2467", "P90", "P425", "P22030", "P238"} {
				if len(params[name]) != 0 {
					t.Errorf("the %s gets %s, which its template does not have", m.Name, name)
				}
			}
			if m.ID == "grandstream-gds3712" && len(params["P14856"]) != 0 {
				t.Error("the GDS3712 gets Call Mode, which it does not have")
			}
			if !strings.Contains(strings.Join(r.Warnings, "\n"), "line 1 decides") {
				t.Errorf("two lines that answer differently, no warning: %v", r.Warnings)
			}

			// No key 1: the number set on the station stays
			p.Keys = nil
			r, err = d.Render(d.Files(m, mac)[0], RenderInput{Profile: &p, Model: m, MAC: mac})
			if err != nil {
				t.Fatal(err)
			}
			if _, params = grandstreamParameters(t, r.Body); len(params["P10462"]) != 0 || len(params["P14856"]) != 0 {
				t.Errorf("a station without key 1 gets a bell number: %v %v", params["P10462"], params["P14856"])
			}
			// Key 1 emptied: the bell number is emptied too
			p.Keys = []Key{{Index: 1, Kind: KeyNone}}
			r, err = d.Render(d.Files(m, mac)[0], RenderInput{Profile: &p, Model: m, MAC: mac})
			if err != nil {
				t.Fatal(err)
			}
			if _, params = grandstreamParameters(t, r.Body); one(t, params, "P10462") != "" {
				t.Errorf("an emptied key 1 leaves the bell number %q", one(t, params, "P10462"))
			}
		})
	}
}

// TestAGDSBellCallsANumberOnly: the bell can call digits and nothing else.
func TestAGDSBellCallsANumberOnly(t *testing.T) {
	c, drivers := testDrivers(t)
	d := drivers["grandstream"]
	m := c.Model("grandstream-gds3710")
	mac := macFor("grandstream")
	for _, k := range []Key{
		{Index: 1, Kind: KeyBLF, Value: "202"},
		{Index: 1, Kind: KeySpeedDial, Value: "+493023125123"},
		{Index: 1, Kind: KeySpeedDial, Value: ""},
		{Index: 2, Kind: KeySpeedDial, Value: "202"},
	} {
		p := sampleProfile(m.ID, mac, 1)
		p.Keys = []Key{k}
		if !refusedByDriver(d, m, mac, p) {
			t.Errorf("key %+v is not refused", k)
		}
	}
}

// TestAGDS3710FetchesThroughTheGuard: its own file goes to its own header
// and address only.
func TestAGDS3710FetchesThroughTheGuard(t *testing.T) {
	e := newTestEnv(t)
	ph := e.phone("000b82aa3710", "grandstream-gds3710", "17")
	file := "cfg000b82aa3710.xml"
	ua := "Grandstream GDS3710 1.0.13.15 00:0B:82:AA:37:10"
	if got := e.get(e.own(ph, file, ua)); got.status != 200 || !strings.Contains(got.body, "<P34>sip-pass-17</P34>") {
		t.Fatalf("own file: %d (%s)", got.status, e.lastFetch().Reason)
	}
	if got := e.get(e.own(ph, file, strings.Replace(ua, "GDS3710", "GDS3712", 1))); got.status != 404 || e.lastFetch().Reason != ReasonUserAgent {
		t.Errorf("another model's header: %d (%s)", got.status, e.lastFetch().Reason)
	}
	e.clock.Add(25 * time.Hour)
	late := e.own(ph, file, ua)
	late.Address = "198.51.100.7"
	if got := e.get(late); got.status != 404 || e.lastFetch().Reason != ReasonFirstContact {
		t.Errorf("a new address after the window: %d (%s)", got.status, e.lastFetch().Reason)
	}
}
