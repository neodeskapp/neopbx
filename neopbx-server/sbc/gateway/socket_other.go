//go:build !unix

package gateway

// The gateway runs on Linux; elsewhere the SIP port is not shared.
func setReuseAddr(uintptr) error { return nil }
