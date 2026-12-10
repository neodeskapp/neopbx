package provisioning

import (
	"regexp"
	"strings"
	"testing"
	"time"
)

// The default HTTP_USER_AGENT: "Panasonic_{MODEL}/{fwver} ({mac})"
const panasonicTestAgent = "Panasonic_KX-HDV230/11.190 (00005e0053e5)"

const panasonicFirstLine = "# Panasonic SIP Phone Standard Format File # DO NOT CHANGE THIS LINE!"

// panasonicParameters reads a configuration file the way the guide
// describes it: CRLF lines, the designated first line, comments after #,
// NAME="value", an empty last line. Every name once: the phone takes the
// first.
func panasonicParameters(t *testing.T, body []byte) (map[string][]string, []string) {
	t.Helper()
	text := string(body)
	if !strings.HasPrefix(text, panasonicFirstLine+"\r\n") || !strings.HasSuffix(text, "\r\n") {
		t.Fatalf("not a Panasonic configuration file:\n%s", text)
	}
	if strings.Contains(strings.ReplaceAll(text, "\r\n", ""), "\n") {
		t.Fatalf("a line ends without CR")
	}
	line := regexp.MustCompile(`^([A-Z][A-Z0-9_]*)="([^"]*)"$`)
	out := map[string][]string{}
	var order []string
	for i, l := range strings.Split(strings.TrimSuffix(text, "\r\n"), "\r\n") {
		if l == "" || strings.HasPrefix(l, "#") {
			continue
		}
		m := line.FindStringSubmatch(l)
		if m == nil {
			t.Fatalf("line %d is not NAME=\"value\": %q", i+1, l)
		}
		if len(out[m[1]]) > 0 {
			t.Errorf("%s is written twice", m[1])
		}
		out[m[1]] = append(out[m[1]], m[2])
		order = append(order, m[1])
	}
	return out, order
}

// The parameter list writes the line as _n and other indexes as x:
// SIP_PASS_n, FLEX_BUTTON_LABELx, CODEC_ENABLEx_n
var (
	panasonicLineSuffix = regexp.MustCompile(`_[0-9]+$`)
	panasonicIndex      = regexp.MustCompile(`[0-9]+$`)
)

func panasonicListName(name string) string {
	line := panasonicLineSuffix.MatchString(name)
	name = panasonicLineSuffix.ReplaceAllString(name, "")
	if strings.HasPrefix(name, "CODEC_") || strings.HasPrefix(name, "FLEX_BUTTON_") || strings.HasPrefix(name, "DSS_BUTTON_") {
		name = panasonicIndex.ReplaceAllString(name, "x")
	}
	if line {
		name += "_n"
	}
	return name
}

var _ = readsFirmwareSettings("panasonic", func(t *testing.T, body []byte) []string {
	_, order := panasonicParameters(t, body)
	out := make([]string, len(order))
	for i, n := range order {
		out[i] = panasonicListName(n)
	}
	return out
})

var _ = checksInjection("panasonic", injectionCheck{
	model: "panasonic-hdv230",
	read: func(t *testing.T, body []byte) map[string][]string {
		p, _ := panasonicParameters(t, body)
		return p
	},
	unwritten: []string{"label", "phonebook_name", "paging_label", "firmware_url"},
	drops: func(field, value string) bool {
		switch field {
		case "key_label":
			return strings.Contains(value, `"`) || len([]rune(value)) > 20
		case "display_name":
			return strings.Contains(value, `"`)
		case "admin_password":
			return len(value) < 6 || len(value) > 64 || strings.HasPrefix(value, "-") || strings.Contains(value, `"`)
		}
		return false
	},
})

