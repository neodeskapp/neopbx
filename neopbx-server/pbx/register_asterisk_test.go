//go:build asterisk

package pbx

import (
	"context"
	"crypto/rand"
	"encoding/hex"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"
)

// TestRealAsteriskSendsARegisterAgain runs RefreshRegistration against the
// real Asterisk image: a trunk's registration goes out again at once, and
// a trunk Asterisk has no registration of is named as such. The
// registration points at a port of the container where nothing listens,
// so no packet leaves the container.
//
//	go test -tags asterisk -run TestRealAsteriskSendsARegisterAgain ./pbx/
func TestRealAsteriskSendsARegisterAgain(t *testing.T) {
	image := os.Getenv("NEOPBX_ASTERISK_IMAGE")
	if image == "" {
		image = "neopbx-asterisk:dev"
	}
	if out, err := docker("image", "inspect", image); err != nil {
		t.Fatalf("image %s: %v\n%s", image, err, out)
	}
	etc, run := t.TempDir(), t.TempDir()
	suffix := make([]byte, 4)
	_, _ = rand.Read(suffix)
	prefix := os.Getenv("NEOPBX_TEST_DOCKER_PREFIX")
	if prefix == "" {
		prefix = "neopbx-register-"
	}
	name := prefix + hex.EncodeToString(suffix)
	ip, _ := internalNetwork(t, name)
	files := map[string]string{
		"asterisk.conf": "[directories]\nastetcdir => /etc/asterisk\nastrundir => /run/asterisk\n[options]\n",
		"modules.conf":  "[modules]\nautoload=yes\n",
		"logger.conf":   "[logfiles]\nconsole => notice,warning,error,verbose\n",
		"pjsip.conf": "[udp]\ntype=transport\nprotocol=udp\nbind=0.0.0.0:5060\n\n" +
			"[trk-7]\ntype=registration\ntransport=udp\nserver_uri=sip:127.0.0.1:5098\nclient_uri=sip:test@127.0.0.1:5098\n" +
			"retry_interval=600\nforbidden_retry_interval=600\nmax_retries=0\n",
	}
	for file, text := range files {
		if err := os.WriteFile(filepath.Join(etc, file), []byte(text), 0o644); err != nil {
			t.Fatal(err)
		}
	}
	args := []string{"run", "-d", "--name", name, "--network", name, "--ip", ip.String(),
		"--user", fmt.Sprintf("%d:%d", os.Getuid(), os.Getgid()),
		"-v", etc + ":/etc/asterisk:ro", "-v", run + ":/run/asterisk",
		"--tmpfs", "/var/log/asterisk:mode=1777", "--tmpfs", "/var/lib/asterisk:mode=1777",
		"--tmpfs", "/var/spool/asterisk:mode=1777", "--tmpfs", "/var/cache/asterisk:mode=1777",
		image}
	if out, err := docker(args...); err != nil {
		t.Fatalf("docker run: %v\n%s", err, out)
	}
	t.Cleanup(func() {
		if t.Failed() {
			logs, _ := docker("logs", "--tail", "50", name)
			t.Logf("container log:\n%s", logs)
		}
		_, _ = docker("rm", "-f", name)
	})
	control := Control{Path: filepath.Join(run, "asterisk.ctl")}
	ctx := context.Background()
	waitFor(t, "Asterisk", 60*time.Second, func() bool {
		out, err := control.Command(ctx, "pjsip show registrations")
		return err == nil && strings.Contains(out, "trk-7/")
	})
	svc := &Service{o: Options{Control: control}}
	// The SIP logger prints every REGISTER Asterisk sends.
	for _, c := range []string{"core set verbose 3", "pjsip set logger on"} {
		if _, err := control.Command(ctx, c); err != nil {
			t.Fatal(err)
		}
	}
	attempts := func() int {
		logs, _ := docker("logs", name)
		return strings.Count(logs, "REGISTER sip:")
	}
	if err := svc.RefreshRegistration(ctx, "trk-7"); err != nil {
		t.Fatalf("first refresh: %v", err)
	}
	waitFor(t, "the first attempt", 60*time.Second, func() bool { return attempts() >= 1 })
	// The attempt is over once Asterisk names its result.
	waitFor(t, "the first attempt's end", 60*time.Second, func() bool {
		out, err := control.Command(ctx, "pjsip show registrations")
		return err == nil && !strings.Contains(out, "Unregistered") && strings.Contains(out, "Rejected")
	})
	time.Sleep(time.Second)
	before := attempts()
	if err := svc.RefreshRegistration(ctx, "trk-7"); err != nil {
		t.Fatalf("refresh: %v", err)
	}
	// The retry interval is ten minutes: only the refresh makes another
	// attempt within the minute.
	waitFor(t, "the attempt the refresh asked for", 60*time.Second, func() bool { return attempts() > before })

	if err := svc.RefreshRegistration(ctx, "trk-8"); !errors.Is(err, ErrNoRegistration) {
		t.Errorf("a trunk without a registration: %v", err)
	}
}
