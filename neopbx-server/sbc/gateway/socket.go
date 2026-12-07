package gateway

import (
	"context"
	"net"
	"net/netip"
	"syscall"
)

// listenUDPShared opens the SIP port with SO_REUSEADDR, so the socket of
// SIP plug and play can join 224.0.1.75 on the same port.
func listenUDPShared(at netip.AddrPort) (*net.UDPConn, error) {
	lc := net.ListenConfig{Control: func(network, address string, c syscall.RawConn) error {
		var serr error
		err := c.Control(func(fd uintptr) { serr = setReuseAddr(fd) })
		if err != nil {
			return err
		}
		return serr
	}}
	pc, err := lc.ListenPacket(context.Background(), "udp", at.String())
	if err != nil {
		return nil, err
	}
	return pc.(*net.UDPConn), nil
}
