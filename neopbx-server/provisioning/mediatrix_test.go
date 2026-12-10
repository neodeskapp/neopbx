package provisioning

import (
	"regexp"
	"strings"
	"testing"
	"time"
)

var (
	mediatrixSetting = regexp.MustCompile(`^([A-Za-z0-9]+(?:\.[A-Za-z0-9]+|\[[A-Za-z]+=[^\]"]+\])+) = "([^"]*)"$`)
	mediatrixCommand = regexp.MustCompile(`^([A-Za-z0-9]+\.[A-Za-z0-9.]+)(?: ([A-Za-z]+=[A-Za-z0-9_-]+))?$`)
	mediatrixIndex   = regexp.MustCompile(`\[[A-Za-z]+=[^\]]*\]`)
)

// mediatrixScript reads a DGW script line by line: a "# " comment, an
// empty line, `Name = "value"` or a command with an optional argument.
// Settings map to their values; commands to their arguments.
func mediatrixScript(t *testing.T, body []byte) (map[string][]string, []string) {
	t.Helper()
	out := map[string][]string{}
	var order []string
	for i, l := range strings.Split(strings.TrimSuffix(string(body), "\n"), "\n") {
		if l == "" || strings.HasPrefix(l, "#") {
			continue
		}
		if m := mediatrixSetting.FindStringSubmatch(l); m != nil {
			if len(out[m[1]]) > 0 {
				t.Errorf("%s is set twice", m[1])
			}
			out[m[1]] = append(out[m[1]], m[2])
			order = append(order, m[1])
			continue
		}
		if m := mediatrixCommand.FindStringSubmatch(l); m != nil {
			out[m[1]] = append(out[m[1]], m[2])
			order = append(order, m[1])
			continue
		}
		t.Fatalf("line %d is neither a setting nor a command: %q", i+1, l)
	}
	return out, order
}

var _ = readsFirmwareSettings("mediatrix", func(t *testing.T, body []byte) []string {
	_, order := mediatrixScript(t, body)
	out := make([]string, len(order))
	for i, n := range order {
		out[i] = mediatrixIndex.ReplaceAllString(n, "[]")
	}
	return out
})

// An adapter has no line label, keys, phone book or paging; the admin
// password stays on the unit
var _ = checksInjection("mediatrix", injectionCheck{
	model: "mediatrix-4102s",
	read: func(t *testing.T, body []byte) map[string][]string {
		s, _ := mediatrixScript(t, body)
		return s
	},
	unwritten: []string{"label", "key_label", "phonebook_name", "paging_label", "admin_password", "firmware_url"},
	// A name the unit cannot carry (ASCII without double quotes) is left
	// out with a warning
	drops: func(field, value string) bool { return field == "display_name" && !mediatrixWritable(value) },
})

func mediatrixUnitScript(t *testing.T, model string, change func(*Profile)) (map[string][]string, []string) {
	t.Helper()
	c, drivers := testDrivers(t)
	m := c.Model(model)
	mac := macFor("mediatrix")
	p := sampleProfile(m.ID, mac, 2)
	p.ProvisioningURL = "https://pbx.example.com:8443/provisioning/7/TOKEN/"
	p.Keys = nil
	change(&p)
	d := drivers["mediatrix"]
	r, err := d.Render(d.Files(m, mac)[0], RenderInput{Profile: &p, Model: m, MAC: mac})
	if err != nil {
		t.Fatal(err)
	}
	s, _ := mediatrixScript(t, r.Body)
	return s, r.Warnings
}

func wantSettings(t *testing.T, s map[string][]string, want map[string]string) {
	t.Helper()
	for name, v := range want {
		if got := s[name]; len(got) != 1 || got[0] != v {
			t.Errorf("%s = %q, want %q", name, got, v)
		}
	}
}

