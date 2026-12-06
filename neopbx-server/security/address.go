package security

import (
	"errors"
	"fmt"
	"net/netip"
	"strings"
)

// The errors of ParseAddress.
var (
	// ErrAddress is text that is no address, network or range.
	ErrAddress = errors.New("security: not an address, a network or a range")
	// ErrTooWide is a network or range wider than MinBitsV4 or MinBitsV6.
	ErrTooWide = errors.New("security: the network is too wide")
	// ErrProtected is a network that holds a loopback or unspecified
	// address: the server's own connections to Asterisk come from there.
	ErrProtected = errors.New("security: the network holds the server's own addresses")
)

// The widest networks an entry may name: an IPv4 /8 and an IPv6 /16. A
// wider entry would shut out a large part of the internet by one typing
// error.
const (
	MinBitsV4 = 8
	MinBitsV6 = 16
)

// Network is one entry of the address list in its two forms: the text
// people read and write, and the networks it stands for.
type Network struct {
	// Text is the canonical form: "203.0.113.7", "203.0.113.0/24",
	// "2001:db8::/48" or a range "203.0.113.10-203.0.113.20".
	Text string
	// Prefixes are the networks that make up the entry, smallest number
	// that covers a range exactly.
	Prefixes []netip.Prefix
}

// ParseAddress reads an address, a network in CIDR form or a range of two
// addresses of one family joined by a hyphen. An IPv4-mapped IPv6 address
// counts as its IPv4 address. Networks come back masked
// ("203.0.113.9/24" is "203.0.113.0/24"), and a range that is exactly one
// network is written as that network.
func ParseAddress(s string) (Network, error) {
	s = strings.TrimSpace(s)
	if s == "" {
		return Network{}, ErrAddress
	}
	var n Network
	switch {
	case strings.Contains(s, "/"):
		p, err := netip.ParsePrefix(s)
		if err != nil || p.Addr().Zone() != "" {
			return Network{}, fmt.Errorf("%w: %q", ErrAddress, s)
		}
		p = unmapPrefix(p).Masked()
		n = Network{Text: prefixText(p), Prefixes: []netip.Prefix{p}}
	case strings.Contains(s, "-"):
		a, b, _ := strings.Cut(s, "-")
		from, err1 := parseAddr(a)
		to, err2 := parseAddr(b)
		if err1 != nil || err2 != nil || from.Is4() != to.Is4() || to.Less(from) {
			return Network{}, fmt.Errorf("%w: %q", ErrAddress, s)
		}
		ps := RangePrefixes(from, to)
		n = Network{Text: from.String() + "-" + to.String(), Prefixes: ps}
		if len(ps) == 1 {
			n.Text = prefixText(ps[0])
		}
	default:
		a, err := parseAddr(s)
		if err != nil {
			return Network{}, fmt.Errorf("%w: %q", ErrAddress, s)
		}
		p := netip.PrefixFrom(a, a.BitLen())
		n = Network{Text: a.String(), Prefixes: []netip.Prefix{p}}
	}
	for _, p := range n.Prefixes {
		if p.Addr().Is4() && p.Bits() < MinBitsV4 || p.Addr().Is6() && p.Bits() < MinBitsV6 {
			return Network{}, fmt.Errorf("%w: %q", ErrTooWide, s)
		}
		if Protected(p) {
			return Network{}, fmt.Errorf("%w: %q", ErrProtected, s)
		}
	}
	return n, nil
}

// Protected reports whether a network holds a loopback or the
// unspecified address. Such addresses are never blocked: the server
// reaches Asterisk and proxies the web caller from there.
func Protected(p netip.Prefix) bool {
	for _, a := range []netip.Addr{netip.MustParseAddr("127.0.0.1"), netip.IPv4Unspecified(), netip.IPv6Loopback(), netip.IPv6Unspecified()} {
		if p.Contains(a) {
			return true
		}
	}
	// 127.0.0.0/8 as a whole: a block of 127.0.0.2 shuts nothing out
	// that matters, but it is never an attacker's address either.
	return p.Addr().Is4() && p.Addr().As4()[0] == 127
}

// ParseIP reads a client address as the server sees it: with or without a
// port, IPv4-mapped IPv6 as IPv4, without a zone.
func ParseIP(s string) (netip.Addr, bool) {
	s = strings.TrimSpace(s)
	if ap, err := netip.ParseAddrPort(s); err == nil {
		return ap.Addr().Unmap().WithZone(""), true
	}
	a, err := netip.ParseAddr(strings.Trim(s, "[]"))
	if err != nil {
		return netip.Addr{}, false
	}
	return a.Unmap().WithZone(""), true
}

// HostKey is the network an automatic block covers for an address: the
// address itself for IPv4, its /64 for IPv6, because an IPv6 host usually
// holds a whole /64 and can send from any address in it.
func HostKey(a netip.Addr) netip.Prefix {
	a = a.Unmap().WithZone("")
	if a.Is6() {
		p, _ := a.Prefix(64)
		return p
	}
	return netip.PrefixFrom(a, 32)
}

func parseAddr(s string) (netip.Addr, error) {
	a, err := netip.ParseAddr(strings.TrimSpace(s))
	if err != nil || a.Zone() != "" {
		return netip.Addr{}, ErrAddress
	}
	return a.Unmap(), nil
}

func unmapPrefix(p netip.Prefix) netip.Prefix {
	if p.Addr().Is4In6() && p.Bits() >= 96 {
		return netip.PrefixFrom(p.Addr().Unmap(), p.Bits()-96)
	}
	return p
}

// prefixText writes a host network as its address, others in CIDR form.
func prefixText(p netip.Prefix) string {
	if p.Bits() == p.Addr().BitLen() {
		return p.Addr().String()
	}
	return p.String()
}

// RangePrefixes returns the fewest networks that cover from to to exactly.
// Both must be of one family and from must not come after to.
func RangePrefixes(from, to netip.Addr) []netip.Prefix {
	var out []netip.Prefix
	start := from
	for {
		bits := start.BitLen()
		// Grow the network while it still starts at start and ends at or
		// before to.
		for bits > 0 {
			p := netip.PrefixFrom(start, bits-1).Masked()
			if p.Addr() != start || to.Less(LastAddr(p)) {
				break
			}
			bits--
		}
		p := netip.PrefixFrom(start, bits)
		out = append(out, p)
		last := LastAddr(p)
		if last == to || !last.Less(to) {
			return out
		}
		start = last.Next()
	}
}

// LastAddr is the highest address of a network.
func LastAddr(p netip.Prefix) netip.Addr {
	p = p.Masked()
	b := p.Addr().AsSlice()
	for i := p.Bits(); i < len(b)*8; i++ {
		b[i/8] |= 0x80 >> (i % 8)
	}
	a, _ := netip.AddrFromSlice(b)
	return a
}
