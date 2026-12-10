package provisioning

import (
	"fmt"
	"net/url"
	"regexp"
	"strings"
	"text/template"
)

// The Mediatrix driver writes DGW configuration scripts for the 4102S and
// the 4108, 4116 and 4124 analogue adapters (Media5, DGW 50.4 Reference
// Guide): one `Module.Parameter = "value"` line per setting, table rows
// as `Module.Table[Index=...].Column`, and commands such as
// `CRout.ApplyConfig` on lines of their own.
//
// A unit fetches the script that DHCP option 66 names when it starts
// (Conf.ScriptsDhcpDownloadEnable, on by default; the option may be an
// HTTPS URL with the macro %mac%). On the MAC path, mediatrix-<mac>.cfg
// points the unit at its own folder (Conf.ScriptsTransfer...) and adds
// its MAC address to its HTTP User-Agent (Hoc.HttpUaHeaderFormat), so
// every later fetch names it. That file holds no login. The unit's own
// file, mediatrix-<mac>.cfg in its folder, holds the ports' logins.

func init() {
	driverMakers["mediatrix"] = func(v *Vendor) (Driver, error) {
		d, err := newTemplateDriver(v, template.FuncMap{"q": mediatrixQuote, "inc": func(i int) int { return i + 1 }, "sub": func(a, b int) int { return a - b }}, mediatrixView)
		if err != nil {
			return nil, err
		}
		return &mediatrixDriver{d}, nil
	}
}

type mediatrixDriver struct{ *templateDriver }

const mediatrixText = "text/plain; charset=utf-8"

var (
	mediatrixFile = regexp.MustCompile(`^mediatrix-([0-9a-fA-F]{12})\.cfg$`)
	// The User-Agent is Hoc.HttpUaHeaderFormat, by default
	// "%product%/v%version% %profile%"; the parser takes the product as
	// "Mediatrix <model>" and finds a MAC address the bootstrap adds
	mediatrixUA = regexp.MustCompile(`(?i)\bMediatrix[ _-]?(4102S|4108|4116|4124)\b(?:/v?([0-9]+(?:\.[0-9]+)+))?`)
)

func mediatrixFileName(mac string) string { return "mediatrix-" + mac + ".cfg" }

func (d *mediatrixDriver) Files(_ *Model, mac string) []FileSpec {
	return []FileSpec{{Name: mediatrixFileName(mac), Kind: FileConfig, Template: "unit.cfg.tmpl", Secret: true, ContentType: mediatrixText}}
}

// PhoneURL is the unit's folder: the web interface takes the transfer
// protocol, server, location and file name in separate fields
// (Management, Configuration Scripts).
func (d *mediatrixDriver) PhoneURL(folder string) string { return folder }

func (d *mediatrixDriver) BootstrapFile(name string) (FileSpec, string, bool) {
	if m := mediatrixFile.FindStringSubmatch(name); m != nil {
		mac, _ := NormalizeMAC(m[1])
		return FileSpec{Name: name, Kind: FileBootstrap, Template: "bootstrap.cfg.tmpl", Secret: true, ContentType: mediatrixText}, mac, true
	}
	return FileSpec{}, "", false
}

func (d *mediatrixDriver) ParseUserAgent(header string) (UserAgent, bool) {
	m := mediatrixUA.FindStringSubmatch(header)
	if m == nil {
		return UserAgent{}, false
	}
	return UserAgent{Model: strings.ToUpper(m[1]), Firmware: m[2], MAC: macInUserAgent(header)}, true
}

// mediatrixQuote writes a value in double quotes. A value cannot hold a
// double quote, and characters past ASCII 127 are not supported (DGW
// Software Configuration Guide, "Naming Conventions" and "ASCII Special
// Characters").
func mediatrixQuote(v any) (string, error) {
	s := fmt.Sprint(v)
	if !mediatrixWritable(s) {
		return "", fmt.Errorf("a value holds a double quote, a line break or a character past ASCII")
	}
	return `"` + s + `"`, nil
}

func mediatrixWritable(s string) bool {
	for _, r := range s {
		if r == '"' || r < 0x20 || r > 0x7e {
			return false
		}
	}
	return true
}

type mediatrixPort struct {
	Line
	EpID, Name string
}

type mediatrixCodec struct {
	Name, Enable string
	Priority     int
}

type mediatrixData struct {
	*Profile
	ModelName, MACColons                     string
	Host, Location, File                     string
	Ports                                    []mediatrixPort
	Unused                                   []string
	Codecs                                   []mediatrixCodec
	Proxy, Transport, RtpMode, TimeZone, NTP string
	Syslog                                   string
	ResyncUnit                               string
	ResyncInterval                           int
}

func mediatrixFolder(phoneURL string) (host, location string, err error) {
	u, err := url.Parse(phoneURL)
	if err != nil || u.Host == "" || u.Scheme != "https" {
		return "", "", fmt.Errorf("provisioning: the phone URL %q is no HTTPS URL", phoneURL)
	}
	return u.Host, strings.Trim(u.Path, "/"), nil
}