// TestAMediatrixScript: each port's login on its endpoint with an
// authentication row of its own, routing between the ports and the
// gateway, codecs by priority, SRTP, T.38 with G.711 as the fax fallback,
// check-sync, and the unit's own folder for later fetches.
func TestAMediatrixScript(t *testing.T) {
	s, warnings := mediatrixUnitScript(t, "mediatrix-4102s", func(p *Profile) {
		p.Server.Transport, p.Server.Port, p.Server.SRTP = TransportTLS, 5061, SRTPOptional
		p.Codecs = []string{CodecOpus, CodecG722, CodecPCMA}
		p.Lines[1].DisplayName = "Tür"
	})
	wantSettings(t, s, map[string]string{
		"Conf.ScriptsTransferProtocol":                                    "Https",
		"Conf.ScriptsTransferSrvHostname":                                 "pbx.example.com:8443",
		"Conf.ScriptsLocation":                                            "provisioning/7/TOKEN",
		"Conf.ScriptSpecificFileName":                                     "mediatrix-%mac%.cfg",
		"Hoc.HttpUaHeaderFormat":                                          "%product%/v%version% %profile% %mac%",
		"SipEp.DefaultStaticProxyHomeDomainHost":                          "pbx.example.com:5061",
		"SipEp.TransportConfig[GatewayName=default].TlsEnable":            "Enable",
		"SipEp.TransportConfig[GatewayName=default].UdpEnable":            "Disable",
		"SipEp.GwEventHandling[GatewayName=default].CheckSync":            "TransferScript",
		"SipEp.UserAgent[EpId=Phone-Fax1].Username":                       "dev-17",
		"SipEp.UserAgent[EpId=Phone-Fax2].Username":                       "dev-18",
		"SipEp.UserAgent[EpId=Phone-Fax2].FriendlyName":                   "",
		"SipEp.Authentication[Index=1].EpId":                              "Phone-Fax1",
		"SipEp.Authentication[Index=1].Password":                          "sip-pass-17",
		"SipEp.Authentication[Index=2].EpId":                              "Phone-Fax2",
		"SipEp.Authentication[Index=2].Password":                          "sip-pass-18",
		"CRout.AutoRouting[EpId=Phone-Fax2].Autoroutable":                 "Enable",
		"CRout.AutoRouting[EpId=Phone-Fax2].AutoRoutingGateway":           "default",
		"CRout.AutoRoutingEnable":                                         "Enable",
		"Mipt.DefaultCodecG722VoicePriority":                              "10",
		"Mipt.DefaultCodecG711AlawVoicePriority":                          "9",
		"Mipt.DefaultCodecG729VoiceEnable":                                "Disable",
		"Mipt.DefaultSecurityRtpMode":                                     "SecureWithFallback",
		"Mipt.DefaultCodecT38DataEnable":                                  "Enable",
		"Mipt.DefaultCodecG711AlawDataEnable":                             "Enable",
		"SipEp.BehaviorOnT38InviteNotAccepted[SipErrorCode=488].Behavior": "ReInviteForClearChannelOnly",
		"Hoc.StaticTimeZone":                                              "CET-1CEST,M3.5.0,M10.5.0/3",
	})
	if _, ok := s["CRout.ApplyConfig"]; !ok {
		t.Error("the routes are not applied")
	}
	joined := strings.Join(warnings, "\n")
	for _, w := range []string{"ASCII names", "T.38", "admin password"} {
		if !strings.Contains(joined, w) {
			t.Errorf("no warning about %s: %v", w, warnings)
		}
	}

	// The 4124 counts its ports Port01 to Port24; ports past the
	// authentication table's 20 rows get rows of their own, unused ports
	// neither register nor route
	s, _ = mediatrixUnitScript(t, "mediatrix-4124", func(p *Profile) {
		p.Server.Transport, p.Server.SRTP = TransportUDP, SRTPOff
		for n := 3; n <= 22; n++ {
			p.Lines = append(p.Lines, Line{User: "dev-x" + itoa2(n), Password: "pw" + itoa2(n), DisplayName: "Fax " + itoa2(n)})
		}
	})
	wantSettings(t, s, map[string]string{
		"SipEp.UserAgent[EpId=Port01].Username":                "dev-17",
		"SipEp.UserAgent[EpId=Port22].Username":                "dev-x22",
		"SipEp.Authentication[Index=22].EpId":                  "Port22",
		"SipEp.UserAgent[EpId=Port23].Register":                "Disable",
		"CRout.AutoRouting[EpId=Port24].Autoroutable":          "Disable",
		"SipEp.TransportConfig[GatewayName=default].UdpEnable": "Enable",
	})
	if got := s["SipEp.InsertAuthentication"]; len(got) != 1 || got[0] != "Number=2" {
		t.Errorf("rows added past 20: %q", got)
	}
}

func itoa2(n int) string { return string(rune('0'+n/10)) + string(rune('0'+n%10)) }

