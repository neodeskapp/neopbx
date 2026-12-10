package provisioning

import (
	"fmt"
	"strings"
)

// The Snom M300, M400, M700 and M900 DECT bases (firmware 4.50 and
// higher) fetch the same file names as Snom's desk phones, but their
// settings file has a global, a server and an extension part (Snom,
// Provisioning Guide M900, M700, M300 v1.06; the M400 shares the M900's
// architecture). NeoPBX writes one SIP server and one account per handset:
// account n on handset n, so a handset keeps its slot when another one is
// removed. Every other account of the base is switched off and its login
// emptied, so a removed handset's login does not stay on the base: the
// base keeps any setting a file leaves out ("DECT M-Series Provisioning").
//
// The file never sets a handset's IPUI. Pairing stays on the base, and a
// slot's default IPUI FFFFFFFFFF takes the next handset that pairs.

func snomDECT(m *Model) bool { return m.Vars["format"] == "dect" }

type snomDECTAccount struct {
	Line
	Slot int
	// Bit is the M300's handset mask for the account (subscr_sip_ua_
	// subscribed_hs: 1 for handset 1, 2 for handset 2, 4 for handset 3)
	Bit int
}

type snomDECTData struct {
	snomData
	Outbound, Transport, SRTP, Codecs string
	SyslogPort, SyslogTLS              int
	SubscribedHS                       bool
	Accounts                           []snomDECTAccount
	Unused                             []int
}

func snomDECTView(v *Vendor, base snomData, in RenderInput, warn func(string, ...any)) (any, error) {
	m, p := in.Model, in.Profile
	d := snomDECTData{snomData: base, SubscribedHS: m.Vars["subscribed_hs"] == "on"}
	d.Profile = p
	if len(p.Lines) > m.Lines {
		return nil, invalid("lines", "the %s holds %d accounts", m.Name, m.Lines)
	}
	codecs := codecsFor(p, m, warn)
	if len(codecs) == 0 {
		return nil, invalid("codecs", "the %s has none of the codecs", m.Name)
	}
	// codec_priority_list takes at most five
	var names []string
	for _, c := range codecs[:min(len(codecs), 5)] {
		names = append(names, v.Maps["codecs"][c])
	}
	d.Codecs = strings.Join(names, ",")
	d.Transport = p.Server.Transport
	// user_outbound takes addr:port (Server Settings, user_outbound)
	d.Outbound = fmt.Sprintf("%s:%d", hostForURI(p.Server.Host), p.Server.Port)
	d.SRTP = "off"
	switch {
	case p.Server.SRTP != SRTPOff && !m.SRTP:
		warn("the %s does not encrypt audio", m.Name)
	case p.Server.SRTP == SRTPRequired:
		// user_srtp and srv_srtp_auth go on together; the guide has no
		// setting that refuses a call without SRTP
		d.SRTP = "on"
		warn("the %s offers SRTP but has no setting to refuse a call without it", m.Name)
	case p.Server.SRTP == SRTPOptional:
		d.SRTP = "on"
	}
	if p.Server.TLSMinVersion == "1.3" {
		warn("Snom documents no setting for the lowest TLS version on the %s; the base negotiates", m.Name)
	}
	used := map[int]bool{}
	for i, l := range p.Lines {
		slot := l.Handset
		if slot == 0 {
			// A profile without handsets (a test, or one line): line n on
			// handset n
			slot = i + 1
		}
		if slot < 1 || slot > m.DECTHandsets || used[slot] {
			return nil, invalid("handsets", "the %s has no handset %d, or it is listed twice", m.Name, slot)
		}
		used[slot] = true
		if l.AutoAnswer {
			warn("the %s cannot answer calls by itself on handset %d", m.Name, slot)
		}
		a := snomDECTAccount{Line: l, Slot: slot}
		if d.SubscribedHS {
			a.Bit = 1 << (slot - 1)
		}
		d.Accounts = append(d.Accounts, a)
	}
	for n := 1; n <= m.DECTHandsets; n++ {
		if !used[n] {
			d.Unused = append(d.Unused, n)
		}
	}
	d.LanguageName = lookup(v, "dect_language", p.Language, "language", warn)
	if p.Language != "" {
		d.WebLanguage, _ = v.Map("dect_web_language", p.Language)
	}
	d.TimeZone = lookup(v, "time_zone", p.TimeZone, "time zone", warn)
	d.Tones = lookup(v, "tones", p.Country, "country", warn)
	if len(p.NTPServers) > 0 {
		// ntp_server takes one name or address
		d.NTP = p.NTPServers[0]
		if len(p.NTPServers) > 1 {
			warn("the %s takes one time server; it gets %s", m.Name, d.NTP)
		}
	}
	d.NTPRefresh = p.NTPIntervalSeconds
	if sl := p.Syslog; sl != nil {
		d.Syslog, d.SyslogPort = sl.Host, sl.Port
		switch sl.Transport {
		case TransportTLS:
			// syslog_tls 1: TCP with TLS
			d.SyslogTLS = 1
		case TransportTCP:
			warn("the %s sends syslog over UDP or TLS only; it uses UDP", m.Name)
		}
	}
	if !p.Network.LLDP {
		warn("the guide names no LLDP setting for the %s", m.Name)
	}
	if p.Phonebook != nil {
		warn("the Snom driver does not set a remote phone book on the %s yet", m.Name)
	}
	if len(p.Paging) > 0 {
		warn("the %s has no multicast paging", m.Name)
	}
	if p.Firmware != nil {
		warn("the %s takes its firmware from a firmware-settings file NeoPBX does not write yet; update it on the base", m.Name)
	}
	if p.ResyncMinutes > 0 {
		warn("the guide names no timer for the %s to fetch its settings again; it fetches when it starts and when NeoPBX tells it", m.Name)
	}
	if len(p.Keys) > 0 {
		warn("the %s's handsets take no keys from the base's file", m.Name)
	}
	return d, nil
}
