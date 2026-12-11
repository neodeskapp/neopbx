//go:build windows

package faxprinter

import (
	"os/exec"
	"syscall"
)

// hideWindow keeps the console of PowerShell and whoami from flashing up.
func hideWindow(cmd *exec.Cmd) { cmd.SysProcAttr = &syscall.SysProcAttr{HideWindow: true} }
