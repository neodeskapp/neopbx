package sbc

import (
	"crypto/sha256"
	"encoding/binary"
	"net/netip"
	"strconv"
	"strings"
)

// SessionID is the id of a media session: one m= line of one call. Both
// ends of the tunnel compute it from the Call-ID and the line's index, so
// they need not tell each other.
func SessionID(callID string, index int) uint32 {
	sum := sha256.Sum256([]byte(callID + "\x00" + strconv.Itoa(index)))
	return binary.BigEndian.Uint32(sum[:4])
}

// MediaLine is where one m= line of an SDP wants its media.
type MediaLine struct {
	Index int
	Kind  string // audio, video, image
	Addr  netip.Addr
	Port  int
	// RTCPPort is the port of a=rtcp, else Port+1; Port with a=rtcp-mux.
	RTCPPort int
}

// sdpLines splits an SDP body into its lines without line ends.
func sdpLines(body []byte) []string {
	lines := strings.Split(strings.ReplaceAll(string(body), "\r\n", "\n"), "\n")
	for len(lines) > 0 && lines[len(lines)-1] == "" {
		lines = lines[:len(lines)-1]
	}
	return lines
}

// connAddr reads the address of "c=IN IP4 192.0.2.1" (a multicast
// suffix such as /127 is dropped).
func connAddr(line string) (netip.Addr, bool) {
	f := strings.Fields(strings.TrimPrefix(line, "c="))
	if len(f) < 3 {
		return netip.Addr{}, false
	}
	a, _, _ := strings.Cut(f[2], "/")
	addr, err := netip.ParseAddr(a)
	return addr, err == nil
}

// MediaLines reads where each m= line of an SDP wants its media. A line
// with port 0 (a stream that is off) is listed with Port 0.
func MediaLines(body []byte) []MediaLine {
	var out []MediaLine
	var session netip.Addr
	index := -1
	for _, line := range sdpLines(body) {
		switch {
		case strings.HasPrefix(line, "c="):
			a, ok := connAddr(line)
			if !ok {
				continue
			}
			if index < 0 {
				session = a
			} else {
				out[index].Addr = a
			}
		case strings.HasPrefix(line, "m="):
			f := strings.Fields(strings.TrimPrefix(line, "m="))
			port := 0
			if len(f) >= 2 {
				p, _, _ := strings.Cut(f[1], "/")
				port, _ = strconv.Atoi(p)
			}
			kind := ""
			if len(f) > 0 {
				kind = f[0]
			}
			index++
			rtcp := 0
			if port > 0 {
				rtcp = port + 1
			}
			out = append(out, MediaLine{Index: index, Kind: kind, Addr: session, Port: port, RTCPPort: rtcp})
		case index >= 0 && strings.HasPrefix(line, "a=rtcp-mux"):
			out[index].RTCPPort = out[index].Port
		case index >= 0 && strings.HasPrefix(line, "a=rtcp:"):
			f := strings.Fields(strings.TrimPrefix(line, "a=rtcp:"))
			if len(f) > 0 {
				if p, err := strconv.Atoi(f[0]); err == nil && p > 0 {
					out[index].RTCPPort = p
				}
			}
		}
	}
	return out
}

// Local is the address of one end's socket for a media line, which the
// SDP that goes to that end's party must name.
type Local struct {
	Addr     netip.Addr
	Port     int
	RTCPPort int
}

// RewriteSDP points every m= line whose port is not 0 at the socket that
// local gives for its index: the c= lines, the address of o= and the port
// of m= and a=rtcp. A line local has no socket for keeps its port 0 so
// the far end does not send to an address nobody relays.
func RewriteSDP(body []byte, local func(index int) (Local, bool)) []byte {
	lines := sdpLines(body)
	// The address every c= gets: the first socket's. Both ends bind every
	// socket of a call to the same address.
	var addr netip.Addr
	for _, ml := range MediaLines(body) {
		if ml.Port == 0 {
			continue
		}
		if l, ok := local(ml.Index); ok {
			addr = l.Addr
			break
		}
	}
	ipv := func(a netip.Addr) string {
		if a.Is6() && !a.Is4In6() {
			return "IP6"
		}
		return "IP4"
	}
	out := make([]string, 0, len(lines))
	index := -1
	var cur Local
	var have bool
	for _, line := range lines {
		switch {
		case strings.HasPrefix(line, "o=") && addr.IsValid():
			f := strings.Fields(line)
			if len(f) == 6 {
				f[4], f[5] = ipv(addr), addr.Unmap().String()
				line = strings.Join(f, " ")
			}
		case strings.HasPrefix(line, "c=") && addr.IsValid():
			line = "c=IN " + ipv(addr) + " " + addr.Unmap().String()
		case strings.HasPrefix(line, "m="):
			index++
			f := strings.Fields(line)
			cur, have = Local{}, false
			if len(f) >= 2 && f[1] != "0" {
				if l, ok := local(index); ok {
					cur, have = l, true
					f[1] = strconv.Itoa(l.Port)
				} else {
					f[1] = "0"
				}
				line = strings.Join(f, " ")
			}
		case strings.HasPrefix(line, "a=rtcp:") && have:
			line = "a=rtcp:" + strconv.Itoa(cur.RTCPPort)
		case strings.HasPrefix(line, "a=candidate:") || strings.HasPrefix(line, "a=ice-") || line == "a=end-of-candidates":
			// ICE candidates name addresses of the other side of the
			// tunnel; the relay is the only path.
			continue
		}
		out = append(out, line)
	}
	return []byte(strings.Join(out, "\r\n") + "\r\n")
}
