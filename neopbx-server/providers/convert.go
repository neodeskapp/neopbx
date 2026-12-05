package providers

import (
	"fmt"
	"net/netip"
	"regexp"
	"slices"
	"strings"
	"unicode"
	"unicode/utf8"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/astconf"
)

// Inputs contains settings for one account. Supply DIDs in international
// format with a leading plus, and put the main number first.
type Inputs struct {
	ID        string
	Variant   string
	Transport string
	Login     string
	AuthLogin string
	Password  string
	Numbers   []string
	Domain    string
	Host      string
	Proxy     string
}

var (
	trunkID  = regexp.MustCompile(`^[a-z0-9]{1,40}$`)
	e164     = regexp.MustCompile(`^\+[1-9][0-9]{1,14}$`)
	uriUser  = regexp.MustCompile(`^[A-Za-z0-9._~+-]{1,64}$`)
	authUser = regexp.MustCompile(`^[A-Za-z0-9._~+@-]{1,128}$`)
)

// ToTrunk returns the trunk fields NeoPBX can represent and the documented
// settings still to apply. The strings are JSON paths into the chosen variant.
func (t Template) ToTrunk(in Inputs) (astconf.Trunk, []string, error) {
	if err := t.Validate(); err != nil {
		return astconf.Trunk{}, nil, err
	}
	if !trunkID.MatchString(in.ID) {
		return astconf.Trunk{}, nil, fmt.Errorf("trunk ID must be 1 to 40 lowercase letters and digits")
	}
	v := t.Variants[0]
	if in.Variant != "" {
		i := slices.IndexFunc(t.Variants, func(v Variant) bool { return v.ID == in.Variant })
		if i < 0 {
			return astconf.Trunk{}, nil, fmt.Errorf("unknown variant %q", in.Variant)
		}
		v = t.Variants[i]
	}
	protocol := in.Transport
	if protocol == "" {
		protocol = v.RecommendedTransport
		if protocol == "" && len(v.Transports) == 1 {
			protocol = v.Transports[0].Protocol
		}
	}
	i := slices.IndexFunc(v.Transports, func(p Transport) bool { return p.Protocol == protocol })
	if i < 0 {
		return astconf.Trunk{}, nil, fmt.Errorf("choose a transport offered by the variant")
	}
	transport := v.Transports[i]

	values, numbers, err := v.accountValues(in)
	if err != nil {
		return astconf.Trunk{}, nil, err
	}
	server := v.Registrar
	if v.Mode == "address" {
		server = v.Peer
	}
	host := server.Host
	if server.Input != "" {
		host = values[server.Input]
	}
	if transport.Host != "" {
		host = transport.Host
	}
	values["service_host"] = host
	trunk := astconf.Trunk{
		ID: in.ID, Mode: astconf.TrunkMode(v.Mode), Host: host, Port: transport.Port,
		Transport: astconf.Transport(protocol), Password: values["password"], DIDs: numbers,
		Match: slices.Clone(v.Match),
	}
	if server.DNS == "srv" || server.DNS == "naptr_srv" || server.DNS == "via_proxy" {
		trunk.Port = 0
	}

	unsupported := v.unsupported(transport, i, server)
	if v.Auth != nil {
		auth := v.Auth
		trunk.Username = auth.Username.resolve(values)
		trunk.AuthUsername = auth.AuthUsername.resolve(values)
		trunk.FromUser = auth.FromUser.resolve(values)
		trunk.FromDomain = auth.FromDomain.resolve(values)
		trunk.ContactUser = auth.ContactUser.resolve(values)
		clientDomain := auth.ClientDomain.resolve(values)
		if clientDomain != "" && clientDomain != trunk.FromDomain && (trunk.FromDomain != "" || clientDomain != host) {
			unsupported = append(unsupported, "/auth/client_domain")
		}
	}
	if err := checkTrunkUsers(trunk); err != nil {
		return astconf.Trunk{}, nil, err
	}
	if v.Registration != nil && v.Registration.ExpirySeconds != 0 {
		seconds := v.Registration.ExpirySeconds
		if seconds >= 60 && seconds <= 86400 {
			trunk.RegistrationSeconds = seconds
		} else {
			unsupported = append(unsupported, "/registration/expiry_seconds")
		}
	}
	if transport.SRTP != nil && transport.SRTP.Mode == "required" && transport.SRTP.Keying == "sdes" && trunk.Transport == astconf.TransportTLS {
		trunk.SRTP = true
	}
	trunk.SendPAI = slices.ContainsFunc(v.CallerID, func(id Identity) bool { return id.Header == "pai" })
	for _, codec := range v.Media.Codecs {
		switch codec {
		case "amr", "amrwb", "evs", "clear_channel", "g726aal2", "g728":
			unsupported = append(unsupported, "/media/codecs")
		default:
			trunk.Codecs = append(trunk.Codecs, codec)
		}
	}
	if len(trunk.Codecs) == 0 {
		return astconf.Trunk{}, nil, fmt.Errorf("variant has no codec supported by astconf.Trunk")
	}
	slices.Sort(unsupported)
	return trunk, slices.Compact(unsupported), nil
}

