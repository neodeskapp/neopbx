package provisioning

import (
	"regexp"
	"strings"
	"testing"
	"time"
)

// The guide names no User-Agent: this is the form the parser takes
const mitelTestAgent = "Mitel 6930 SIP 6.4.0.136 00:00:5e:00:53:b0"

// mitelParameters reads a configuration file the way the phone does:
// "parameter: value" lines, # comments outside double quotes, a value in
// quotes kept without them.
func mitelParameters(t *testing.T, body []byte) (map[string][]string, []string) {
	t.Helper()
	line := regexp.MustCompile(`^([a-z0-9][a-z0-9 ._-]*?): ?(.*)$`)
	out := map[string][]string{}
	var order []string
	for i, l := range strings.Split(strings.TrimSuffix(string(body), "\n"), "\n") {
		if l == "" || strings.HasPrefix(l, "#") {
			continue
		}
		m := line.FindStringSubmatch(l)
		if m == nil {
			t.Fatalf("line %d is not parameter: value: %q", i+1, l)
		}
		val := m[2]
		if strings.HasPrefix(val, `"`) {
			if len(val) < 2 || !strings.HasSuffix(val, `"`) || strings.Count(val, `"`) != 2 {
				t.Fatalf("line %d: a broken quote: %q", i+1, l)
			}
			val = val[1 : len(val)-1]
		} else if strings.Contains(val, "#") {
			t.Fatalf("line %d: a # outside quotes cuts the value: %q", i+1, l)
		}
		if len(out[m[1]]) > 0 {
			t.Errorf("%s is written twice", m[1])
		}
		out[m[1]] = append(out[m[1]], val)
		order = append(order, m[1])
	}
	return out, order
}

// The firmware line writes indexes as N (and M for a module's key)
var (
	mitelLineIndex = regexp.MustCompile(`^sip line[0-9]+ `)
	mitelKeyIndex  = regexp.MustCompile(`^(prgkey|softkey|topsoftkey)[0-9]+ `)
	mitelModIndex  = regexp.MustCompile(`^expmod[0-9]+ key[0-9]+ `)
)

func mitelListName(name string) string {
	name = mitelLineIndex.ReplaceAllString(name, "sip lineN ")
	name = mitelKeyIndex.ReplaceAllString(name, "${1}N ")
	return mitelModIndex.ReplaceAllString(name, "expmodN keyM ")
}

var _ = readsFirmwareSettings("mitel", func(t *testing.T, body []byte) []string {
	_, order := mitelParameters(t, body)
	out := make([]string, len(order))
	for i, n := range order {
		out[i] = mitelListName(n)
	}
	return out
})

var _ = checksInjection("mitel", injectionCheck{
	model: "mitel-6930",
	read: func(t *testing.T, body []byte) map[string][]string {
		p, _ := mitelParameters(t, body)
		return p
	},
	unwritten: []string{"phonebook_name", "paging_label", "firmware_url"},
	drops: func(field, value string) bool {
		switch field {
		case "admin_password":
			return !mitelAdminPassword.MatchString(value)
		case "label", "display_name", "key_label":
			return strings.Contains(value, `"`)
		}
		return false
	},
})

func TestMitelConfigurationFile(t *testing.T) {
	c, drivers := testDrivers(t)
	m := c.Model("mitel-6930")
	mac := macFor("mitel")
	p := richProfile(m, mac)
	p.Server.Transport, p.Server.SRTP, p.Server.Port = TransportTLS, SRTPOptional, 5061
	p.Codecs = []string{CodecG722, CodecOpus, CodecPCMA}
	p.TimeZone = "Europe/Berlin"
	p.Lines[0].Password = "pass#word"
	p.Keys = []Key{
		{Index: 3, Kind: KeyBLF, Value: "202", Label: "Reception", Line: 2},
		{Index: 4, Kind: KeyVoicemail},
		{Index: 5, Kind: KeyDTMF, Value: "*3"},
		{Index: 44 + 85, Kind: KeySpeedDial, Value: "+493023125000", Label: "Main"},
	}
	d := drivers["mitel"]
	files := d.Files(m, mac)
	if len(files) != 3 || files[0].Name != "startup.cfg" || files[1].Name != "6930.cfg" || files[2].Name != strings.ToUpper(mac)+".cfg" || !files[2].Secret {
		t.Fatalf("the files: %+v", files)
	}
	r, err := d.Render(files[2], RenderInput{Profile: &p, Model: m, MAC: mac})
	if err != nil {
		t.Fatal(err)
	}
	s, _ := mitelParameters(t, r.Body)
	for name, want := range map[string]string{
		"sip transport protocol":   "4",
		"sip customized codec":     "payload=9;ptime=20;silsupp=off,payload=120;ptime=20;silsupp=off,payload=8;ptime=20;silsupp=off",
		"sip line1 auth name":      p.Lines[0].User,
		"sip line1 password":       "pass#word",
		"sip line1 registrar port": "5061",
		"sip line1 srtp mode":      "1",
		"sip line24 auth name":     "",
		"topsoftkey1 type":         "line",
		"topsoftkey3 type":         "blf",
		"topsoftkey3 value":        "202",
		"topsoftkey3 line":         "2",
		"topsoftkey4 type":         "speeddialmwi",
		"topsoftkey4 value":        p.Lines[0].VoicemailNumber,
		"topsoftkey5 type":         "speeddial",
		"topsoftkey5 value":        "*3",
		"expmod2 key1 type":        "speeddial",
		"expmod2 key1 label":       "Main",
		"time zone name":           "DE-Berlin",
	} {
		if got := s[name]; len(got) != 1 || got[0] != want {
			t.Errorf("%s = %q, want %q", name, got, want)
		}
	}
	if _, ok := s["sip line24 registrar ip"]; ok {
		t.Error("an unused line names a server")
	}
	if !strings.Contains(string(r.Body), `sip line1 password: "pass#word"`) {
		t.Error("a # in a value is not in quotes")
	}
	p.Lines[0].Password = `pass"word`
	if _, err := d.Render(files[2], RenderInput{Profile: &p, Model: m, MAC: mac}); err == nil || !strings.Contains(err.Error(), "lines[0].password") {
		t.Errorf("a double quote in the password: %v", err)
	}
}

