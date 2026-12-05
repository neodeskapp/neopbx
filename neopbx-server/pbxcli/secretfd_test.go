//go:build unix

package pbxcli

import (
	"encoding/json"
	"io"
	"os"
	"strconv"
	"strings"
	"syscall"
	"testing"
)

// pipeFD is a file descriptor of the test process from which a reader
// gets text, as a shell's 3<<<"$secret" gives it to a command.
func pipeFD(t *testing.T, text string) int {
	t.Helper()
	r, w, err := os.Pipe()
	if err != nil {
		t.Fatal(err)
	}
	if _, err := w.WriteString(text); err != nil {
		t.Fatal(err)
	}
	w.Close()
	// A descriptor of its own, which the command line closes when it has
	// read it; r stays the test's
	fd, err := syscall.Dup(int(r.Fd()))
	if err != nil {
		t.Fatal(err)
	}
	r.Close()
	return fd
}

func TestSecretsComeFromAFileDescriptor(t *testing.T) {
	const password = "test-only-fd-password"
	for _, args := range [][]string{
		{"trunks", "create", "--name", "Carrier", "--template", "generic", "--settings", `{"mode":"register","host":"sip.example.net"}`},
		{"trunks", "create", "--name", "Plusnet", "--template", "plusnet-ipfonie-extended", "--inputs", `{"login":"03023125000"}`},
		{"trunks", "update", "7"},
	} {
		f := newFake(t)
		fd := pipeFD(t, password+"\nsecond line\n")
		closed := false
		run := cliRun{env: envFor(f), openFD: func(n int) (io.ReadCloser, error) {
			rc, err := openFD(n)
			if err != nil {
				return nil, err
			}
			return closeNote{rc, &closed}, nil
		}}
		full := append(append([]string{}, args...), "--password-fd", strconv.Itoa(fd))
		code, out, stderr := run.run(t, full...)
		if code != 0 {
			t.Fatalf("%v: %d %s", args, code, stderr)
		}
		var body map[string]any
		json.Unmarshal([]byte(f.body[0]), &body)
		if body["password"] != password {
			t.Errorf("%v: body %s", args, f.body[0])
		}
		if strings.Contains(out+stderr, password) {
			t.Errorf("%v: the output shows the password: %s %s", args, out, stderr)
		}
		if !closed {
			t.Errorf("%v: file descriptor %d was not closed", args, fd)
		}
	}
}

func TestAFileDescriptorMustBeOpenAndNotTheStandardStreams(t *testing.T) {
	f := newFake(t)
	run := cliRun{env: envFor(f), openFD: openFD}
	for _, fd := range []string{"0", "1", "2", "-4", "x"} {
		code, _, stderr := run.run(t, "trunks", "update", "7", "--password-fd", fd)
		if code != ExitUsage || !strings.Contains(stderr, "from 3 on") {
			t.Errorf("--password-fd %s: %d %s", fd, code, stderr)
		}
	}
	// A descriptor nobody opened
	code, _, stderr := run.run(t, "trunks", "update", "7", "--password-fd", "987")
	if code != ExitUsage || !strings.Contains(stderr, "not open") {
		t.Errorf("a closed descriptor: %d %s", code, stderr)
	}
	// An empty one
	code, _, stderr = run.run(t, "trunks", "update", "7", "--password-fd", strconv.Itoa(pipeFD(t, "")))
	if code != ExitUsage || !strings.Contains(stderr, "nothing to read") {
		t.Errorf("an empty descriptor: %d %s", code, stderr)
	}
	if len(f.reqs) != 0 {
		t.Errorf("the server got %v", f.seen())
	}
}

func TestASecretOnTheCommandLineGetsAWarning(t *testing.T) {
	f := newFake(t)
	code, _, stderr := runTest(t, envFor(f), "", "users", "create", "--username", "ann", "--role", "user", "--password", "typed-Secret-1")
	if code != 0 || !strings.Contains(stderr, "warning: --password on the command line") {
		t.Errorf("a password as an argument: %d %s", code, stderr)
	}
	if strings.Contains(stderr, "typed-Secret-1") {
		t.Errorf("the warning repeats the password: %s", stderr)
	}
	code, _, stderr = runTest(t, envFor(f), "typed-Secret-1\n", "users", "create", "--username", "ann", "--role", "user", "--password-stdin")
	if code != 0 || strings.Contains(stderr, "warning") {
		t.Errorf("a password from standard input: %d %s", code, stderr)
	}
}

type closeNote struct {
	io.ReadCloser
	closed *bool
}

func (c closeNote) Close() error {
	*c.closed = true
	return c.ReadCloser.Close()
}

// A generic trunk's settings hold its login, so they come from standard
// input too, one line before the password.
func TestATrunksLoginAndPasswordComeFromStandardInput(t *testing.T) {
	f := newFake(t)
	settings := `{"mode":"register","host":"sip.example.net","outbound_proxy":"proxy01.example.net","username":"login-0815"}`
	code, out, stderr := cliRun{env: envFor(f), stdin: settings + "\ntest-only-fd-password\n"}.run(t, "trunks", "create", "--name", "Carrier", "--template", "generic",
		"--settings-stdin", "--password-stdin")
	if code != 0 {
		t.Fatalf("%d %s", code, stderr)
	}
	var body struct {
		Settings map[string]any `json:"settings"`
		Password string         `json:"password"`
	}
	if err := json.Unmarshal([]byte(f.body[0]), &body); err != nil {
		t.Fatal(err)
	}
	if body.Settings["username"] != "login-0815" || body.Settings["outbound_proxy"] != "proxy01.example.net" || body.Password != "test-only-fd-password" {
		t.Errorf("body %s", f.body[0])
	}
	if strings.Contains(out+stderr, "login-0815") || strings.Contains(stderr, "warning") {
		t.Errorf("output %s %s", out, stderr)
	}
	// Given as an argument, the settings get the warning
	if _, _, stderr := (cliRun{env: envFor(f)}).run(t, "trunks", "update", "7", "--settings", settings); !strings.Contains(stderr, "warning: --settings") {
		t.Errorf("no warning for --settings as an argument: %s", stderr)
	}
}