func (v Variant) accountValues(in Inputs) (map[string]string, []string, error) {
	provided := map[string]string{
		"login": in.Login, "auth_login": in.AuthLogin, "password": in.Password,
		"domain": in.Domain, "host": in.Host, "proxy": in.Proxy,
	}
	values := map[string]string{}
	for _, field := range v.Fields {
		if field.ID == "numbers" {
			continue
		}
		value := provided[field.ID]
		if field.ID != "password" {
			value = strings.TrimSpace(value)
		}
		if field.Required && value == "" {
			return nil, nil, fmt.Errorf("account field %s is required", field.ID)
		}
		switch field.ID {
		case "domain", "host", "proxy":
			if value != "" && !isHost(value) && (field.ID == "domain" || !isIP(value)) {
				return nil, nil, fmt.Errorf("account field %s must be a valid host", field.ID)
			}
		case "password":
			if !utf8.ValidString(value) || utf8.RuneCountInString(value) > 128 || value != strings.TrimSpace(value) ||
				strings.ContainsFunc(value, func(r rune) bool { return unicode.IsControl(r) || r == '\u2028' || r == '\u2029' || r == '\ufeff' }) {
				return nil, nil, fmt.Errorf("invalid SIP password length or characters")
			}
		}
		values[field.ID] = value
	}
	numbers := make([]string, 0, len(in.Numbers))
	seen := map[string]bool{}
	for _, number := range in.Numbers {
		number = strings.Map(func(r rune) rune {
			if unicode.IsSpace(r) || strings.ContainsRune("()-", r) {
				return -1
			}
			return r
		}, number)
		if !e164.MatchString(number) {
			return nil, nil, fmt.Errorf("numbers must be E.164 with a leading +")
		}
		if seen[number] {
			return nil, nil, fmt.Errorf("numbers must be unique")
		}
		seen[number] = true
		numbers = append(numbers, number)
	}
	if len(numbers) == 0 {
		return nil, nil, fmt.Errorf("at least one number is required")
	}
	values["primary_number"] = numbers[0]
	return values, numbers, nil
}

func isIP(value string) bool {
	ip, err := netip.ParseAddr(value)
	return err == nil && ip.Zone() == ""
}

func (b *Binding) resolve(values map[string]string) string {
	if b == nil {
		return ""
	}
	if b.Literal != "" {
		return b.Literal
	}
	value := values[b.Input]
	switch b.Format {
	case "e164_no_plus":
		return strings.TrimPrefix(value, "+")
	case "international_00":
		return "00" + strings.TrimPrefix(value, "+")
	default:
		return value
	}
}

func checkTrunkUsers(trunk astconf.Trunk) error {
	for _, field := range []struct {
		name  string
		value string
	}{
		{"username", trunk.Username},
		{"from_user", trunk.FromUser},
		{"contact_user", trunk.ContactUser},
	} {
		if field.value != "" && !uriUser.MatchString(field.value) {
			return fmt.Errorf("%s contains characters or a length unsupported by astconf.Trunk", field.name)
		}
	}
	if trunk.AuthUsername != "" && (!authUser.MatchString(trunk.AuthUsername) || trunk.Password == "") {
		return fmt.Errorf("auth_username needs a SIP password and valid SIP user characters")
	}
	if trunk.Mode == astconf.TrunkAddress && trunk.Password != "" && trunk.Username == "" && trunk.AuthUsername == "" {
		return fmt.Errorf("password needs a SIP username")
	}
	return nil
}

func (v Variant) unsupported(transport Transport, index int, server *Server) []string {
	var paths []string
	for _, setting := range []struct {
		path string
		set  bool
	}{
		{"/outbound_proxy", v.OutboundProxy != nil && !isFalse(transport.UseOutboundProxy)},
		{"/caller_id", len(v.CallerID) > 0},
		{"/clir", v.CLIR != nil},
		{"/inbound", len(v.Inbound) > 0},
		{"/dial_formats", len(v.DialFormats) > 0},
		{"/emergency", v.Emergency != nil},
		{"/media/t38", v.Media.T38 != nil && *v.Media.T38},
		{"/media/dtmf", v.Media.DTMF != "" && v.Media.DTMF != "rfc4733"},
		{"/keep_alive", v.KeepAlive != nil && (v.KeepAlive.Method != "options" || v.KeepAlive.Seconds == nil || *v.KeepAlive.Seconds != 60 || v.KeepAlive.MinSeconds > 60)},
		{"/session_timers", v.SessionTimers != nil},
		{"/limits", v.Limits != nil},
		{"/nat", v.NAT != nil && (isFalse(v.NAT.ForceRPort) || isFalse(v.NAT.RewriteContact) || isFalse(v.NAT.SymmetricRTP) || len(v.NAT.Notes) > 0)},
		{"/quirks", len(v.Quirks) > 0},
		{"/registration/method", v.Registration != nil && v.Registration.Method == "rfc6140"},
		{"/registration/min_seconds", v.Registration != nil && v.Registration.MinSeconds != 0},
		{"/registration/max_seconds", v.Registration != nil && v.Registration.MaxSeconds != 0},
		{"/auth/realm", v.Auth != nil && v.Auth.Realm != ""},
		{"/auth/server_user", v.Auth != nil && v.Auth.ServerUser != nil},
		{"/auth/client_port", v.Auth != nil && v.Auth.ClientPort != 0},
	} {
		if setting.set {
			paths = append(paths, setting.path)
		}
	}
	if server.DNS == "naptr_srv" || (server.DNS == "address" && transport.Port == 0) {
		serverPath := "/registrar"
		if v.Mode == "address" {
			serverPath = "/peer"
		}
		paths = append(paths, serverPath+"/dns")
	}
	transportPath := fmt.Sprintf("/transports/%d", index)
	if transport.Scheme == "sips" {
		paths = append(paths, transportPath+"/scheme")
	}
	if transport.SRTP != nil && (transport.SRTP.Mode == "optional" || (transport.SRTP.Mode == "required" && (transport.Protocol != "tls" || transport.SRTP.Keying != "sdes"))) {
		paths = append(paths, transportPath+"/srtp")
	}
	return paths
}
