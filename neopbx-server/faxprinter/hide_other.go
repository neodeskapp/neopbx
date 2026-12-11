//go:build !windows

package faxprinter

import "os/exec"

func hideWindow(*exec.Cmd) {}