func TestPanasonicConfigurationFile(t *testing.T) {
	c, drivers := testDrivers(t)
	m := c.Model("panasonic-hdv230")
	mac := macFor("panasonic")
	p := richProfile(m, mac)
	p.Server.Transport, p.Server.SRTP, p.Server.Port = TransportTLS, SRTPOptional, 5061
	p.Codecs = []string{CodecPCMU, CodecOpus, CodecG722}
	p.TimeZone, p.Language = "Europe/Berlin", "de"
	p.ProvisioningURL = "https://pbx.example.com/provisioning/7/token/Config{mac}.cfg"
	p.Keys = []Key{
		{Index: 3, Kind: KeyBLF, Value: "202", Label: "Reception", Line: 2},
		{Index: 4, Kind: KeySpeedDial, Value: "+493023125000"},
		{Index: 5, Kind: KeyDTMF, Value: "*3"},
		{Index: 24 + 41, Kind: KeyBLF, Value: "204", Label: "Module"},
	}
	d := drivers["panasonic"]
	spec := d.Files(m, mac)[0]
	if spec.Name != "Config"+mac+".cfg" || !spec.Secret || d.PhoneURL("https://h/f/") != "https://h/f/Config{mac}.cfg" {
		t.Fatalf("the file: %+v", spec)
	}
	r, err := d.Render(spec, RenderInput{Profile: &p, Model: m, MAC: mac})
	if err != nil {
		t.Fatal(err)
	}
	s, _ := panasonicParameters(t, r.Body)
	for name, want := range map[string]string{
		"PHONE_NUMBER_1":      p.Lines[0].User,
		"SIP_PASS_1":          p.Lines[0].Password,
		"SIP_RGSTR_PORT_1":    "5061",
		"SIP_TRANSPORT_1":     "2",
		"SIP_TLS_MODE_1":      "1",
		"SRTP_CONNECT_MODE_1": "3",
		// PCMU first, G.722 second, Opus left out
		"CODEC_ENABLE4_1":   "Y",
		"CODEC_PRIORITY4_1": "1",
		"CODEC_ENABLE0_1":   "Y",
		"CODEC_PRIORITY0_1": "2",
		"CODEC_ENABLE1_1":   "N",
		"PHONE_NUMBER_6":    "",
		"SIP_PASS_6":        "",
		// line keys first, then the profile's keys
		"FLEX_BUTTON_FACILITY_ACT1": "X_PANASONIC_IPTEL_LINE",
		"FLEX_BUTTON_FACILITY_ARG1": "1",
		"FLEX_BUTTON_FACILITY_ACT3": "X_PANASONIC_IPTEL_BLF",
		"FLEX_BUTTON_FACILITY_ARG3": "202,2",
		"FLEX_BUTTON_LABEL3":        "Reception",
		"FLEX_BUTTON_FACILITY_ACT4": "X_PANASONIC_IPTEL_ONETOUCH",
		"FLEX_BUTTON_FACILITY_ARG4": "+493023125000,1",
		"FLEX_BUTTON_FACILITY_ACT5": "",
		// key 41 of the modules: console 2, key 1
		"DSS_BUTTON_FACILITY_ACT41": "X_PANASONIC_IPTEL_BLF",
		"DSS_BUTTON_LABEL41":        "Module",
		"LOCAL_TIME_ZONE_POSIX":     "CET-1CEST,M3.5.0/2,M10.5.0/3",
		"DEFAULT_LANGUAGE":          "de",
		"CFG_STANDARD_FILE_PATH":    p.ProvisioningURL,
		"OPTION66_ENABLE":           "N",
		"CFG_RESYNC_FROM_SIP":       "check-sync",
	} {
		if got := s[name]; len(got) != 1 || got[0] != want {
			t.Errorf("%s = %q, want %q", name, got, want)
		}
	}
	if _, ok := s["SIP_RGSTR_ADDR_6"]; ok {
		t.Error("an unused line names a server")
	}
	if !strings.Contains(strings.Join(r.Warnings, "\n"), "no dtmf key") {
		t.Errorf("no warning for the DTMF key: %v", r.Warnings)
	}
	p.Lines[0].Password = `pass"word`
	if _, err := d.Render(spec, RenderInput{Profile: &p, Model: m, MAC: mac}); err == nil || !strings.Contains(err.Error(), "lines[0].password") {
		t.Errorf("a double quote in the password: %v", err)
	}
}

