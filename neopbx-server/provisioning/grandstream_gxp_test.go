package provisioning

import (
	"regexp"
	"strings"
	"testing"
)

// TestGXPKeysFollowTheirTemplates: the same BLF key is mode 11 on a fixed
// key and mode 1 on a dynamic VPK or an MPK, at the P-values of its
// position; a GXP1782 writes account 4 and its fixed VPK 7 at P23800, a
// GXP1760 has VPK 7 dynamic; a GXP16xx MPK sits after its line keys.
func TestGXPKeysFollowTheirTemplates(t *testing.T) {
	c, drivers := testDrivers(t)
	d := drivers["grandstream"]
	mac := macFor("grandstream")
	render := func(id string, keys []Key, lines int) map[string][]string {
		t.Helper()
		m := c.Model(id)
		p := sampleProfile(id, mac, lines)
		p.Keys = keys
		r, err := d.Render(d.Files(m, mac)[0], RenderInput{Profile: &p, Model: m, MAC: mac})
		if err != nil {
			t.Fatalf("%s: %v", id, err)
		}
		_, params := grandstreamParameters(t, r.Body)
		return params
	}
	blf7 := []Key{{Index: 7, Kind: KeyBLF, Value: "202", Label: "Ben"}}
	gxp1782 := render("grandstream-gxp1782", blf7, 2)
	if one(t, gxp1782, "P23800") != "11" || one(t, gxp1782, "P23803") != "202" || one(t, gxp1782, "P601") != "0" {
		t.Errorf("GXP1782 fixed VPK 7: mode %s value %s, account 4 active %s", one(t, gxp1782, "P23800"), one(t, gxp1782, "P23803"), one(t, gxp1782, "P601"))
	}
	if len(gxp1782["P23931"]) != 0 || len(gxp1782["P23903"]) != 1 {
		t.Error("the GXP1782 does not write exactly its 32 VPKs")
	}
	gxp1760 := render("grandstream-gxp1760", blf7, 2)
	if one(t, gxp1760, "P23800") != "1" || len(gxp1760["P601"]) != 0 || len(gxp1760["P23871"]) != 1 || len(gxp1760["P23872"]) != 0 {
		t.Errorf("GXP1760 dynamic VPK 7: mode %s, writes account 4: %v", one(t, gxp1760, "P23800"), gxp1760["P601"])
	}
	gxp1630 := render("grandstream-gxp1630", []Key{{Index: 4, Kind: KeyBLF, Value: "203"}, {Index: 11, Kind: KeySpeedDial, Value: "204"}}, 1)
	if one(t, gxp1630, "P323") != "1" || one(t, gxp1630, "P303") != "203" || one(t, gxp1630, "P353") != "0" || one(t, gxp1630, "P356") != "204" {
		t.Errorf("GXP1630 MPKs: %s %s %s %s", one(t, gxp1630, "P323"), one(t, gxp1630, "P303"), one(t, gxp1630, "P353"), one(t, gxp1630, "P356"))
	}
	// A line key of a GXP16xx has no "none": an empty one stays a line key
	if one(t, gxp1630, "P1367") != "0" || one(t, gxp1630, "P1368") != "0" {
		t.Errorf("an empty line key 3 of a one-line GXP1630: mode %s account %s", one(t, gxp1630, "P1367"), one(t, gxp1630, "P1368"))
	}
	gxp1610 := render("grandstream-gxp1610", nil, 1)
	if len(gxp1610["P401"]) != 0 || len(gxp1610["P323"]) != 0 || len(gxp1610["P57"]) != 1 || len(gxp1610["P98"]) != 0 {
		t.Error("the GXP1610 writes accounts, MPKs or vocoders it does not have")
	}
}

// TestGXPPhonesFetchThroughTheGuard: a GXP1630 and a GXP1782 fetch their
// own file with their User-Agent; another model's header is refused.
func TestGXPPhonesFetchThroughTheGuard(t *testing.T) {
	for _, tc := range []struct{ model, ua string }{
		{"grandstream-gxp1630", "Grandstream GXP1630 1.0.9.1 00:00:5E:00:53:02"},
		{"grandstream-gxp1782", "Grandstream GXP1782 1.0.1.133 00:00:5E:00:53:02"},
	} {
		t.Run(tc.model, func(t *testing.T) {
			e := newTestEnv(t)
			ph := e.phone(macFor("grandstream"), tc.model, "17")
			file := "cfg" + ph.MAC + ".xml"
			if got := e.get(e.own(ph, file, tc.ua)); got.status != 200 || !strings.Contains(got.body, "<P34>sip-pass-17</P34>") {
				t.Fatalf("own file: %d (%s)", got.status, e.lastFetch().Reason)
			}
			other := strings.Replace(tc.ua, tc.ua[12:19], "GXP2130", 1)
			if got := e.get(e.own(ph, file, other)); got.status != 404 || e.lastFetch().Reason != ReasonUserAgent {
				t.Errorf("another model's header: %d (%s)", got.status, e.lastFetch().Reason)
			}
		})
	}
}

var _ = readsFirmwareSettings("grandstream", func(t *testing.T, body []byte) []string {
	// The XML alias templates list an account's settings once, for
	// account 1; the line names them account.N.
	_, params := grandstreamParameters(t, body)
	var out []string
	for _, name := range sortedKeys(params) {
		out = append(out, grandstreamAccountName.ReplaceAllString(name, "$1.N."))
	}
	return out
})

var grandstreamAccountName = regexp.MustCompile(`^(account|pks\.[a-z]+)\.[0-9]+\.`)
