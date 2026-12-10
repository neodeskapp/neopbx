package provisioning

import (
	"slices"
	"strings"
	"testing"
	"time"
)

// gac2570Choices are the values the GAC2570 1.0.3.38 alias template lists
// for the choice settings NeoPBX writes (gac2570_config_alias_1.0.3.38.xml)
var gac2570Choices = map[string][]string{
	"account.1.sip.transport":                        {"UDP", "TCP", "TlsOrTcp"},
	"account.1.audio.srtpMode":                       {"Disabled", "EnabledButNotForced", "EnabledAndForced"},
	"account.1.codec.choice.1":                       {"PCMU", "PCMA", "G.726-32", "G.722", "iLBC", "OPUS", "G.729A/B", "G.722.C", "G.722.1"},
	"account.1.call.autoAnswer":                      {"No", "Yes", "EnableIntercom/Paging"},
	"security.tls.minversion":                        {"TLS1.0", "TLS_1_0", "TLS1.1", "TLS_1_1", "TLS1.2", "TLS_1_2"},
	"provisioning.config.protocol":                   {"TFTP", "HTTP", "HTTPS"},
	"provisioning.auto.mode":                         {"No", "CheckEveryDay", "YesUpgradeHourOfDay", "CheckEveryWeek", "YesUpgradeDayOfWeek", "CheckbyPeriod", "YesUpgradeMin"},
	"provisioning.validateCertificationChain.enable": {"No", "Yes"},
	"network.lldp.enable":                            {"Yes", "No"},
}

// TestTheGAC2570WritesItsOwnNames: the GAC2570 gets the Android names and
// values of its template (sip.subscriber.userId, security.tls.minversion,
// TlsOrTcp, EnabledButNotForced for optional SRTP, one switch for the
// certificate chain), Europe/Amsterdam for Berlin, which its zone list
// lacks, and none of the GRP names it does not have.
func TestTheGAC2570WritesItsOwnNames(t *testing.T) {
	c, drivers := testDrivers(t)
	d := drivers["grandstream"]
	m := c.Model("grandstream-gac2570")
	mac := macFor("grandstream")
	p := sampleProfile(m.ID, mac, 2)
	p.Server.Transport, p.Server.SRTP = TransportTLS, SRTPOptional
	p.TimeZone, p.Language = "Europe/Berlin", "sv"
	p.ProvisioningURL = "https://pbx.example.com/provisioning/7/TOKEN/"
	r, err := d.Render(d.Files(m, mac)[0], RenderInput{Profile: &p, Model: m, MAC: mac})
	if err != nil {
		t.Fatal(err)
	}
	_, params := grandstreamParameters(t, r.Body)
	for name, want := range map[string]string{
		"account.1.sip.subscriber.userId":                "dev-17",
		"account.1.sip.transport":                        "TlsOrTcp",
		"account.1.audio.srtpMode":                       "EnabledButNotForced",
		"security.tls.minversion":                        "TLS_1_2",
		"dateTime.timezone":                              "Europe/Amsterdam",
		"language.gui":                                   "sv",
		"provisioning.validateCertificationChain.enable": "Yes",
	} {
		if got := one(t, params, name); got != want {
			t.Errorf("%s = %q, want %q", name, got, want)
		}
	}
	for _, name := range []string{"account.1.sip.subscriber.userid", "security.minimum.TLS.version", "account.1.intercom.allowAutoAnswer",
		"dateTime.ntp.server.2", "network.port.eth.1.vlan.enable", "provisioning.validateHostnameInCertificate", "security.validate.serverCertificate"} {
		if len(params[name]) != 0 {
			t.Errorf("the GAC2570 gets %s, which its template does not have", name)
		}
	}
	for name, allowed := range gac2570Choices {
		if got := one(t, params, name); !slices.Contains(allowed, got) {
			t.Errorf("%s = %q, not one of the template's %v", name, got, allowed)
		}
	}
	// A zone the GAC2570 cannot show is left to the phone, with a warning
	p.TimeZone = "UTC"
	r, err = d.Render(d.Files(m, mac)[0], RenderInput{Profile: &p, Model: m, MAC: mac})
	if err != nil {
		t.Fatal(err)
	}
	_, params = grandstreamParameters(t, r.Body)
	if len(params["dateTime.timezone"]) != 0 || !strings.Contains(strings.Join(r.Warnings, "\n"), "time zone UTC") {
		t.Errorf("UTC on a GAC2570: %v %v", params["dateTime.timezone"], r.Warnings)
	}
}

// TestAGAC2570FetchesThroughTheGuard: its own file goes to its own header
// and address only.
func TestAGAC2570FetchesThroughTheGuard(t *testing.T) {
	e := newTestEnv(t)
	ph := e.phone("000b82aa2570", "grandstream-gac2570", "17")
	file := "cfg000b82aa2570.xml"
	ua := "Grandstream GAC2570 1.0.3.38 00:0B:82:AA:25:70"
	if got := e.get(e.own(ph, file, ua)); got.status != 200 || !strings.Contains(got.body, `<item name="account.1.sip.subscriber.password">sip-pass-17</item>`) {
		t.Fatalf("own file: %d (%s)", got.status, e.lastFetch().Reason)
	}
	if got := e.get(e.own(ph, file, strings.Replace(ua, "GAC2570", "GXP2170", 1))); got.status != 404 || e.lastFetch().Reason != ReasonUserAgent {
		t.Errorf("another model's header: %d (%s)", got.status, e.lastFetch().Reason)
	}
	e.clock.Add(25 * time.Hour)
	late := e.own(ph, file, ua)
	late.Address = "198.51.100.7"
	if got := e.get(late); got.status != 404 || e.lastFetch().Reason != ReasonFirstContact {
		t.Errorf("a new address after the window: %d (%s)", got.status, e.lastFetch().Reason)
	}
}
