package astconf

import (
	"reflect"
	"strings"
	"testing"
)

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
