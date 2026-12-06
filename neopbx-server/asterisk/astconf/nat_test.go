package astconf

import (
	"bytes"
	"net/netip"
	"os"
	"path/filepath"
	"slices"
	"testing"
)

func TestNATTransportGoldens(t *testing.T) {
	addresses := []netip.Addr{
		netip.MustParseAddr("10.10.10.86"),
		netip.MustParseAddr("203.0.113.20"),
		netip.MustParseAddr("169.254.100.20"),
		netip.MustParseAddr("127.0.0.1"),
		netip.MustParseAddr("fd00::7"),
		netip.MustParseAddr("2001:db8::8"),
		netip.MustParseAddr("::1"),
		netip.MustParseAddr("fe80::a"),
		netip.MustParseAddr("::ffff:10.10.10.86"),
		netip.MustParseAddr("100.64.10.1"),
	}
	for _, tc := range []struct {
		name, external, media, ipv6 string
		admin                       []string
	}{
		{name: "without-external", admin: []string{"10.66.66.0/24"}},
		{name: "external", external: "203.0.113.10", admin: []string{"10.66.66.0/24", "10.10.10.85/32"}},
		{name: "covered", external: "203.0.113.10", admin: []string{"10.10.10.86/24", "127.0.0.1/32", "10.10.10.0/24"}},
		{name: "dual-stack", external: "203.0.113.10", ipv6: "::"},
		{name: "one-bind", external: "203.0.113.10", media: "10.10.10.86"},
	} {
		t.Run(tc.name, func(t *testing.T) {
			cfg := sampleConfig()
			s := &cfg.System
			s.ExternalAddress, s.LocalNetworks, s.IPv6Address = tc.external, tc.admin, tc.ipv6
			s.InterfaceAddresses = slices.Clone(addresses)
			if tc.media != "" {
				s.MediaAddress = tc.media
				s.UDP.Address, s.TCP.Address, s.TLS.Address = tc.media, tc.media, tc.media
			}
			files, err := Render(cfg)
			if err != nil {
				t.Fatal(err)
			}
			got := files[FilePJSIPTransport]
			slices.Reverse(s.InterfaceAddresses)
			reversed, err := Render(cfg)
			if err != nil || !bytes.Equal(got, reversed[FilePJSIPTransport]) {
				t.Fatal("transport configuration depends on interface order")
			}
			path := filepath.Join("testdata", "nat", tc.name+".conf")
			if *update {
				if err := os.WriteFile(path, got, 0o644); err != nil {
					t.Fatal(err)
				}
			}
			want, err := os.ReadFile(path)
			if err != nil {
				t.Fatal(err)
			}
			if !bytes.Equal(got, want) {
				t.Errorf("transports differ from %s:\n%s", path, got)
			}
		})
	}
}

func TestNATAutomaticNetworksAreSortedAndUnique(t *testing.T) {
	s := System{
		ExternalAddress: "203.0.113.10",
		InterfaceAddresses: []netip.Addr{
			netip.MustParseAddr("127.0.0.1"),
			netip.MustParseAddr("10.10.10.86"),
			netip.MustParseAddr("127.0.0.1"),
		},
	}
	want := []string{"10.10.10.86/32", "127.0.0.1/32"}
	if got := s.AutomaticLocalNetworks(); !slices.Equal(got, want) {
		t.Errorf("automatic local networks %v, want %v", got, want)
	}
}

func TestNATMediaWarning(t *testing.T) {
	s := System{InterfaceAddresses: []netip.Addr{netip.MustParseAddr("10.0.0.2")}}
	if s.NATMayAdvertisePrivateMedia() {
		t.Error("warning without NAT")
	}
	s.ExternalAddress = "203.0.113.10"
	if s.NATMayAdvertisePrivateMedia() {
		t.Error("warning for a private interface covered by an automatic local network")
	}
	s.LocalNetworks = []string{"0.0.0.0/0"}
	if !s.NATMayAdvertisePrivateMedia() {
		t.Error("no warning when the admin list treats every peer as local")
	}
	s.LocalNetworks = nil
	s.InterfaceAddresses = nil
	if !s.NATMayAdvertisePrivateMedia() {
		t.Error("no warning when own addresses are unavailable")
	}
	s.MediaAddress = "10.0.0.2"
	if s.NATMayAdvertisePrivateMedia() {
		t.Error("warning for an explicit private media address covered by an automatic local network")
	}
	s.ExternalAddress = "10.0.0.1"
	if !s.NATMayAdvertisePrivateMedia() {
		t.Error("no warning when the configured external address is private")
	}
}
