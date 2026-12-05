package main

import (
	"fmt"

	"github.com/neodeskapp/neopbx/neopbx-server/console/config"
)

// listener is a TCP port the start opens or must leave free, and the
// setting that names it.
type listener struct {
	port    int
	setting string
}

// asteriskPorts are the TCP ports Asterisk takes on the same machine by
// the plan's defaults (SIP over TCP and TLS, Asterisk's HTTP server for
// ARI, decision P8). The server's own listener must not take them. The
// Asterisk part replaces these with its settings once it has them.
var asteriskPorts = []listener{
	{5060, "Asterisk's SIP over TCP (5060)"},
	{5061, "Asterisk's SIP over TLS (5061)"},
	{8088, "Asterisk's HTTP server for ARI (8088)"},
}

// startListeners are the ports of this start: the server's listener and
// the ports it must leave to Asterisk.
func startListeners(cfg *config.Config) []listener {
	out := []listener{{cfg.Port, "NEOPBX_PORT (the console, the API and the web caller)"}}
	return append(out, asteriskPorts...)
}

// checkPorts refuses a start in which two listeners would take the same
// port, and names the settings of both.
func checkPorts(listeners []listener) error {
	taken := map[int]string{}
	for _, l := range listeners {
		if l.port <= 0 {
			continue
		}
		if first, ok := taken[l.port]; ok {
			return fmt.Errorf("%s and %s would both use port %d: give one of them another port", first, l.setting, l.port)
		}
		taken[l.port] = l.setting
	}
	return nil
}
