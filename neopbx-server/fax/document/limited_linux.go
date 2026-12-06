//go:build linux

package document

import (
	"fmt"
	"os"
	"os/exec"
	"strconv"
	"syscall"
	"unsafe"
)

// LimitedExecArg is the first argument that makes the server's binary set
// resource limits on itself and then become another program (exec): the
// only way to start a program with limits from Go without a race. main
// and the tests' TestMain call LimitedExecMain when they see it.
const LimitedExecArg = "fax-limited-exec"

// Limit is what a program LimitedExec starts may use.
type Limit struct {
	CPUSeconds  uint64
	MemoryBytes uint64
	FileBytes   uint64
}

// limitedArgs are the arguments that run program with args under lim
// through self.
func limitedArgs(lim Limit, program string, args ...string) []string {
	out := []string{LimitedExecArg,
		strconv.FormatUint(lim.CPUSeconds, 10),
		strconv.FormatUint(lim.MemoryBytes, 10),
		strconv.FormatUint(lim.FileBytes, 10),
		program}
	return append(out, args...)
}

// LimitedExecMain handles LimitedExecArg: args are the arguments after it.
// It sets the limits and replaces the process with the program; it
// returns only on an error, with the exit status to use.
func LimitedExecMain(args []string) int {
	if len(args) < 4 {
		fmt.Fprintln(os.Stderr, "fax-limited-exec: CPU-SECONDS MEMORY-BYTES FILE-BYTES PROGRAM [ARGS...]")
		return 2
	}
	var vals [3]uint64
	for i := range vals {
		v, err := strconv.ParseUint(args[i], 10, 64)
		if err != nil || v == 0 {
			fmt.Fprintf(os.Stderr, "fax-limited-exec: %q is no limit\n", args[i])
			return 2
		}
		vals[i] = v
	}
	// Everything exec needs is made before the limits: once the address
	// space is limited, the Go runtime of this process may not get more
	// memory (its reservations already count), and an allocation would
	// end it with "out of memory" instead of starting the program.
	path, err := exec.LookPath(args[3])
	if err != nil {
		fmt.Fprintf(os.Stderr, "fax-limited-exec: %v\n", err)
		return 127
	}
	pathp, err := syscall.BytePtrFromString(path)
	if err != nil {
		fmt.Fprintf(os.Stderr, "fax-limited-exec: %v\n", err)
		return 126
	}
	argv, err := syscall.SlicePtrFromStrings(args[3:])
	if err != nil {
		fmt.Fprintf(os.Stderr, "fax-limited-exec: %v\n", err)
		return 126
	}
	envv, err := syscall.SlicePtrFromStrings([]string{"PATH=/usr/local/bin:/usr/bin:/bin", "LANG=C"})
	if err != nil {
		fmt.Fprintf(os.Stderr, "fax-limited-exec: %v\n", err)
		return 126
	}
	limits := [...]struct {
		which int
		value uint64
	}{
		{syscall.RLIMIT_CPU, vals[0]},
		{syscall.RLIMIT_FSIZE, vals[2]},
		{syscall.RLIMIT_CORE, 0},
		// The address space last, right before exec.
		{syscall.RLIMIT_AS, vals[1]},
	}
	for _, l := range limits {
		if err := syscall.Setrlimit(l.which, &syscall.Rlimit{Cur: l.value, Max: l.value}); err != nil {
			fmt.Fprintf(os.Stderr, "fax-limited-exec: limit %d: %v\n", l.which, err)
			return 1
		}
	}
	_, _, errno := syscall.RawSyscall(syscall.SYS_EXECVE, uintptr(unsafe.Pointer(pathp)),
		uintptr(unsafe.Pointer(&argv[0])), uintptr(unsafe.Pointer(&envv[0])))
	fmt.Fprintf(os.Stderr, "fax-limited-exec: %v\n", errno)
	return 126
}

// MaybeLimitedExec runs LimitedExecMain and exits when the process was
// started with LimitedExecArg; otherwise it returns. Tests call it first
// in TestMain, so the test binary can play the server's binary.
func MaybeLimitedExec() {
	if len(os.Args) > 1 && os.Args[1] == LimitedExecArg {
		os.Exit(LimitedExecMain(os.Args[2:]))
	}
}
