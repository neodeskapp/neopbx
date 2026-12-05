package astconf

import (
	"reflect"
	"testing"
)

// With an IPv6 address every SIP listener gets an IPv6 transport on the
// same port, without the NAT settings, and devices are reached on the
// transport of their contact's address family (#154).
func TestIPv6AddsATransportPerListenerWithoutNAT(t *testing.T) {
	files := renderSample(t, func(c *Config) {
		c.System.IPv6Address = "::"
		c.System.ExternalAddress = "203.0.113.10"
		c.System.LocalNetworks = []string{"192.168.0.0/16"}
	})
	tr := files[FilePJSIPTransport]
	for _, p := range []struct {
		t    Transport
		bind string
	}{{TransportUDP, "[::]:5060"}, {TransportTCP, "[::]:5060"}, {TransportTLS, "[::]:5061"}} {
		v6 := sectionOptions(t, tr, TransportName6(p.t))
		if v6 == nil {
			t.Fatalf("no %s", TransportName6(p.t))
		}
		if !reflect.DeepEqual(v6["bind"], []string{p.bind}) || !reflect.DeepEqual(v6["protocol"], []string{string(p.t)}) {
			t.Errorf("%s: %v", TransportName6(p.t), v6)
		}
		for _, o := range []string{"external_signaling_address", "external_media_address", "local_net"} {
			if len(v6[o]) > 0 {
				t.Errorf("%s has %s %v", TransportName6(p.t), o, v6[o])
			}
		}
		v4 := sectionOptions(t, tr, TransportName(p.t))
		if !reflect.DeepEqual(v4["external_signaling_address"], []string{"203.0.113.10"}) || !reflect.DeepEqual(v4["local_net"], []string{"192.168.0.0/16"}) {
			t.Errorf("%s lost its NAT settings: %v", TransportName(p.t), v4)
		}
	}
	if v6 := sectionOptions(t, tr, TransportName6(TransportTLS)); len(v6["cert_file"]) != 1 || !reflect.DeepEqual(v6["verify_server"], []string{"yes"}) {
		t.Errorf("the IPv6 TLS transport lacks the TLS settings: %v", v6)
	}
	transports := endpointOptions(t, files[FilePJSIPDevices], "transport")
	if got := transports[DeviceEndpoint("d1a2")]; len(got) != 0 {
		t.Errorf("a UDP device is pinned to %v", got)
	}
	if got := transports[DeviceEndpoint("d2b3")]; len(got) != 0 {
		t.Errorf("a TLS device is pinned to %v", got)
	}
	// A web caller is reached over the WebSocket it registered on, so it
	// names no transport with IPv6 either
	if got := transports[DeviceEndpoint("w9c8")]; len(got) != 0 {
		t.Errorf("the web caller is pinned to %v", got)
	}
	for ep, v := range endpointOptions(t, files[FilePJSIPDevices], "rtp_ipv6") {
		if !reflect.DeepEqual(v, []string{"yes"}) {
			t.Errorf("%s: rtp_ipv6 %v", ep, v)
		}
	}

	// Without the address nothing of it is there.
	files = renderSample(t, nil)
	if sectionOptions(t, files[FilePJSIPTransport], TransportName6(TransportUDP)) != nil {
		t.Error("an IPv6 transport without IPv6")
	}
	if got := endpointOptions(t, files[FilePJSIPDevices], "transport")[DeviceEndpoint("d1a2")]; !reflect.DeepEqual(got, []string{TransportName(TransportUDP)}) {
		t.Errorf("without IPv6 the UDP device's transport is %v", got)
	}
}
