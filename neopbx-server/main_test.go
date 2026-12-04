package main

import (
	"bytes"
	"strings"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/internal/productversion"
)

func TestVersionPrintsTheProductVersion(t *testing.T) {
	var out, errOut bytes.Buffer
	if code := run([]string{"version"}, &out, &errOut); code != 0 {
		t.Fatalf("exit code %d, stderr %q", code, errOut.String())
	}
	want := "neopbx-server " + productversion.Product() + "\n"
	if out.String() != want {
		t.Errorf("printed %q, want %q", out.String(), want)
	}
}

func TestVersionNamesCommitAndBuildDate(t *testing.T) {
	Commit, BuildDate = "abc1234", "2026-12-05T10:00:00.000Z"
	t.Cleanup(func() { Commit, BuildDate = "", "" })
	if got := versionLine(); !strings.HasSuffix(got, " (abc1234, 2026-12-05T10:00:00.000Z)") {
		t.Errorf("version line %q does not end in the commit and build date", got)
	}
}

func TestUnknownArgumentsAreAUsageError(t *testing.T) {
	var out, errOut bytes.Buffer
	if code := run([]string{"serve"}, &out, &errOut); code != 2 {
		t.Errorf("exit code %d, want 2", code)
	}
	if out.Len() != 0 || !strings.Contains(errOut.String(), "usage:") {
		t.Errorf("stdout %q, stderr %q", out.String(), errOut.String())
	}
}
