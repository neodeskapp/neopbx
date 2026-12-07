package sbc

import (
	"errors"
	"math/rand/v2"
	"net"
	"net/netip"
	"sync"
	"sync/atomic"
	"time"
)

// Media relays the audio of one end of the tunnel: a pair of UDP sockets
// (RTP and RTCP) per media session toward the end's own party, the phones
// on the gateway, Asterisk on the server. What arrives on a socket goes
// into the tunnel with Send; what comes out of the tunnel goes to the
// party from the socket of its session (Deliver).
//
// Each end learns where its party wants media from the SDP that comes
// from its side (Learn), and rewrites the SDP that goes to its side so the
// party sends to the session's socket (Local). docs/sbc.md, "Audio".
type Media struct {
	// Bind is the address the sockets are bound to; Advertise the one the
	// SDP names (the gateway binds to the LAN address it advertises, the
	// server to the site's loopback address).
	Bind, Advertise netip.Addr
	// PortLo and PortHi limit the ports; 0 takes any the system gives.
	PortLo, PortHi int
	// Target, when valid, replaces the address of every SDP this end
	// learns from: the server always sends to its own Asterisk, whatever
	// address Asterisk names in its SDP.
	Target netip.Addr
	// Send puts a datagram into the tunnel.
	Send func(datagram []byte)
	// Idle ends a session that saw no packet for this long; 0 is 5 minutes.
	Idle time.Duration

	mu       sync.Mutex
	sessions map[uint32]*session
	calls    map[string]*callState
	closed   bool

	PacketsIn, PacketsOut, BytesIn, BytesOut atomic.Uint64
}

type callState struct {
	ids         []uint32
	established bool
}

type session struct {
	id         uint32
	rtp, rtcp  *net.UDPConn
	mu         sync.Mutex
	target     netip.AddrPort
	rtcpTarget netip.AddrPort
	last       atomic.Int64
}

// ErrNoPorts is a port range with no free pair left.
var ErrNoPorts = errors.New("sbc: no free media ports")

func (m *Media) init() {
	if m.sessions == nil {
		m.sessions = map[uint32]*session{}
		m.calls = map[string]*callState{}
	}
}

// Sessions is the number of open media sessions.
func (m *Media) Sessions() int {
	m.mu.Lock()
	defer m.mu.Unlock()
	return len(m.sessions)
}

// open returns the session of a call's media line, making its sockets.
func (m *Media) open(callID string, index int) (*session, error) {
	id := SessionID(callID, index)
	m.mu.Lock()
	defer m.mu.Unlock()
	m.init()
	if m.closed {
		return nil, net.ErrClosed
	}
	if s, ok := m.sessions[id]; ok {
		return s, nil
	}
	rtp, rtcp, err := m.listenPair()
	if err != nil {
		return nil, err
	}
	s := &session{id: id, rtp: rtp, rtcp: rtcp}
	s.last.Store(time.Now().UnixNano())
	m.sessions[id] = s
	cs := m.calls[callID]
	if cs == nil {
		cs = &callState{}
		m.calls[callID] = cs
	}
	cs.ids = append(cs.ids, id)
	go m.read(s, rtp, false)
	go m.read(s, rtcp, true)
	return s, nil
}

// listenPair binds an RTP socket on an even port and the RTCP socket on
// the next one.
func (m *Media) listenPair() (*net.UDPConn, *net.UDPConn, error) {
	bind := m.Bind
	if !bind.IsValid() {
		bind = netip.IPv4Unspecified()
	}
	if m.PortLo == 0 {
		for range 50 {
			rtp, err := net.ListenUDP("udp", net.UDPAddrFromAddrPort(netip.AddrPortFrom(bind, 0)))
			if err != nil {
				return nil, nil, err
			}
			port := rtp.LocalAddr().(*net.UDPAddr).Port
			rtcp, err := net.ListenUDP("udp", net.UDPAddrFromAddrPort(netip.AddrPortFrom(bind, uint16(port+1))))
			if err == nil {
				return rtp, rtcp, nil
			}
			rtp.Close()
		}
		return nil, nil, ErrNoPorts
	}
	pairs := (m.PortHi - m.PortLo + 1) / 2
	start := rand.IntN(pairs)
	for i := range pairs {
		port := m.PortLo + 2*((start+i)%pairs)
		if m.PortLo%2 == 1 {
			port++
		}
		if port+1 > m.PortHi {
			continue
		}
		rtp, err := net.ListenUDP("udp", net.UDPAddrFromAddrPort(netip.AddrPortFrom(bind, uint16(port))))
		if err != nil {
			continue
		}
		rtcp, err := net.ListenUDP("udp", net.UDPAddrFromAddrPort(netip.AddrPortFrom(bind, uint16(port+1))))
		if err != nil {
			rtp.Close()
			continue
		}
		return rtp, rtcp, nil
	}
	return nil, nil, ErrNoPorts
}

// read sends what the party sends to a socket into the tunnel. The party
// may send from another port than its SDP names (a phone behind its own
// NAT, Asterisk's RTCP); the session follows the source port as long as
// the address is the one it learned.
func (m *Media) read(s *session, c *net.UDPConn, rtcp bool) {
	buf := make([]byte, 2048)
	for {
		n, from, err := c.ReadFromUDPAddrPort(buf)
		if err != nil {
			return
		}
		from = netip.AddrPortFrom(from.Addr().Unmap(), from.Port())
		s.mu.Lock()
		t := s.target
		if rtcp {
			t = s.rtcpTarget
		}
		if !t.IsValid() || t.Addr() != from.Addr() {
			s.mu.Unlock()
			continue
		}
		if t != from {
			if rtcp {
				s.rtcpTarget = from
			} else {
				s.target = from
			}
		}
		s.mu.Unlock()
		s.last.Store(time.Now().UnixNano())
		m.PacketsOut.Add(1)
		m.BytesOut.Add(uint64(n))
		if m.Send != nil {
			m.Send(Datagram(s.id, rtcp, buf[:n]))
		}
	}
}

