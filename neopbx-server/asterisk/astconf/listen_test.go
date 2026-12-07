package astconf

import (
	"errors"
	"reflect"
	"strings"
	"testing"
)

// With a media address every SIP listener binds to it and every device
// and trunk takes its audio there only (#278).
func TestAMediaAddressBindsSIPAndAudioToOneAddress(t *testing.T) {
	files := renderSample(t, func(c *Config) {
		c.System.UDP.Address, c.System.TCP.Address, c.System.TLS.Address = "192.0.2.20", "192.0.2.20", "192.0.2.20"
		c.System.MediaAddress = "192.0.2.20"
	})
	for _, p := range []struct {
		t    Transport
		bind string
	}{{TransportUDP, "192.0.2.20:5060"}, {TransportTCP, "192.0.2.20:5060"}, {TransportTLS, "192.0.2.20:5061"}} {
		if got := sectionOptions(t, files[FilePJSIPTransport], TransportName(p.t))["bind"]; !reflect.DeepEqual(got, []string{p.bind}) {
			t.Errorf("%s binds %v", TransportName(p.t), got)
		}
	}
	for file, name := range map[string]string{FilePJSIPDevices: "dev-d1a2", FilePJSIPTrunks: "trk-t1"} {
		o := sectionOptions(t, files[file], name)
		if !reflect.DeepEqual(o["media_address"], []string{"192.0.2.20"}) || !reflect.DeepEqual(o["bind_rtp_to_media_address"], []string{"yes"}) {
			t.Errorf("%s: media %v, bind %v", name, o["media_address"], o["bind_rtp_to_media_address"])
		}
	}
	// Without one nothing is bound.
	plain := renderSample(t, nil)
	if o := sectionOptions(t, plain[FilePJSIPDevices], "dev-d1a2"); len(o["media_address"]) != 0 {
		t.Errorf("a media address without the setting: %v", o["media_address"])
	}
	for _, tc := range []struct {
		edit  func(*Config)
		field string
	}{
		{func(c *Config) { c.System.MediaAddress = "pbx.example.com" }, "system.media_address"},
		{func(c *Config) { c.System.MediaAddress = "0.0.0.0" }, "system.media_address"},
		{func(c *Config) { c.System.ExternalAddress = "2001:db8::8" }, "system.external_address"},
		{func(c *Config) {
			c.System.MediaAddress, c.System.ExternalAddress = "fd00::8", "203.0.113.10"
		}, "system.media_address"},
		{func(c *Config) { c.System.MediaAddress, c.System.IPv6Address = "192.0.2.20", "::" }, "system.ipv6_address"},
		{func(c *Config) { c.System.TLSCiphers = "AES128-SHA; rm -rf" }, "system.tls_ciphers"},
	} {
		cfg := sampleConfig()
		tc.edit(&cfg)
		var ve ValidationError
		if err := Validate(cfg); !errors.As(err, &ve) || !strings.Contains(ve.Error(), tc.field) {
			t.Errorf("want an error on %s, got %v", tc.field, err)
		}
	}
}

// SIP over TLS takes only ECDHE suites with AEAD for TLS 1.2, unless the
// settings name others (#300).
func TestTheTLSTransportTakesOnlyAEADSuites(t *testing.T) {
	o := sectionOptions(t, renderSample(t, nil)[FilePJSIPTransport], TransportName(TransportTLS))
	if !reflect.DeepEqual(o["cipher"], []string{DefaultTLSCiphers}) {
		t.Fatalf("cipher %v", o["cipher"])
	}
	for _, c := range strings.Split(DefaultTLSCiphers, ",") {
		if !strings.HasPrefix(c, "ECDHE-") || !(strings.Contains(c, "GCM") || strings.Contains(c, "CHACHA20-POLY1305")) {
			t.Errorf("%s is no ECDHE suite with AEAD", c)
		}
	}
	o = sectionOptions(t, renderSample(t, func(c *Config) { c.System.TLSCiphers = "ECDHE-RSA-AES128-SHA256" })[FilePJSIPTransport], TransportName(TransportTLS))
	if !reflect.DeepEqual(o["cipher"], []string{"ECDHE-RSA-AES128-SHA256"}) {
		t.Fatalf("the setting's cipher %v", o["cipher"])
	}
}

// With an external address the From of what Asterisk sends a phone names
// that address, as Contact and Via do (#277). A web caller keeps its own
// domain.
func TestDevicesGetTheExternalAddressInFrom(t *testing.T) {
	files := renderSample(t, func(c *Config) { c.System.ExternalAddress = "203.0.113.10" })
	if o := sectionOptions(t, files[FilePJSIPDevices], "dev-d1a2"); !reflect.DeepEqual(o["from_domain"], []string{"203.0.113.10"}) {
		t.Errorf("desk phone from_domain %v", o["from_domain"])
	}
	if o := sectionOptions(t, files[FilePJSIPDevices], "dev-w9c8"); !reflect.DeepEqual(o["from_domain"], []string{WebRTCFromDomain}) {
		t.Errorf("web caller from_domain %v", o["from_domain"])
	}
	if o := sectionOptions(t, renderSample(t, func(c *Config) { c.System.ExternalAddress = "" })[FilePJSIPDevices], "dev-d1a2"); len(o["from_domain"]) != 0 {
		t.Errorf("from_domain without an external address: %v", o["from_domain"])
	}
}

// A web caller's call survives a network change: Asterisk hangs it up
// only after 45 seconds without audio (300 on hold) and sends it no
// session timer refresh, which would end it on a socket that reconnects.
// Desk phones keep Asterisk's defaults.
func TestWebCallersSurviveANetworkChange(t *testing.T) {
	files := renderSample(t, nil)
	web := sectionOptions(t, files[FilePJSIPDevices], "dev-w9c8")
	for k, want := range map[string]string{"rtp_timeout": "45", "rtp_timeout_hold": "300", "timers": "no"} {
		if !reflect.DeepEqual(web[k], []string{want}) {
			t.Errorf("web caller %s = %v, want %s", k, web[k], want)
		}
	}
	desk := sectionOptions(t, files[FilePJSIPDevices], "dev-d1a2")
	for _, k := range []string{"rtp_timeout", "rtp_timeout_hold", "timers"} {
		if len(desk[k]) != 0 {
			t.Errorf("desk phone %s = %v", k, desk[k])
		}
	}
}
