// Command neopbx-server is the NeoPBX server: the call engine, the API,
// the command line and the web console in one binary.
package main

import (
	"fmt"
	"io"
	"os"

	"github.com/neodeskapp/neopbx/neopbx-server/internal/productversion"
)

// Commit and BuildDate are set by the build with -ldflags "-X main.Commit=... -X main.BuildDate=...".
var (
	Commit    = ""
	BuildDate = ""
)

func main() {
	os.Exit(run(os.Args[1:], os.Stdout, os.Stderr))
}

// run is the command line: it takes the arguments after the program's
// name and returns the exit status.
func run(args []string, stdout, stderr io.Writer) int {
	if len(args) == 1 {
		switch args[0] {
		case "version", "--version", "-v":
			fmt.Fprintln(stdout, versionLine())
			return 0
		}
	}
	fmt.Fprintln(stderr, "usage: neopbx-server version")
	return 2
}

// versionLine is what "version" prints: the product version, then the
// commit and build date when the build set them.
func versionLine() string {
	line := "neopbx-server " + productversion.Product()
	if Commit != "" {
		line += " (" + Commit
		if BuildDate != "" {
			line += ", " + BuildDate
		}
		line += ")"
	}
	return line
}
