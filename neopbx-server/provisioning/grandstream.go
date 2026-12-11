package provisioning

import (
	"fmt"
	"net"
	"net/url"
	"regexp"
	"strconv"
	"strings"
	"text/template"
)

func init() {
	driverMakers["grandstream"] = func(v *Vendor) (Driver, error) {
		d, err := newTemplateDriver(v, template.FuncMap{"x": xmlText}, grandstreamView)
		if err != nil {
			return nil, err
		}
		return &grandstreamDriver{d}, nil
	}
}

type grandstreamDriver struct{ *templateDriver }

const provisioningXML = "application/xml; charset=utf-8"

var (
	grandstreamMACFile = regexp.MustCompile(`(?i)^cfg([0-9a-f]{12})\.xml$`)
	grandstreamUA      = regexp.MustCompile(`(?i)^(?:Grandstream[ /]+)?((?:GRP|GXP|GHP|GAC|WP|DP|HT|GDS)[0-9]+[a-z0-9]*(?: V2| Pro)?)(?:[/ ;(]+([0-9]+(?:\.[0-9]+)+))?(?:$|[ ;(])`)
	agentMAC           = regexp.MustCompile(`(?i)\b(?:[0-9a-f]{12}|[0-9a-f]{2}(?::[0-9a-f]{2}){5}|[0-9a-f]{2}(?:-[0-9a-f]{2}){5})\b`)
)

func (d *grandstreamDriver) Files(_ *Model, mac string) []FileSpec {
	return []FileSpec{{Name: "cfg" + mac + ".xml", Kind: FileConfig, Template: "settings.xml.tmpl", Secret: true, ContentType: provisioningXML}}
}

func (d *grandstreamDriver) PhoneURL(folder string) string { return folder }

func (d *grandstreamDriver) BootstrapFile(name string) (FileSpec, string, bool) {
	match := grandstreamMACFile.FindStringSubmatch(name)
	if match == nil {
		return FileSpec{}, "", false
	}
	return FileSpec{Name: name, Kind: FileBootstrap, Template: "settings.xml.tmpl", Secret: true, ContentType: provisioningXML}, strings.ToLower(match[1]), true
}

func (d *grandstreamDriver) ParseUserAgent(header string) (UserAgent, bool) {
	match := grandstreamUA.FindStringSubmatch(header)
	if match == nil {
		return UserAgent{}, false
	}
	mac, _ := NormalizeMAC(agentMAC.FindString(header[len(match[0]):]))
	return UserAgent{Model: match[1], Firmware: match[2], MAC: mac}, true
}

type grandstreamSetting struct {
	Name  string
	Value string
}

type grandstreamConfig struct {
	MAC      string
	Numbered bool
	Settings []grandstreamSetting
}

func (c *grandstreamConfig) set(name, value string) {
	c.Settings = append(c.Settings, grandstreamSetting{Name: name, Value: value})
}

func gsYes(b bool) string {
	if b {
		return "Yes"
	}
	return "No"
}

func grandstreamView(v *Vendor, spec FileSpec, in RenderInput, warn func(string, ...any)) (any, error) {
	m := in.Model
	cfg := &grandstreamConfig{MAC: in.MAC, Numbered: m.Vars["format"] == "numbered"}
	if !macPattern.MatchString(cfg.MAC) {
		return nil, invalid("mac", "is not 12 lowercase hex digits")
	}
	if spec.Kind == FileBootstrap {
		if !strings.HasPrefix(in.PhoneURL, "https://") {
			return nil, invalid("phone_url", "Grandstream provisioning requires HTTPS")
		}
		cfg.configServer(m, in.PhoneURL)
		return cfg, nil
	}
	p := in.Profile
	if p.ProvisioningURL != "" && !strings.HasPrefix(p.ProvisioningURL, "https://") {
		return nil, invalid("provisioning_url", "Grandstream provisioning requires HTTPS")
	}
	if len(p.Lines) > m.Lines {
		return nil, invalid("lines", "%s takes up to %d SIP accounts", m.Name, m.Lines)
	}
	if !contains(m.TLSVersions, p.Server.TLSMinVersion) {
		return nil, invalid("server.tls_min_version", "%s does not support TLS %s", m.Name, p.Server.TLSMinVersion)
	}
	if cfg.Numbered {
		return cfg, cfg.numbered(v, m, p, warn)
	}
	if err := cfg.desktop(v, m, p, warn); err != nil {
		return nil, err
	}
	return cfg, nil
}