// TestAPanasonicPhoneOnTheMACPathFindsItsOwnFile: DHCP option 67
// "{MODEL}.cfg" brings a phone to the MAC path with its MAC in the
// User-Agent; the answer names its own Standard File URL and no password,
// over HTTPS only. Its own file needs the right model and MAC, and a new
// address after the window is refused.
func TestAPanasonicPhoneOnTheMACPathFindsItsOwnFile(t *testing.T) {
	e := newTestEnv(t)
	mac := macFor("panasonic")
	ph := e.phone(mac, "panasonic-hdv230", "17")
	agent := strings.Replace(panasonicTestAgent, "00005e0053e5", mac, 1)
	req := PhoneRequest{File: "KX-HDV230.cfg", UserAgent: agent, Secure: true}
	got := e.get(req)
	if got.status != 200 || strings.Contains(got.body, "sip-pass-17") {
		t.Fatalf("the pre-provisioning file: %d (%s)\n%s", got.status, e.lastFetch().Reason, got.body)
	}
	s, _ := panasonicParameters(t, []byte(got.body))
	token := e.svc.Tokens.For(ph.ID, ph.TokenGeneration)
	if want := "https://pbx.example.com/provisioning/" + ph.ID + "/" + token + "/Config{mac}.cfg"; s["CFG_STANDARD_FILE_PATH"][0] != want {
		t.Errorf("the Standard File URL is %v, want %s", s["CFG_STANDARD_FILE_PATH"], want)
	}
	if got := e.get(PhoneRequest{File: "KX-HDV330.cfg", UserAgent: agent, Secure: true}); got.status != 404 {
		t.Errorf("another model's file: %d", got.status)
	}
	req.Secure = false
	if got := e.get(req); got.status != 404 || strings.Contains(got.body, token) {
		t.Errorf("over plain HTTP: %d", got.status)
	}
	file := "Config" + mac + ".cfg"
	own := e.get(e.own(ph, file, agent))
	if own.status != 200 || !strings.Contains(own.body, `SIP_PASS_1="sip-pass-17"`) {
		t.Fatalf("own file: %d (%s)", own.status, e.lastFetch().Reason)
	}
	if got := e.get(e.own(ph, file, strings.Replace(agent, mac, "00005e005309", 1))); got.status != 404 || e.lastFetch().Reason != ReasonMAC {
		t.Errorf("another MAC address: %d (%s)", got.status, e.lastFetch().Reason)
	}
	e.clock.Add(25 * time.Hour)
	late := e.own(ph, file, agent)
	late.Address = "198.51.100.7"
	if got := e.get(late); got.status != 404 || e.lastFetch().Reason != ReasonFirstContact {
		t.Errorf("a new address after the window: %d (%s)", got.status, e.lastFetch().Reason)
	}
}

func TestPanasonicUserAgents(t *testing.T) {
	_, drivers := testDrivers(t)
	for header, want := range map[string]UserAgent{
		panasonicTestAgent:                          {Model: "KX-HDV230", Firmware: "11.190", MAC: "00005e0053e5"},
		"Panasonic_KX-HDV130/11.190":                {Model: "KX-HDV130", Firmware: "11.190"},
		"Panasonic_KX-HDV430/11.190 (00805E0053E5)": {Model: "KX-HDV430", Firmware: "11.190", MAC: "00805e0053e5"},
		"Yealink SIP-T54W 96.86.0.100":              {},
	} {
		got, ok := drivers["panasonic"].ParseUserAgent(header)
		if ok != (want.Model != "") || got != want {
			t.Errorf("%q: %+v (%t), want %+v", header, got, ok, want)
		}
	}
}
