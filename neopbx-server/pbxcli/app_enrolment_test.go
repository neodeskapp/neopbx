package pbxcli

import (
	"bytes"
	"strings"
	"testing"
)

func TestShowAppEnrolment(t *testing.T) {
	link := "neopbx://enrol#secret=" + strings.Repeat("a", 64) + "&server=https%3A%2F%2Fpbx.example.com&v=1"
	body := map[string]any{"success": true, "data": map[string]any{"link": link, "expires_at": "2026-12-07T08:05:00.000Z"}}

	t.Run("non-terminal prints link only", func(t *testing.T) {
		var out, errOut bytes.Buffer
		env := &Env{Stdout: &out, Stderr: &errOut, Terminal: func(any) bool { return false }}
		if code := showAppEnrolment(env, body); code != ExitOK {
			t.Fatalf("code=%d stderr=%q", code, errOut.String())
		}
		if out.String() != link+"\n" {
			t.Fatalf("stdout=%q, want %q", out.String(), link+"\n")
		}
	})

	t.Run("terminal prints link and QR code", func(t *testing.T) {
		var out, errOut bytes.Buffer
		env := &Env{Stdout: &out, Stderr: &errOut, Terminal: func(any) bool { return true }}
		if code := showAppEnrolment(env, body); code != ExitOK {
			t.Fatalf("code=%d stderr=%q", code, errOut.String())
		}
		lines := strings.Split(strings.TrimSuffix(out.String(), "\n"), "\n")
		if len(lines) < 15 || lines[0] != link {
			t.Fatalf("expected link followed by QR rows, got %d lines: first=%q", len(lines), lines[0])
		}
		if !strings.Contains(out.String(), "\x1b[30;107m") || !strings.ContainsAny(out.String(), "█▀▄") {
			t.Fatalf("missing QR block characters or light background")
		}
	})

	t.Run("rejects malformed or control-character link", func(t *testing.T) {
		for _, bad := range []string{
			"https://pbx.example.com/enrol",
			"neopbx://enrol#v=1\x1b[31m",
			"neopbx://enrol#v=1\ninjected",
		} {
			var out, errOut bytes.Buffer
			env := &Env{Stdout: &out, Stderr: &errOut, Terminal: func(any) bool { return true }}
			badBody := map[string]any{"success": true, "data": map[string]any{"link": bad}}
			if code := showAppEnrolment(env, badBody); code != ExitFailed {
				t.Errorf("link %q: code=%d, want %d", bad, code, ExitFailed)
			}
			if out.Len() != 0 {
				t.Errorf("link %q wrote to stdout: %q", bad, out.String())
			}
		}
	})
}

func TestShowAppInvitation(t *testing.T) {
	link := "https://pbx.example.com/invite#secret=" + strings.Repeat("b", 64) + "&v=1"
	body := map[string]any{"success": true, "data": map[string]any{"link": link, "server": "https://pbx.example.com", "mail_queued": true,
		"invitation": map[string]any{"id": "4", "expires_at": "2026-12-09T08:00:00.000Z"}}}
	var out, errOut bytes.Buffer
	env := &Env{Stdout: &out, Stderr: &errOut, Terminal: func(any) bool { return false }}
	if code := showAppInvitation(env, body); code != ExitOK {
		t.Fatalf("code=%d stderr=%q", code, errOut.String())
	}
	want := link + "\nWorks once, until 2026-12-09T08:00:00.000Z\nThe link also went to the account's address.\n"
	if out.String() != want {
		t.Fatalf("stdout=%q, want %q", out.String(), want)
	}
	out.Reset()
	env.Terminal = func(any) bool { return true }
	if code := showAppInvitation(env, body); code != ExitOK || !strings.ContainsAny(out.String(), "█▀▄") {
		t.Fatalf("no QR code on a terminal: %d %q", code, errOut.String())
	}
	for _, bad := range []string{"neopbx://enrol#secret=x", "https://pbx.example.com/set-password#x", "https://pbx.example.com/invite",
		"https://pbx.example.com/invite#secret=x\x1b[2J"} {
		errOut.Reset()
		b := map[string]any{"success": true, "data": map[string]any{"link": bad}}
		if code := showAppInvitation(env, b); code != ExitFailed {
			t.Errorf("accepted %q", bad)
		}
	}
}