// grandstreamLacks are the settings a family's alias template does not
// have, so the desk path leaves them out and says so: the GHP6xx hotel
// phones (1.0.1.101) have no language, phone book or programmable keys, the
// WP8x6 (1.0.3.44) and WP810/822/825 (1.0.11.86) Wi-Fi phones no LLDP,
// Ethernet VLAN or programmable keys.
var grandstreamLacks = map[string]struct{ language, phonebook, keys, port bool }{
	"GHP6xx": {language: true, phonebook: true, keys: true},
	"WP8x6":  {keys: true, port: true},
	"WP8xx":  {keys: true, port: true},
	// The GAC2570 (1.0.3.38) has MPKs, but NeoPBX sets no keys on a
	// conference phone
	"GAC2570": {keys: true},
}

// languageMap names the vendor map of a family's language codes: the
// WP810/822/825 template writes Czech as cs and has no Swedish.
func languageMap(m *Model) string {
	switch m.Family {
	case "WP8xx":
		return "language_wp8xx"
	case "GAC2570":
		// GAC2570 1.0.3.38: Czech is cz, Swedish sv
		return "language_gac"
	}
	return "language"
}

func (c *grandstreamConfig) desktop(v *Vendor, m *Model, p *Profile, warn func(string, ...any)) error {
	// GRP26xx 1.0.15.23, GRP260x 1.0.7.71 and GXP21xx 1.0.11.106
	// alias templates, Account, Security, Network and Upgrade sections.
	transport := map[string]string{TransportUDP: "UDP", TransportTCP: "TCP", TransportTLS: "Tls Or Tcp"}[p.Server.Transport]
	srtp := map[string]string{SRTPOff: "Disabled", SRTPOptional: "Optional", SRTPRequired: "EnabledAndForced"}[p.Server.SRTP]
	// The GAC2570 (Android, 1.0.3.38) writes TLS as TlsOrTcp, has no
	// Optional SRTP and names a few settings its own way (gacNames)
	gac := m.Family == "GAC2570"
	if gac {
		transport = strings.ReplaceAll(transport, " ", "")
		if p.Server.SRTP == SRTPOptional {
			srtp = "EnabledButNotForced"
		}
	}
	if m.Family == "WP8xx" && p.Server.SRTP == SRTPOff {
		// WP810/822/825 1.0.11.86: "No, EnabledButNotForced, ..."
		srtp = "No"
	}
	lacks := grandstreamLacks[m.Family]
	codecs := codecsFor(p, m, warn)
	if len(codecs) == 0 {
		return invalid("codecs", "none of the requested codecs are available on the %s", m.Name)
	}
	if p.Server.RegisterSeconds%60 != 0 {
		warn("Grandstream SIP registration expiry is rounded up to whole minutes")
	}
	server := net.JoinHostPort(p.Server.Host, strconv.Itoa(p.Server.Port))
	for i := 1; i <= m.Lines; i++ {
		prefix := fmt.Sprintf("account.%d.", i)
		set := func(name, value string) { c.set(prefix+name, value) }
		set("enable", gsYes(i <= len(p.Lines)))
		if i > len(p.Lines) {
			set("sip.subscriber.password", "")
			continue
		}
		l := p.Lines[i-1]
		set("name", firstString(l.Label, l.Extension))
		set("sip.server.1.address", server)
		set("sip.userid", l.User)
		if gac {
			set("sip.subscriber.userId", l.User)
		} else {
			set("sip.subscriber.userid", l.User)
		}
		set("sip.subscriber.password", l.Password)
		set("sip.subscriber.name", l.DisplayName)
		set("sip.voicemail.number", l.VoicemailNumber)
		set("sip.transport", transport)
		set("sip.registerExpiration", strconv.Itoa((p.Server.RegisterSeconds+59)/60))
		set("sip.validate.domainCertificates", gsYes(p.Server.Transport == TransportTLS))
		set("sip.validate.certificationChain", gsYes(p.Server.Transport == TransportTLS))
		set("audio.srtpMode", srtp)
		set("call.autoAnswer", gsYes(l.AutoAnswer))
		// Header-based auto answer needs a trusted sender policy. The
		// GAC2570 has no such setting.
		if !gac {
			set("intercom.allowAutoAnswer", "No")
		}
		if m.Family == "GRP26xx" || m.Family == "GRP26xx Pro" {
			set("sip.notify.checksync.defaultreboot.enable", "No")
		}
		// The named choice list has no off value. Repeating the least
		// preferred codec also replaces factory choices after the list.
		choices := 8
		if m.Family == "WP8xx" {
			// WP810/822/825 1.0.11.86 has seven vocoder choices
			choices = 7
		}
		for slot := 1; slot <= choices; slot++ {
			codec, _ := v.Map("codec", codecs[min(slot, len(codecs))-1])
			set(fmt.Sprintf("codec.choice.%d", slot), codec)
		}
	}
	if gac {
		c.set("security.tls.minversion", "TLS_1_"+strings.TrimPrefix(p.Server.TLSMinVersion, "1."))
	} else {
		c.set("security.minimum.TLS.version", "TLS_1_"+strings.TrimPrefix(p.Server.TLSMinVersion, "1."))
	}
	if p.AdminPassword != "" {
		c.set("users.admin.password", p.AdminPassword)
	}
	if lacks.language {
		if p.Language != "" {
			warn("set the language of the Grandstream %s on the phone", m.Name)
		}
	} else if lang := lookup(v, languageMap(m), p.Language, "language", warn); lang != "" {
		c.set("language.gui", lang)
	}
	if p.Country != "" {
		warn("Grandstream call-progress tones need individual tone definitions")
	}
	zones := "timezone"
	if gac {
		// The GAC2570 takes a zone name from its own list
		zones = "timezone_gac"
	}
	if zone := lookup(v, zones, p.TimeZone, "time zone", warn); zone != "" {
		c.set("dateTime.timezone", zone)
		c.set("dateTime.override.dhcp.allowOption2", "No")
	}
	servers := 2
	if gac {
		servers = 1
	}
	for i, host := range p.NTPServers[:min(servers, len(p.NTPServers))] {
		c.set(fmt.Sprintf("dateTime.ntp.server.%d", i+1), host)
	}
	if len(p.NTPServers) > 0 {
		c.set("dateTime.override.dhcp.allowOption42", "No")
	}
	if len(p.NTPServers) > servers {
		warn("the Grandstream %s takes %s", m.Name, map[int]string{1: "one time server", 2: "two time servers"}[servers])
	}
	if gac && p.NTPIntervalSeconds > 0 {
		warn("the Grandstream %s keeps its own NTP update interval", m.Name)
	} else if p.NTPIntervalSeconds > 0 {
		minutes := (p.NTPIntervalSeconds + 59) / 60
		if minutes >= 5 {
			c.set("dateTime.ntp.updateInterval", strconv.Itoa(minutes))
		} else {
			warn("Grandstream NTP interval must be at least five minutes")
		}
	}
	if p.ProvisioningURL != "" {
		c.configServer(m, p.ProvisioningURL)
	}
	switch {
	case p.ResyncMinutes == 0:
		c.set("provisioning.auto.mode", "No")
	case p.ResyncMinutes < 60:
		warn("Grandstream periodic provisioning requires at least 60 minutes")
	default:
		c.set("provisioning.auto.mode", "YesUpgradeMin")
		c.set("provisioning.auto.minute", strconv.Itoa(p.ResyncMinutes))
	}
	c.firmware(m, p.Firmware, warn)
	if lacks.port {
		if p.Network.VLANID != 0 {
			warn("the Grandstream %s has no Ethernet VLAN; set its Wi-Fi network on the phone", m.Name)
		}
	} else {
		c.set("network.lldp.enable", gsYes(p.Network.LLDP))
		if !gac {
			// The GAC2570 tags when the tag is not 0
			c.set("network.port.eth.1.vlan.enable", gsYes(p.Network.VLANID != 0))
		}
		c.set("network.port.eth.1.vlan.tag", strconv.Itoa(p.Network.VLANID))
		c.set("network.port.eth.1.vlan.priority", strconv.Itoa(p.Network.VLANPriority))
	}
	c.desktopDirectory(p, !lacks.phonebook, warn)
	if lacks.keys {
		if len(p.Keys) > 0 {
			warn("the Grandstream %s template has no programmable keys; set them on the phone", m.Name)
		}
		return nil
	}
	return c.desktopKeys(m, p, warn)
}

