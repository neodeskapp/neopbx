package main

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

const pinsBlockEmpty = `# ---- The pinned build ----
PIN_VERSION=""
PIN_COMMIT=""
PIN_SERVER_AMD64=""
PIN_SERVER_ARM64=""
PIN_ASTERISK_REF=""
PIN_ASTERISK_AMD64=""
PIN_ASTERISK_ARM64=""
# ---- End of the pinned build ----
`

func pinsScript(block string) string {
	return "#!/bin/bash\nVERSION=\"0.0.9\"\n\n" + block + "\nREGISTRY=ghcr.io\nPIN_ELSEWHERE=\"keep\"\n"
}

var (
	digestA = "sha256:" + strings.Repeat("a", 64)
	digestB = "sha256:" + strings.Repeat("b", 64)
	digestC = "sha256:" + strings.Repeat("c", 64)
	digestD = "sha256:" + strings.Repeat("d", 64)
	commit  = strings.Repeat("1", 40)
)

func pinArgs(version string) []string {
	return []string{"--set", "--version", version, "--commit", commit, "--asterisk-ref", "24.0.0-f770b0dc00fe",
		"--server-amd64", digestA, "--server-arm64", digestB, "--asterisk-amd64", digestC, "--asterisk-arm64", digestD}
}

func TestNativePinsSetAndCheck(t *testing.T) {
	root := t.TempDir()
	writeTree(t, root, map[string]string{nativePinsPath: pinsScript(pinsBlockEmpty)})
	runCommand(nativePinsCmd, root, "--check").want(t, 0, "install/neopbx.sh pins no build yet.\n", "")

	runCommand(nativePinsCmd, root, pinArgs("0.0.9")...).want(t, 0,
		"install/neopbx.sh pins 0.0.9 with Asterisk 24.0.0-f770b0dc00fe now.\n", "")
	want := pinsScript(`# ---- The pinned build ----
PIN_VERSION="0.0.9"
PIN_COMMIT="` + commit + `"
PIN_SERVER_AMD64="` + digestA + `"
PIN_SERVER_ARM64="` + digestB + `"
PIN_ASTERISK_REF="24.0.0-f770b0dc00fe"
PIN_ASTERISK_AMD64="` + digestC + `"
PIN_ASTERISK_ARM64="` + digestD + `"
# ---- End of the pinned build ----
`)
	if got := readFile(t, root, nativePinsPath); got != want {
		t.Errorf("the script after --set:\n%s\nwant:\n%s", got, want)
	}
	runCommand(nativePinsCmd, root, "--check").want(t, 0, "install/neopbx.sh pins 0.0.9 with Asterisk 24.0.0-f770b0dc00fe.\n", "")
	runCommand(nativePinsCmd, root, pinArgs("0.0.9")...).want(t, 0, "install/neopbx.sh pins 0.0.9 already.\n", "")
}

func TestNativePinsRefusesWhatDoesNotRead(t *testing.T) {
	root := t.TempDir()
	writeTree(t, root, map[string]string{nativePinsPath: pinsScript(pinsBlockEmpty)})
	args := pinArgs("0.0.9")
	args[len(args)-1] = "sha256:short"
	r := runCommand(nativePinsCmd, root, args...)
	if r.code != 2 || !strings.Contains(r.stderr, `--asterisk-arm64 "sha256:short"`) {
		t.Errorf("a short digest: %d %q", r.code, r.stderr)
	}
	if got := readFile(t, root, nativePinsPath); got != pinsScript(pinsBlockEmpty) {
		t.Errorf("a refused --set changed the script:\n%s", got)
	}
	runCommand(nativePinsCmd, root).want(t, 2, "", nativePinsUsage)
	runCommand(nativePinsCmd, root, "--check", "--set").want(t, 2, "", nativePinsUsage)
}

func TestNativePinsCheckFindsHalfABlock(t *testing.T) {
	root := t.TempDir()
	half := strings.Replace(pinsBlockEmpty, `PIN_VERSION=""`, `PIN_VERSION="0.0.9"`, 1)
	writeTree(t, root, map[string]string{nativePinsPath: pinsScript(half)})
	r := runCommand(nativePinsCmd, root, "--check")
	if r.code != 1 || !strings.Contains(r.stderr, "some values are empty and some are not") {
		t.Errorf("half a block: %d %q", r.code, r.stderr)
	}

	bad := strings.Replace(pinsBlockEmpty, `PIN_SERVER_AMD64=""`, `PIN_SERVER_AMD64="latest"`, 1)
	writeTree(t, root, map[string]string{nativePinsPath: pinsScript(bad)})
	r = runCommand(nativePinsCmd, root, "--check")
	if r.code != 1 || !strings.Contains(r.stderr, `PIN_SERVER_AMD64="latest" does not read`) {
		t.Errorf("a tag instead of a digest: %d %q", r.code, r.stderr)
	}

	missing := strings.Replace(pinsBlockEmpty, "PIN_COMMIT=\"\"\n", "", 1)
	writeTree(t, root, map[string]string{nativePinsPath: pinsScript(missing)})
	r = runCommand(nativePinsCmd, root, "--check")
	if r.code != 1 || !strings.Contains(r.stderr, "PIN_COMMIT is missing") {
		t.Errorf("a missing line: %d %q", r.code, r.stderr)
	}
	if r := runCommand(nativePinsCmd, root, pinArgs("0.0.9")...); r.code != 1 || !strings.Contains(r.stderr, "no line PIN_COMMIT") {
		t.Errorf("--set without the line: %d %q", r.code, r.stderr)
	}

	writeTree(t, root, map[string]string{nativePinsPath: "#!/bin/bash\nVERSION=\"0.0.9\"\n"})
	r = runCommand(nativePinsCmd, root, "--check")
	if r.code != 1 || !strings.Contains(r.stderr, "has no pinned block") {
		t.Errorf("no block: %d %q", r.code, r.stderr)
	}
}

// The repository's own manager has a block that reads
func TestNativePinsOnTheRepository(t *testing.T) {
	if r := runCommand(nativePinsCmd, repoRoot(t), "--check"); r.code != 0 {
		t.Errorf("exit code %d:\n%s%s", r.code, r.stdout, r.stderr)
	}
}

func readFile(t *testing.T, root, name string) string {
	t.Helper()
	data, err := os.ReadFile(filepath.Join(root, filepath.FromSlash(name)))
	if err != nil {
		t.Fatal(err)
	}
	return string(data)
}