// TestAMediatrixUnitOnTheMACPath: DHCP option 66 names
// mediatrix-%mac%.cfg on the MAC path; that file points the unit at its
// own folder and adds its MAC address to its User-Agent, and holds no
// login. The unit's own file then goes to its header and MAC address only.
func TestAMediatrixUnitOnTheMACPath(t *testing.T) {
	e := newTestEnv(t)
	mac := macFor("mediatrix")
	ph := e.phone(mac, "mediatrix-4102s", "17")
	first := "Mediatrix 4102S/v50.4.2941 4102-MX-D2000-54"
	got := e.get(PhoneRequest{File: "mediatrix-" + mac + ".cfg", UserAgent: first, Secure: true})
	if got.status != 200 || strings.Contains(got.body, "sip-pass") || strings.Contains(got.body, "Username") {
		t.Fatalf("the MAC file: %d (%s)\n%s", got.status, e.lastFetch().Reason, got.body)
	}
	s, _ := mediatrixScript(t, []byte(got.body))
	wantSettings(t, s, map[string]string{
		"Conf.ScriptsTransferSrvHostname": "pbx.example.com",
		"Conf.ScriptsLocation":            "provisioning/" + ph.ID + "/" + e.svc.Tokens.For(ph.ID, ph.TokenGeneration),
		"Conf.ScriptSpecificFileName":     "mediatrix-%mac%.cfg",
		"Hoc.HttpUaHeaderFormat":          "%product%/v%version% %profile% %mac%",
	})
	// Plain HTTP gets nothing
	if got := e.get(PhoneRequest{File: "mediatrix-" + mac + ".cfg", UserAgent: first}); got.status == 200 {
		t.Errorf("the MAC file over plain HTTP: %d", got.status)
	}
	ua := first + " " + mac
	file := "mediatrix-" + mac + ".cfg"
	own := e.get(e.own(ph, file, ua))
	if own.status != 200 || !strings.Contains(own.body, `SipEp.Authentication[Index=1].Password = "sip-pass-17"`) {
		t.Fatalf("own file: %d (%s)", own.status, e.lastFetch().Reason)
	}
	if got := e.get(e.own(ph, file, strings.Replace(ua, "4102S", "4108", 1))); got.status != 404 || e.lastFetch().Reason != ReasonUserAgent {
		t.Errorf("a 4108's header: %d (%s)", got.status, e.lastFetch().Reason)
	}
	if got := e.get(e.own(ph, file, strings.Replace(ua, mac, "0090f80d5b4a", 1))); got.status != 404 || e.lastFetch().Reason != ReasonMAC {
		t.Errorf("another MAC address: %d (%s)", got.status, e.lastFetch().Reason)
	}
	e.clock.Add(25 * time.Hour)
	late := e.own(ph, file, ua)
	late.Address = "198.51.100.7"
	if got := e.get(late); got.status != 404 || e.lastFetch().Reason != ReasonFirstContact {
		t.Errorf("a new address after the window: %d (%s)", got.status, e.lastFetch().Reason)
	}
}

// TestAMediatrixPasswordItCannotCarryIsRefused: a double quote or a
// character past ASCII cannot be written into a script.
func TestAMediatrixPasswordItCannotCarryIsRefused(t *testing.T) {
	c, drivers := testDrivers(t)
	m := c.Model("mediatrix-4102s")
	mac := macFor("mediatrix")
	for _, bad := range []string{`pa"ss`, "pässword"} {
		p := sampleProfile(m.ID, mac, 1)
		p.Lines[0].Password = bad
		if !refusedByDriver(drivers["mediatrix"], m, mac, p) {
			t.Errorf("the password %q was written", bad)
		}
	}
}

func TestMediatrixUserAgents(t *testing.T) {
	_, drivers := testDrivers(t)
	for header, want := range map[string]UserAgent{
		"Mediatrix 4102S/v50.4.2941 4102-MX-D2000-54":             {Model: "4102S", Firmware: "50.4.2941"},
		"Mediatrix 4124/v50.4.2941 4124-MX-D2000-54 0090f80d5b4a": {Model: "4124", Firmware: "50.4.2941", MAC: "0090f80d5b4a"},
	} {
		got, ok := drivers["mediatrix"].ParseUserAgent(header)
		if !ok || got != want {
			t.Errorf("%q: %+v (%t), want %+v", header, got, ok, want)
		}
	}
}
