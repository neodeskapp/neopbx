package provisioning

import (
	"regexp"
	"strings"
	"text/template"
)

func init() {
	driverMakers["fanvil"] = func(v *Vendor) (Driver, error) {
		d, err := newTemplateDriver(v, template.FuncMap{
			"v": noLineBreak, "lineNumber": func(index int) int { return index + 1 },
		}, fanvilView)
		if err != nil {
			return nil, err
		}
		return &fanvilDriver{d}, nil
	}
}

type fanvilDriver struct{ *templateDriver }

// The Fanvil manuals describe the default model and software-version
// pair in the SIP User-Agent. Verify its HTTP representation on a phone.
// "X3U Pro", "V62 Pro" and "X5U-R" name variants; the parser takes the
// spaces and hyphens out, so they read X3UPRO, V62PRO and X5UR.
var fanvilUA = regexp.MustCompile(`(?i)^(?:Fanvil[ /]+)?((?:X|V|I|H)[0-9]+[a-z0-9]*(?:[- ](?:Pro|R))?(?:[- ]V[12])?)(?:[/ ;(]+([0-9]+(?:\.[0-9]+)+))?(?:$|[ ;(])`)

func (d *fanvilDriver) Files(_ *Model, mac string) []FileSpec {
	return []FileSpec{{Name: mac + ".cfg", Kind: FileConfig, Template: "mac.cfg.tmpl", Secret: true, ContentType: "text/plain; charset=utf-8"}}
}

func (d *fanvilDriver) PhoneURL(folder string) string { return folder }

func (d *fanvilDriver) BootstrapFile(_ string) (FileSpec, string, bool) {
	// The per-MAC spelling also belongs to Yealink. Fanvil's parameter
	// reference for saving a new provisioning URL is still needed.
	return FileSpec{}, "", false
}

func (d *fanvilDriver) ParseUserAgent(header string) (UserAgent, bool) {
	match := fanvilUA.FindStringSubmatch(header)
	if match == nil {
		return UserAgent{}, false
	}
	mac, _ := NormalizeMAC(agentMAC.FindString(header[len(match[0]):]))
	model := strings.TrimSuffix(strings.ToUpper(match[1]), " V2")
	model = strings.TrimSuffix(model, "-V2")
	model = strings.NewReplacer(" ", "", "-", "").Replace(model)
	return UserAgent{Model: model, Firmware: match[2], MAC: mac}, true
}

func (d *fanvilDriver) Render(spec FileSpec, in RenderInput) (Rendered, error) {
	r, err := d.templateDriver.Render(spec, in)
	if err != nil {
		return Rendered{}, err
	}
	// The exported configuration in Fanvil's batch configuration guide
	// uses CRLF. Values have already passed the template's newline check.
	r.Body = []byte(strings.ReplaceAll(string(r.Body), "\n", "\r\n"))
	return r, nil
}

func fanvilView(_ *Vendor, _ FileSpec, in RenderInput, warn func(string, ...any)) (any, error) {
	p, m := in.Profile, in.Model
	if len(p.Lines) > m.Lines {
		return nil, invalid("lines", "%s takes up to %d SIP accounts", m.Name, m.Lines)
	}
	if p.Server.Transport == TransportTLS && !contains(m.TLSVersions, p.Server.TLSMinVersion) {
		return nil, invalid("server.tls_min_version", "%s does not support TLS %s", m.Name, p.Server.TLSMinVersion)
	}
	if _, err := placeKeys(p, m); err != nil {
		return nil, err
	}
	warn("configure Fanvil SIP transport, TLS, SRTP and registration expiry on the phone")
	warn("configure Fanvil codecs, time, language and tones on the phone")
	if p.AdminPassword != "" {
		warn("configure the Fanvil admin password on the phone")
	}
	if len(p.Keys) > 0 {
		warn("configure Fanvil programmable keys on the phone")
	}
	if p.Phonebook != nil || p.Syslog != nil || len(p.Paging) > 0 || p.Network != (Network{}) {
		warn("configure Fanvil phonebook, syslog, multicast and network options on the phone")
	}
	if p.ResyncMinutes != 0 {
		warn("configure Fanvil periodic provisioning on the phone")
	}
	if p.Firmware != nil {
		warn("Fanvil firmware guidance needs a separate file and a matching hardware image")
	}
	for i, line := range p.Lines {
		if line.AutoAnswer || line.VoicemailNumber != "" || line.Label != "" {
			warn("configure the Fanvil line %d label, auto answer and voicemail on the phone", i+1)
		}
	}
	lines := make([]Line, m.Lines)
	copy(lines, p.Lines)
	return struct {
		Server Server
		Lines  []Line
	}{p.Server, lines}, nil
}
