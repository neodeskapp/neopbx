//go:build !windows

package faxprinter

import "errors"

// AccountSID is a Windows account's security identifier.
func AccountSID(string) (string, error) {
	return "", errors.New("faxprinter: accounts by SID are Windows only")
}
