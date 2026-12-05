package pbxcli

import (
	"fmt"
	"io"
	"net/http"
	"os"
	"strconv"
	"time"

	"golang.org/x/term"
)

// Exit statuses. They are stable: scripts may test for them.
const (
	ExitOK          = 0
	ExitFailed      = 1  // the server said no for another reason, or something unexpected
	ExitUsage       = 2  // a wrong command, argument or flag
	ExitAuth        = 3  // no token, or the token was refused (401)
	ExitForbidden   = 4  // the account or the token may not do this (403)
	ExitNotFound    = 5  // nothing with that id or address (404)
	ExitRejected    = 6  // the server refused the input or it clashes (400, 409, 413, 422)
	ExitRateLimited = 7  // too many requests (429)
	ExitServer      = 8  // the server failed (5xx)
	ExitNetwork     = 9  // the server could not be reached, or TLS failed
	ExitConfig      = 10 // the config file cannot be used
)

// exitCodes describes the exit statuses for --help and describe.
var exitCodes = []ExitCode{
	{ExitOK, "done"},
	{ExitFailed, "the server said no for another reason, or something unexpected went wrong"},
	{ExitUsage, "wrong command, argument or flag"},
	{ExitAuth, "no token, or the token was refused (HTTP 401)"},
	{ExitForbidden, "the account or the token may not do this (HTTP 403)"},
	{ExitNotFound, "nothing has that id or address (HTTP 404)"},
	{ExitRejected, "the server refused the input or it clashes with what is there (HTTP 400, 409, 413, 422)"},
	{ExitRateLimited, "too many requests, try again later (HTTP 429)"},
	{ExitServer, "the server failed (HTTP 5xx)"},
	{ExitNetwork, "the server could not be reached, or its certificate was refused"},
	{ExitConfig, "the config file cannot be used"},
}

// The environment variables of the command line. They are not settings
// of the server: console/config's check lets them through in this
// package only.
const (
	EnvURL       = "NEOPBX_URL"
	EnvToken     = "NEOPBX_TOKEN"
	EnvConfig    = "NEOPBX_CONFIG"
	EnvCACert    = "NEOPBX_CA_CERT"
	EnvAllowHTTP = "NEOPBX_ALLOW_HTTP"
)

// environmentHelp describes the variables for --help, describe and the
// reference.
var environmentHelp = []NameHelp{
	{EnvURL, "the server's address"},
	{EnvToken, "the API token"},
	{EnvConfig, "the config file"},
	{EnvCACert, "a CA certificate to trust for the server"},
	{EnvAllowHTTP, "1 allows plain HTTP to another machine"},
}

// Variables lists the environment variables the command line reads.
func Variables() []string {
	out := make([]string, 0, len(environmentHelp))
	for _, e := range environmentHelp {
		out = append(out, e.Name)
	}
	return out
}

// LocalCommand runs one of the server binary's own commands.
type LocalCommand struct {
	Usage string
	Run   func(args []string, stdin io.Reader, stdout, stderr io.Writer) int
}

// Env is what the command line uses from its process. Tests replace it.
type Env struct {
	Stdin  io.Reader
	Stdout io.Writer
	Stderr io.Writer
	Getenv func(string) string
	// UserConfigDir is os.UserConfigDir.
	UserConfigDir func() (string, error)
	// Terminal reports whether a stream is a terminal.
	Terminal func(any) bool
	// ReadSecret reads a line from the terminal without showing it.
	ReadSecret func() (string, error)
	// OpenFD opens a file descriptor the process inherited, for
	// --<secret>-fd N.
	OpenFD func(fd int) (io.ReadCloser, error)
	// Transport makes the HTTP requests; nil is the default one.
	Transport http.RoundTripper
	// Zone is where tables and records show times; nil is UTC.
	Zone *time.Location
	// Version is the binary's version, for --version and the User-Agent.
	Version string
	// Local are the server binary's own commands for `neopbx local`.
	Local map[string]LocalCommand
}

// OSEnv is the process's own Env.
func OSEnv(version string, local map[string]LocalCommand) *Env {
	return &Env{
		Stdin: os.Stdin, Stdout: os.Stdout, Stderr: os.Stderr,
		Getenv:        os.Getenv,
		UserConfigDir: os.UserConfigDir,
		Terminal: func(s any) bool {
			f, ok := s.(*os.File)
			return ok && term.IsTerminal(int(f.Fd()))
		},
		ReadSecret: func() (string, error) {
			b, err := term.ReadPassword(int(os.Stdin.Fd()))
			return string(b), err
		},
		OpenFD: openFD,
		// The command line shows times in the zone of the machine it runs on
		Zone:    time.Local,
		Version: version,
		Local:   local,
	}
}

// isTerminal reports whether a stream of env is a terminal.
func (e *Env) isTerminal(stream any) bool {
	return e.Terminal != nil && e.Terminal(stream)
}

// openFD opens an inherited file descriptor. One that is not open fails
// here rather than at the first read.
func openFD(fd int) (io.ReadCloser, error) {
	f := os.NewFile(uintptr(fd), "fd"+strconv.Itoa(fd))
	if f == nil {
		return nil, fmt.Errorf("file descriptor %d is not open", fd)
	}
	if _, err := f.Stat(); err != nil {
		return nil, fmt.Errorf("file descriptor %d is not open", fd)
	}
	return f, nil
}
