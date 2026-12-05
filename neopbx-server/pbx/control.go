package pbx

import (
	"bufio"
	"context"
	"errors"
	"fmt"
	"io"
	"io/fs"
	"net"
	"strings"
	"syscall"
	"time"
)

// Controller runs one command on Asterisk's remote console and returns
// what it printed.
type Controller interface {
	Command(ctx context.Context, command string) (string, error)
}

// ErrNotRunning is what Control returns when no Asterisk listens on the
// control socket: the socket file is missing or refuses connections.
var ErrNotRunning = errors.New("asterisk is not running")

// Control is Asterisk's remote console over its control socket, the same
// way "asterisk -rx" talks to it: Asterisk sends a line with its host
// name, process id and version, the client sends the command after
// "cli quit after " with a NUL at the end, and Asterisk runs it, sends
// its output and closes the connection.
//
// The socket is a file both processes see: in Docker the shared volume
// /run/asterisk, natively /run/asterisk itself. Asterisk makes it with
// mode 0660 (asterisk.conf, [files]), so the server must be a member of
// Asterisk's group.
type Control struct {
	// Path is the socket, NEOPBX_ASTERISK_CONTROL.
	Path string
	// Timeout limits one command when ctx has no earlier deadline. Zero
	// means 15 seconds.
	Timeout time.Duration
}

// Command runs command and returns its output.
func (c Control) Command(ctx context.Context, command string) (string, error) {
	if command == "" || strings.ContainsAny(command, "\x00\r\n") {
		return "", fmt.Errorf("pbx: %q is not one console command", command)
	}
	timeout := c.Timeout
	if timeout <= 0 {
		timeout = 15 * time.Second
	}
	ctx, cancel := context.WithTimeout(ctx, timeout)
	defer cancel()
	var d net.Dialer
	conn, err := d.DialContext(ctx, "unix", c.Path)
	if err != nil {
		if errors.Is(err, fs.ErrNotExist) || errors.Is(err, syscall.ECONNREFUSED) {
			return "", fmt.Errorf("%w: control socket %s: %w", ErrNotRunning, c.Path, err)
		}
		return "", fmt.Errorf("control socket %s: %w", c.Path, err)
	}
	defer conn.Close()
	if dl, ok := ctx.Deadline(); ok {
		_ = conn.SetDeadline(dl)
	}
	stop := context.AfterFunc(ctx, func() { _ = conn.SetDeadline(time.Now()) })
	defer stop()

	rd := bufio.NewReader(conn)
	banner, err := rd.ReadString('\n')
	if err != nil {
		return "", fmt.Errorf("control socket %s: no greeting: %w", c.Path, err)
	}
	if strings.Count(banner, "/") < 2 {
		return "", fmt.Errorf("control socket %s: %q is not Asterisk's greeting", c.Path, strings.TrimSpace(banner))
	}
	if _, err := io.WriteString(conn, "cli quit after "+command+"\x00"); err != nil {
		return "", fmt.Errorf("control socket %s: %w", c.Path, err)
	}
	out, err := io.ReadAll(io.LimitReader(rd, 1<<20))
	if err != nil {
		return string(out), fmt.Errorf("control socket %s: %w", c.Path, err)
	}
	return string(out), nil
}