func mediatrixView(v *Vendor, spec FileSpec, in RenderInput, warn func(string, ...any)) (any, error) {
	m := in.Model
	d := mediatrixData{ModelName: m.Name, MACColons: FormatMAC(in.MAC), File: "mediatrix-%mac%.cfg"}
	if spec.Kind == FileBootstrap {
		host, location, err := mediatrixFolder(in.PhoneURL)
		if err != nil {
			return nil, err
		}
		d.Host, d.Location = host, location
		return d, nil
	}
	p := in.Profile
	d.Profile = p
	if len(p.Lines) > m.Lines {
		return nil, invalid("lines", "the %s has %d phone ports", m.Name, m.Lines)
	}
	if p.ProvisioningURL != "" {
		host, location, err := mediatrixFolder(p.ProvisioningURL)
		if err != nil {
			return nil, err
		}
		d.Host, d.Location = host, location
	}
	for field, val := range map[string]string{"admin_password": p.AdminPassword} {
		if !mediatrixWritable(val) {
			return nil, invalid(field, "the %s takes ASCII without double quotes", m.Name)
		}
	}
	endpoint := m.Vars["endpoint"]
	for i, l := range p.Lines {
		if !mediatrixWritable(l.Password) {
			return nil, invalid("password", "the %s takes ASCII without double quotes", m.Name)
		}
		port := mediatrixPort{Line: l, EpID: fmt.Sprintf(endpoint, i+1), Name: l.DisplayName}
		if !mediatrixWritable(port.Name) {
			// SipEp.UserAgent.FriendlyName is shown to the called party
			warn("port %d: the %s takes ASCII names without double quotes; it sends none", i+1, m.Name)
			port.Name = ""
		}
		if l.AutoAnswer {
			warn("port %d: the analogue phone on it has to answer by itself", i+1)
		}
		if l.VoicemailNumber != "" {
			warn("port %d: dial %s for voicemail on the analogue phone", i+1, l.VoicemailNumber)
		}
		d.Ports = append(d.Ports, port)
	}
	for n := len(p.Lines) + 1; n <= m.Lines; n++ {
		d.Unused = append(d.Unused, fmt.Sprintf(endpoint, n))
	}
	codecs := codecsFor(p, m, warn)
	if len(codecs) == 0 {
		return nil, invalid("codecs", "the %s has none of the codecs", m.Name)
	}
	// Mipt.DefaultCodec<name>VoiceEnable and VoicePriority, 10 the
	// highest; codecs not chosen are off
	for _, c := range []string{CodecPCMU, CodecPCMA, CodecG722, CodecG729} {
		mc := mediatrixCodec{Name: v.Maps["codecs"][c], Enable: "Disable"}
		for i, chosen := range codecs {
			if chosen == c {
				mc.Enable, mc.Priority = "Enable", max(10-i, 0)
			}
		}
		d.Codecs = append(d.Codecs, mc)
	}
	d.Proxy = fmt.Sprintf("%s:%d", hostForURI(p.Server.Host), p.Server.Port)
	d.Transport = p.Server.Transport
	d.RtpMode = map[string]string{SRTPOff: "Unsecure", SRTPOptional: "SecureWithFallback", SRTPRequired: "Secure"}[p.Server.SRTP]
	if p.Server.SRTP != SRTPOff {
		warn("the %s does not relay fax over T.38 on a call set up with SRTP; such a fax goes as G.711 audio", m.Name)
	}
	if p.Server.TLSMinVersion == "1.3" {
		warn("NeoPBX does not set the %s's TLS version for SIP; the unit negotiates", m.Name)
	}
	d.TimeZone = lookup(v, "time_zone", p.TimeZone, "time zone", warn)
	if len(p.NTPServers) > 0 {
		d.NTP = p.NTPServers[0]
		if len(p.NTPServers) > 1 {
			warn("NeoPBX gives the %s one time server, %s", m.Name, d.NTP)
		}
	}
	if sl := p.Syslog; sl != nil {
		d.Syslog = fmt.Sprintf("%s:%d", hostForURI(sl.Host), sl.Port)
		if sl.Transport != TransportUDP {
			warn("the %s sends syslog over UDP only", m.Name)
		}
	}
	switch {
	case p.ResyncMinutes == 0:
	case p.ResyncMinutes <= 60:
		d.ResyncUnit, d.ResyncInterval = "Minutes", p.ResyncMinutes
	default:
		// Conf.ScriptsTransferInterval takes 1 to 60 of its unit
		d.ResyncUnit, d.ResyncInterval = "Hours", min((p.ResyncMinutes+59)/60, 60)
		if p.ResyncMinutes%60 != 0 {
			warn("the %s checks for its script every %d hours", m.Name, d.ResyncInterval)
		}
	}
	if p.AdminPassword != "" {
		// Aaa.Users.Password holds a hash; the reference names no plain
		// text form a script can set
		warn("set the %s's admin password on the unit (Management, Users)", m.Name)
	}
	if p.Network.VLANID != 0 {
		warn("set the %s's VLAN on the unit: a wrong network setting in a script cuts it off", m.Name)
	}
	if p.Firmware != nil {
		warn("NeoPBX does not upgrade the %s's firmware yet", m.Name)
	}
	if p.Language != "" || p.Country != "" {
		warn("set the %s's country (tones and ringing) on the unit", m.Name)
	}
	if len(p.Keys) > 0 || p.Phonebook != nil || len(p.Paging) > 0 {
		warn("an analogue adapter takes no keys, phone book or paging")
	}
	return d, nil
}