func (c *grandstreamConfig) desktopDirectory(p *Profile, phonebook bool, warn func(string, ...any)) {
	// GRP26xx 1.0.15.23, GRP260x 1.0.7.71 and GXP21xx 1.0.11.106
	// alias templates, Phonebook, Multicast Listening and Syslog.
	if sl := p.Syslog; sl != nil {
		protocol := map[string]string{TransportUDP: "UDP", TransportTLS: "SSL_TLS"}[sl.Transport]
		if protocol == "" {
			warn("Grandstream syslog uses UDP or TLS")
		} else {
			levels := []string{"Error", "Error", "Error", "Error", "Warning", "Warning", "Info", "Debug"}
			c.set("maintain.syslog.protocol", protocol)
			c.set("maintain.syslog.server", net.JoinHostPort(sl.Host, strconv.Itoa(sl.Port)))
			c.set("maintain.syslog.level", levels[sl.Level])
		}
	}
	if !phonebook {
		if p.Phonebook != nil {
			warn("set the Grandstream phone book on the phone")
		}
	} else if pb := p.Phonebook; pb != nil {
		if len(pb.URL) > 256 {
			warn("Grandstream phonebook URL exceeds 256 bytes")
		} else {
			mode := "EnabledUseHTTP"
			if strings.HasPrefix(pb.URL, "https://") {
				mode = "EnabledUseHTTPS"
			}
			c.set("phonebook.download.mode", mode)
			c.set("phonebook.download.server", pb.URL)
			minutes := pb.RefreshSeconds / 60
			if minutes == 0 || (minutes >= 5 && minutes <= 720 && pb.RefreshSeconds%60 == 0) {
				c.set("phonebook.download.interval", strconv.Itoa(minutes))
			} else {
				warn("Grandstream phonebook refresh requires 5 to 720 whole minutes")
			}
		}
	} else {
		c.set("phonebook.download.mode", "Disabled")
	}
	if len(p.Paging) > 10 {
		warn("Grandstream phones listen to the first ten multicast groups")
	}
	for i := range 10 {
		var group PagingGroup
		if i < len(p.Paging) {
			group = p.Paging[i]
		}
		c.set(fmt.Sprintf("multicast.listening.%d.address", i+1), group.Address)
		c.set(fmt.Sprintf("multicast.listening.%d.label", i+1), group.Label)
	}
}

