//go:build !linux

package document

import "os"

// The server runs on Linux only. On other systems (the desktop app's fax
// printer, cmd/neopbx-fax-printer, which never draws PDFs) the package
// builds without the resource limits: poppler's tools are not started
// there, and a Poppler that is asked to run refuses.

// LimitedExecArg is the first argument of a limited child on Linux.
const LimitedExecArg = "fax-limited-exec"

// Limit is what a limited child may use on Linux.
type Limit struct {
	CPUSeconds  uint64
	MemoryBytes uint64
	FileBytes   uint64
}

// limitedArgs refuses: there is no limited child outside Linux.
func limitedArgs(Limit, string, ...string) []string { return nil }

// LimitedExecMain has nothing to run outside Linux.
func LimitedExecMain([]string) int {
	_, _ = os.Stderr.WriteString("fax-limited-exec runs on Linux only\n")
	return 2
}

// MaybeLimitedExec does nothing outside Linux.
func MaybeLimitedExec() {}
