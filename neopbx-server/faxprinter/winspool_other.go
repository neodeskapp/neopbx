//go:build !windows

package faxprinter

import "errors"

func deletePrinter(string) error { return errors.New("faxprinter: Windows printers are Windows only") }
