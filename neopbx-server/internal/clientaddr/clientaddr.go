// Package clientaddr picks a request's client address out of the socket
// address and the X-Forwarded-For header, by one rule for the server's API
// and the console: walk from the socket leftwards through the entries and
// take the first address that is not a trusted proxy. Each proxy appends
// the address it saw, so entries left of the last trusted hop are what the
// client wrote itself and never count.
package clientaddr

import (
	"net"
	"net/http"
	"strings"
)

// EntryIP is the address of a forwarded entry with or without a port, ""
// when the entry is no address or names port 0.
func EntryIP(entry string) string {
	entry = strings.TrimSpace(entry)
	if host, port, err := net.SplitHostPort(entry); err == nil {
		if port == "0" {
			return ""
		}
		entry = host
	}
	if ip := net.ParseIP(entry); ip != nil {
		return ip.String()
	}
	return ""
}

// Forwarded returns the entries of every X-Forwarded-For line of h in
// order, trimmed, without empty ones.
func Forwarded(h http.Header) []string {
	var out []string
	for _, line := range h.Values("X-Forwarded-For") {
		for _, part := range strings.Split(line, ",") {
			if part = strings.TrimSpace(part); part != "" {
				out = append(out, part)
			}
		}
	}
	return out
}

// Rightmost returns the client's address: the first address, from the
// socket (hop 0) through forwarded from right to left, that trusted does
// not accept as a proxy. When every hop is trusted it is the leftmost
// entry, and the socket when there are no entries.
//
// Every hop goes through EntryIP first, so trusted and the answer see an
// address without the port some proxies write ("203.0.113.7:51234",
// "[2001:db8::7]:51234"). A hop that is no address stays as written.
func Rightmost(socket string, forwarded []string, trusted func(addr string, hop int) bool) string {
	chain := make([]string, 0, len(forwarded)+1)
	chain = append(chain, bare(socket))
	for i := len(forwarded) - 1; i >= 0; i-- {
		chain = append(chain, bare(forwarded[i]))
	}
	for i, addr := range chain {
		if i == len(chain)-1 || !trusted(addr, i) {
			return addr
		}
	}
	return socket
}

// bare is the address of a hop without its port, or the hop as written
// when it is no address.
func bare(hop string) string {
	if ip := EntryIP(hop); ip != "" {
		return ip
	}
	return hop
}