func (c *grandstreamConfig) desktopKeys(m *Model, p *Profile, warn func(string, ...any)) error {
	// The Programmable Keys sections use numeric modes for virtual keys,
	// and named modes and one-based account names for physical keys.
	slots, err := placeKeys(p, m)
	if err != nil {
		return err
	}
	fixed, _ := strconv.Atoi(m.Vars["fixed_keys"])
	virtual, _ := strconv.Atoi(m.Vars["virtual_keys"])
	modes := map[KeyKind]int{KeyNone: -1, KeySpeedDial: 0, KeyBLF: 1, KeyDTMF: 5, KeyVoicemail: 6, KeyPark: 9, KeyIntercom: 10, KeyLine: 31}
	names := map[KeyKind]string{KeyNone: "None", KeySpeedDial: "SpeedDial", KeyBLF: "BLF", KeyDTMF: "DialDTMF", KeyVoicemail: "VoiceMail", KeyPark: "CallPark", KeyIntercom: "Intercom"}
	for _, key := range slots {
		var prefix, mode, account string
		kind := key.Kind
		if key.Module == 0 && key.Position <= virtual {
			if kind == KeyLine && key.Position > fixed {
				if key.Set {
					warn("Grandstream key %d is dynamic and cannot select a line", key.Index)
				}
				kind = KeyNone
			}
			prefix = fmt.Sprintf("pks.vpk.%d.", key.Position)
			mode = strconv.Itoa(modes[kind])
			account = strconv.Itoa(key.Line - 1)
		} else {
			if kind == KeyLine || (kind == KeyIntercom && m.Family == "GRP260x") {
				if key.Set {
					warn("Grandstream key %d cannot use %s mode", key.Index, kind)
				}
				kind = KeyNone
			}
			prefix = fmt.Sprintf("pks.mpk.%d.", key.Position-virtual)
			if key.Module > 0 {
				prefix = fmt.Sprintf("pks.ext.%d.", (key.Module-1)*m.Expansion.Keys+key.Position)
			}
			mode = names[kind]
			account = fmt.Sprintf("Account%d", key.Line)
		}
		c.set(prefix+"keyMode", mode)
		c.set(prefix+"account", account)
		label, value := key.Label, key.Value
		if kind == KeyNone {
			label, value = "", ""
		} else if len(label) > 32 {
			warn("Grandstream key %d label exceeds 32 bytes", key.Index)
			label = ""
		}
		c.set(prefix+"description", label)
		c.set(prefix+"value", value)
	}
	return nil
}

func (c *grandstreamConfig) firmware(m *Model, fw *Firmware, warn func(string, ...any)) {
	if fw == nil {
		return
	}
	// The vendor appends its firmware basename to the server path.
	// Sources: SIP Device Provisioning Guide, 2026-03-12, and the
	// firmware releases named in vendor.json.
	u, err := url.Parse(fw.URL)
	name := m.Vars["firmware_file"]
	if err != nil || name == "" || !strings.HasSuffix(u.EscapedPath(), "/"+name) || u.RawQuery != "" || u.Fragment != "" || u.User != nil {
		warn("Grandstream %s firmware needs a server folder with the documented image name", m.Name)
		return
	}
	folder := strings.TrimSuffix(strings.TrimPrefix(fw.URL, u.Scheme+"://"), name)
	if c.Numbered {
		protocol := 1
		if u.Scheme == "https" {
			protocol = 2
		}
		c.integer(6767, protocol)
		c.number(192, folder)
		if m.Family != "GDS37xx" {
			// The GDS37xx templates have no such switch
			c.integer(238, 0)
		}
		return
	}
	c.set("provisioning.firmware.protocol", strings.ToUpper(u.Scheme))
	c.set("provisioning.firmware.serverPath", folder)
	c.set("provisioning.firmware.checkCondition", "AlwaysCheck")
}