// TestAMitelPhoneOnTheMACPathMovesToItsOwnFolder: startup.cfg and
// <model>.cfg go to anyone on the MAC path; <MAC>.cfg names the phone's
// own folder as its HTTPS configuration server, without a password and
// over HTTPS only. In its folder the phone gets its lines.
func TestAMitelPhoneOnTheMACPathMovesToItsOwnFolder(t *testing.T) {
	e := newTestEnv(t)
	mac := macFor("mitel")
	ph := e.phone(mac, "mitel-6930", "17")
	agent := strings.Replace(mitelTestAgent, "00:00:5e:00:53:b0", FormatMAC(mac), 1)
	for _, name := range []string{"startup.cfg", "6930.cfg"} {
		if got := e.get(PhoneRequest{File: name, UserAgent: "anything"}); got.status != 200 {
			t.Errorf("%s on the MAC path: %d", name, got.status)
		}
	}
	file := strings.ToUpper(mac) + ".cfg"
	req := PhoneRequest{File: file, UserAgent: agent, Secure: true}
	got := e.get(req)
	if got.status != 200 || strings.Contains(got.body, "sip-pass-17") {
		t.Fatalf("the bootstrap: %d (%s)\n%s", got.status, e.lastFetch().Reason, got.body)
	}
	s, _ := mitelParameters(t, []byte(got.body))
	token := e.svc.Tokens.For(ph.ID, ph.TokenGeneration)
	if s["download protocol"][0] != "HTTPS" || s["https server"][0] != "pbx.example.com" || s["https port"][0] != "443" || s["https path"][0] != "provisioning/"+ph.ID+"/"+token {
		t.Errorf("the bootstrap does not point to the phone's folder: %v", s)
	}
	req.Secure = false
	if got := e.get(req); got.status != 404 || strings.Contains(got.body, token) {
		t.Errorf("the bootstrap over plain HTTP: %d", got.status)
	}
	own := e.get(e.own(ph, file, agent))
	if own.status != 200 || !strings.Contains(own.body, "sip line1 password: sip-pass-17") {
		t.Fatalf("own file: %d (%s)", own.status, e.lastFetch().Reason)
	}
	if got := e.get(e.own(ph, file, strings.Replace(agent, "6930", "6940", 1))); got.status != 404 || e.lastFetch().Reason != ReasonUserAgent {
		t.Errorf("another model's header: %d (%s)", got.status, e.lastFetch().Reason)
	}
	e.clock.Add(25 * time.Hour)
	late := e.own(ph, file, agent)
	late.Address = "198.51.100.7"
	if got := e.get(late); got.status != 404 || e.lastFetch().Reason != ReasonFirstContact {
		t.Errorf("a new address after the window: %d (%s)", got.status, e.lastFetch().Reason)
	}
}

func TestMitelUserAgents(t *testing.T) {
	_, drivers := testDrivers(t)
	for header, want := range map[string]UserAgent{
		mitelTestAgent:                 {Model: "6930", Firmware: "6.4.0.136", MAC: "00005e0053b0"},
		"Aastra 6867i/5.2.1.2214":      {Model: "6867i", Firmware: "5.2.1.2214"},
		"Mitel-6873i":                  {Model: "6873i"},
		"Mitel 5330e":                  {},
		"Yealink SIP-T54W 96.86.0.100": {},
	} {
		got, ok := drivers["mitel"].ParseUserAgent(header)
		if ok != (want.Model != "") || got != want {
			t.Errorf("%q: %+v (%t), want %+v", header, got, ok, want)
		}
	}
}