// Deliver sends a datagram from the tunnel to the party, from its
// session's socket. A session this end has not opened yet drops it.
func (m *Media) Deliver(datagram []byte) {
	id, rtcp, packet, err := ParseDatagram(datagram)
	if err != nil {
		return
	}
	m.mu.Lock()
	s := m.sessions[id]
	m.mu.Unlock()
	if s == nil {
		return
	}
	s.mu.Lock()
	t, c := s.target, s.rtp
	if rtcp {
		t, c = s.rtcpTarget, s.rtcp
	}
	s.mu.Unlock()
	if !t.IsValid() {
		return
	}
	s.last.Store(time.Now().UnixNano())
	// Counted before the write, so a reader that saw the packet arrive
	// also sees it counted.
	m.PacketsIn.Add(1)
	m.BytesIn.Add(uint64(len(packet)))
	if _, err := c.WriteToUDPAddrPort(packet, t); err != nil {
		m.PacketsIn.Add(^uint64(0))
		m.BytesIn.Add(^uint64(len(packet) - 1))
	}
}

// Learn reads the SDP of a message from this end's party: where it wants
// each media line's audio. It opens the sessions, so audio from the other
// end can go out at once.
func (m *Media) Learn(msg *Message) {
	if !msg.HasSDP() {
		return
	}
	for _, ml := range MediaLines(msg.Body) {
		if ml.Port == 0 || !ml.Addr.IsValid() {
			continue
		}
		s, err := m.open(msg.CallID(), ml.Index)
		if err != nil {
			continue
		}
		addr := ml.Addr.Unmap()
		if m.Target.IsValid() {
			addr = m.Target
		}
		s.mu.Lock()
		s.target = netip.AddrPortFrom(addr, uint16(ml.Port))
		s.rtcpTarget = netip.AddrPortFrom(addr, uint16(ml.RTCPPort))
		s.mu.Unlock()
	}
}

// Rewrite points the SDP of a message that goes to this end's party at
// the sessions' sockets, opening them. A media line without a socket (no
// free port) is turned off in the SDP.
func (m *Media) Rewrite(msg *Message) {
	if !msg.HasSDP() {
		return
	}
	callID := msg.CallID()
	msg.Body = RewriteSDP(msg.Body, func(index int) (Local, bool) {
		s, err := m.open(callID, index)
		if err != nil {
			return Local{}, false
		}
		port := s.rtp.LocalAddr().(*net.UDPAddr).Port
		adv := m.Advertise
		if !adv.IsValid() {
			adv = m.Bind
		}
		return Local{Addr: adv, Port: port, RTCPPort: port + 1}, true
	})
}

// Follow ends a call's sessions when the message ends the call: a BYE or
// CANCEL, or a final failure of an INVITE before any INVITE of the call
// was answered. Call it for every message in either direction.
func (m *Media) Follow(msg *Message) {
	callID := msg.CallID()
	switch {
	case msg.Request && (msg.Method == "BYE" || msg.Method == "CANCEL"):
		m.End(callID)
	case !msg.Request && msg.CSeqMethod() == "INVITE" && msg.Status >= 200 && msg.Status < 300:
		m.mu.Lock()
		if cs := m.calls[callID]; cs != nil {
			cs.established = true
		}
		m.mu.Unlock()
	case !msg.Request && msg.CSeqMethod() == "INVITE" && msg.Status >= 300:
		m.mu.Lock()
		cs := m.calls[callID]
		end := cs != nil && !cs.established
		m.mu.Unlock()
		if end {
			m.End(callID)
		}
	}
}

// End closes a call's sessions.
func (m *Media) End(callID string) {
	m.mu.Lock()
	cs := m.calls[callID]
	delete(m.calls, callID)
	var list []*session
	if cs != nil {
		for _, id := range cs.ids {
			if s := m.sessions[id]; s != nil {
				list = append(list, s)
				delete(m.sessions, id)
			}
		}
	}
	m.mu.Unlock()
	for _, s := range list {
		s.rtp.Close()
		s.rtcp.Close()
	}
}

// Sweep ends the sessions without a packet for Idle, and their calls.
func (m *Media) Sweep(now time.Time) {
	idle := m.Idle
	if idle <= 0 {
		idle = 5 * time.Minute
	}
	m.mu.Lock()
	var ended []string
	for callID, cs := range m.calls {
		quiet := true
		for _, id := range cs.ids {
			if s := m.sessions[id]; s != nil && now.Sub(time.Unix(0, s.last.Load())) < idle {
				quiet = false
			}
		}
		if quiet {
			ended = append(ended, callID)
		}
	}
	m.mu.Unlock()
	for _, c := range ended {
		m.End(c)
	}
}

// Close ends every session; later calls open none.
func (m *Media) Close() {
	m.mu.Lock()
	m.closed = true
	calls := make([]string, 0, len(m.calls))
	for c := range m.calls {
		calls = append(calls, c)
	}
	m.mu.Unlock()
	for _, c := range calls {
		m.End(c)
	}
}
