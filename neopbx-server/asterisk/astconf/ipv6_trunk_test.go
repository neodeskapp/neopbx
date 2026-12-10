package astconf

import (
	"reflect"
	"strings"
	"testing"
)

// A trunk whose next hop is an IPv6 address (a provider that names an IPv6
// proxy, #1134) sends on the IPv6 transport, writes the address in brackets
// and runs its audio over IPv6; a trunk to a host name stays on IPv4.
func TestATrunkToAnIPv6AddressUsesTheIPv6Transport(t *testing.T) {
	files := renderSample(t, func(c *Config) {
		c.System.IPv6Address = "::"
		c.Trunks[1].OutboundProxy = "2001:db8:100:657::1"
		c.Trunks[1].Host = "versatel.example"
		c.Trunks[0].Host = "2001:db8::7"
		c.Trunks[0].Match = []string{"2001:db8::/64"}
	})
	tr := files[FilePJSIPTrunks]
	reg := TrunkEndpoint("t1")
	for _, s := range sectionsNamed(t, tr, reg) {
		switch s["type"][0] {
		case "endpoint":
			if !reflect.DeepEqual(s["transport"], []string{TransportName6(TransportUDP)}) || !reflect.DeepEqual(s["rtp_ipv6"], []string{"yes"}) {
				t.Errorf("endpoint: transport %v rtp_ipv6 %v", s["transport"], s["rtp_ipv6"])
			}
			if !reflect.DeepEqual(s["outbound_proxy"], []string{`sip:[2001:db8:100:657::1]\;lr`}) {
				t.Errorf("endpoint outbound_proxy %v", s["outbound_proxy"])
			}
		case "registration":
			if !reflect.DeepEqual(s["transport"], []string{TransportName6(TransportUDP)}) {
				t.Errorf("registration transport %v", s["transport"])
			}
			if !reflect.DeepEqual(s["server_uri"], []string{"sip:versatel.example"}) {
				t.Errorf("registration server_uri %v", s["server_uri"])
			}
		}
	}
	addr := TrunkEndpoint("t2")
	for _, s := range sectionsNamed(t, tr, addr) {
		switch s["type"][0] {
		case "endpoint":
			if !reflect.DeepEqual(s["transport"], []string{TransportName6(TransportTCP)}) {
				t.Errorf("address trunk transport %v", s["transport"])
			}
		case "aor":
			if !reflect.DeepEqual(s["contact"], []string{`sip:[2001:db8::7]:5070\;transport=tcp`}) {
				t.Errorf("address trunk contact %v", s["contact"])
			}
		case "identify":
			if !reflect.DeepEqual(s["match"], []string{"2001:db8::7", "2001:db8::/64"}) {
				t.Errorf("address trunk match %v", s["match"])
			}
		}
	}

	// The same trunks to host names stay on the IPv4 transports.
	plain := renderSample(t, func(c *Config) { c.System.IPv6Address = "::" })[FilePJSIPTrunks]
	for _, s := range sectionsNamed(t, plain, reg) {
		if s["type"][0] == "endpoint" && (!reflect.DeepEqual(s["transport"], []string{TransportName(TransportUDP)}) || len(s["rtp_ipv6"]) > 0) {
			t.Errorf("an IPv4 trunk moved to IPv6: %v", s)
		}
	}
}

func TestATrunkToAnIPv6AddressNeedsIPv6(t *testing.T) {
	cfg := sampleConfig()
	cfg.Trunks[1].OutboundProxy = "2001:db8:100:657::1"
	err := Validate(cfg)
	if err == nil || !strings.Contains(err.Error(), "outbound_proxy") || !strings.Contains(err.Error(), "turn on SIP over IPv6") {
		t.Fatalf("Validate without IPv6 = %v", err)
	}
	cfg.System.IPv6Address = "::"
	if err := Validate(cfg); err != nil {
		t.Fatalf("Validate with IPv6: %v", err)
	}
	cfg.System.MediaAddress = "192.0.2.10"
	if err := Validate(cfg); err == nil || !strings.Contains(err.Error(), "binds audio to IPv4") {
		t.Fatalf("Validate with an IPv4 media address = %v", err)
	}

	// One listener address that is IPv6 is the IPv6 transport itself.
	cfg = sampleConfig()
	cfg.Trunks[1].OutboundProxy = "2001:db8:100:657::1"
	cfg.System.UDP.Address, cfg.System.TCP.Address, cfg.System.TLS.Address = "2001:db8::10", "2001:db8::10", "2001:db8::10"
	cfg.System.MediaAddress = "2001:db8::10"
	cfg.System.ExternalAddress = ""
	files, err := Render(cfg)
	if err != nil {
		t.Fatalf("Render on one IPv6 address: %v", err)
	}
	for _, s := range sectionsNamed(t, files[FilePJSIPTrunks], TrunkEndpoint("t1")) {
		if s["type"][0] == "endpoint" && !reflect.DeepEqual(s["transport"], []string{TransportName(TransportUDP)}) {
			t.Errorf("transport %v, want the listener's own", s["transport"])
		}
	}
}

// sectionsNamed returns the options of every section with that name (an
// endpoint, its aor, auth, registration and identify share it).
func sectionsNamed(t *testing.T, file []byte, name string) []map[string][]string {
	t.Helper()
	var out []map[string][]string
	var cur map[string][]string
	for _, line := range strings.Split(string(file), "\n") {
		line = strings.TrimSpace(line)
		if strings.HasPrefix(line, "[") {
			cur = nil
			if strings.HasPrefix(line, "["+name+"]") {
				cur = map[string][]string{}
				out = append(out, cur)
			}
			continue
		}
		if cur == nil || line == "" || strings.HasPrefix(line, ";") {
			continue
		}
		if k, v, ok := strings.Cut(line, "="); ok {
			k, v = strings.TrimSpace(k), strings.TrimSpace(v)
			cur[k] = append(cur[k], v)
		}
	}
	if len(out) == 0 {
		t.Fatalf("no section [%s]", name)
	}
	return out
}
