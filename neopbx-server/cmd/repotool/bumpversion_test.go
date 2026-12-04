package main

import (
	"io"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"
)

// versionTree is a repository whose files all name version v.
func versionTree(v string) map[string]string {
	return map[string]string{
		"VERSION": v + "\n",
		"neopbx-server/internal/productversion/VERSION": v + "\n",
		"CHANGELOG.md": "## [Unreleased]\n\n### Added\n- Something new.\n\n---\n\n## [" + v + "] — 2026-12-01\n\n### Changed\n- Older.\n\n" +
			"[" + v + "]: https://github.com/neodeskapp/neopbx/compare/v0.9.0...v" + v + "\n",
	}
}

func readTree(t *testing.T, root string) map[string]string {
	t.Helper()
	got := map[string]string{}
	for name := range versionTree("0.0.0") {
		data, err := os.ReadFile(filepath.Join(root, filepath.FromSlash(name)))
		if err != nil {
			t.Fatal(err)
		}
		got[name] = string(data)
	}
	return got
}

// runBump runs bump-version in root on 5 December 2026 with env as its environment.
func runBump(root string, env map[string]string, args ...string) result {
	return runCommand(func(root string, args []string, stdout, stderr io.Writer) int {
		b := versionBump{root: root, stdout: stdout, stderr: stderr,
			now:    func() time.Time { return time.Date(2026, 12, 5, 23, 30, 0, 0, time.UTC) },
			getenv: func(k string) string { return env[k] }}
		code, err := b.run(args)
		if err != nil {
			io.WriteString(stderr, "Error: "+err.Error()+"\n")
			return 1
		}
		return code
	}, root, args...)
}

func TestBumpVersionVerify(t *testing.T) {
	root := t.TempDir()
	writeTree(t, root, versionTree("1.0.4"))
	runBump(root, nil, "--verify").want(t, 0, "All version files match VERSION (1.0.4).\n", "")

	writeTree(t, root, map[string]string{"neopbx-server/internal/productversion/VERSION": "1.0.3\n"})
	runBump(root, nil, "--verify").want(t, 1, "", "Version mismatch detected (canonical VERSION = 1.0.4):\n"+
		"  - neopbx-server/internal/productversion/VERSION: expected 1.0.4, got 1.0.3\n")

	if err := os.Remove(filepath.Join(root, "neopbx-server/internal/productversion/VERSION")); err != nil {
		t.Fatal(err)
	}
	runBump(root, nil, "--verify").want(t, 1, "", "Version mismatch detected (canonical VERSION = 1.0.4):\n"+
		"  - neopbx-server/internal/productversion/VERSION: expected 1.0.4, got (missing file)\n")
}

// --patch is the bump after a push to main: every file, not the changelog
func TestBumpVersionPatch(t *testing.T) {
	root := t.TempDir()
	writeTree(t, root, versionTree("1.0.4"))
	runBump(root, nil, "--patch").want(t, 0, "Version 1.0.4 → 1.0.5\nUpdated files:\n"+
		"  - VERSION\n  - neopbx-server/internal/productversion/VERSION\n", "")
	want := versionTree("1.0.5")
	want["CHANGELOG.md"] = versionTree("1.0.4")["CHANGELOG.md"]
	got := readTree(t, root)
	for name, content := range want {
		if got[name] != content {
			t.Errorf("%s:\n%s\nwant:\n%s", name, got[name], content)
		}
	}
}

func TestBumpVersionDryRunWritesNothing(t *testing.T) {
	root := t.TempDir()
	writeTree(t, root, versionTree("1.0.4"))
	runBump(root, nil, "--patch", "--dry-run").want(t, 0, "[dry-run] Version 1.0.4 → 1.0.5\n[dry-run] Updated files:\n"+
		"  - VERSION\n  - neopbx-server/internal/productversion/VERSION\n", "")
	if got := readTree(t, root)["VERSION"]; got != "1.0.4\n" {
		t.Errorf("a dry run wrote VERSION: %q", got)
	}
}

// --minor makes a release: the Unreleased section becomes the version's
func TestBumpVersionMinorOpensItsChangelogSection(t *testing.T) {
	root := t.TempDir()
	writeTree(t, root, versionTree("1.0.4"))
	runBump(root, nil, "--minor").want(t, 0, "Version 1.0.4 → 1.1.0\nUpdated files:\n"+
		"  - VERSION\n  - neopbx-server/internal/productversion/VERSION\n  - CHANGELOG.md\n", "")
	want := "## [Unreleased]\n\n### Changed\n- _(none yet)_\n\n---\n\n" +
		"## [1.1.0] — 2026-12-05\n\n### Added\n- Something new.\n\n---\n\n## [1.0.4] — 2026-12-01\n\n### Changed\n- Older.\n\n" +
		"[1.0.4]: https://github.com/neodeskapp/neopbx/compare/v0.9.0...v1.0.4\n" +
		"[1.1.0]: https://github.com/neodeskapp/neopbx/compare/v1.0.4...v1.1.0\n"
	if got := readTree(t, root)["CHANGELOG.md"]; got != want {
		t.Errorf("CHANGELOG.md:\n%s\nwant:\n%s", got, want)
	}
}

// In a fork the compare link points at the fork
func TestBumpVersionCompareLinkFollowsTheRepository(t *testing.T) {
	root := t.TempDir()
	writeTree(t, root, versionTree("1.0.4"))
	if r := runBump(root, map[string]string{"GITHUB_REPOSITORY": "someone/fork"}, "--minor"); r.code != 0 {
		t.Fatalf("exit code %d: %s", r.code, r.stderr)
	}
	if got := readTree(t, root)["CHANGELOG.md"]; !strings.HasSuffix(got, "[1.1.0]: https://github.com/someone/fork/compare/v1.0.4...v1.1.0\n") {
		t.Errorf("CHANGELOG.md ends in:\n%s", got[max(0, len(got)-120):])
	}
}

func TestBumpVersionSync(t *testing.T) {
	root := t.TempDir()
	writeTree(t, root, versionTree("1.0.4"))
	runBump(root, nil, "--sync").want(t, 0, "All version files already match VERSION (1.0.4).\n", "")

	writeTree(t, root, map[string]string{"neopbx-server/internal/productversion/VERSION": "1.0.1\n"})
	runBump(root, nil, "--sync").want(t, 0, "Synced drifted files to VERSION (1.0.4):\n  - neopbx-server/internal/productversion/VERSION\n", "")
	if got := readTree(t, root); got["neopbx-server/internal/productversion/VERSION"] != "1.0.4\n" || got["CHANGELOG.md"] != versionTree("1.0.4")["CHANGELOG.md"] {
		t.Errorf("after the sync: %q", got)
	}
}

// A release candidate keeps its suffix; the next patch bump drops it
func TestBumpVersionReleaseCandidate(t *testing.T) {
	root := t.TempDir()
	writeTree(t, root, versionTree("1.0.4"))
	if r := runBump(root, nil, "--set", "1.1.0-rc.1"); r.code != 0 {
		t.Fatalf("exit code %d: %s", r.code, r.stderr)
	}
	got := readTree(t, root)
	if got["VERSION"] != "1.1.0-rc.1\n" || !strings.Contains(got["CHANGELOG.md"], "## [1.1.0-rc.1] — 2026-12-05\n") {
		t.Errorf("VERSION %q, CHANGELOG.md:\n%s", got["VERSION"], got["CHANGELOG.md"])
	}
	runBump(root, nil, "--verify").want(t, 0, "All version files match VERSION (1.1.0-rc.1).\n", "")
	runBump(root, nil, "--patch").want(t, 0, "Version 1.1.0-rc.1 → 1.1.1\nUpdated files:\n"+
		"  - VERSION\n  - neopbx-server/internal/productversion/VERSION\n", "")
}

func TestBumpVersionArguments(t *testing.T) {
	root := t.TempDir()
	writeTree(t, root, versionTree("1.0.4"))
	runBump(root, nil, "--list-paths").want(t, 0, "VERSION\nneopbx-server/internal/productversion/VERSION\nCHANGELOG.md\n", "")
	runBump(root, nil).want(t, 1, bumpUsage, "")
	runBump(root, nil, "--set", "1.2").want(t, 1, "", "Invalid --set version (expected X.Y.Z or X.Y.Z-suffix): 1.2\n")
	runBump(root, nil, "--set", "1.0.4").want(t, 0, "Version already 1.0.4; nothing to bump.\nVersion 1.0.4 → 1.0.4\nNo file changes required.\n", "")
}

func TestBumpVersionNeedsAVersionFile(t *testing.T) {
	root := t.TempDir()
	runBump(root, nil, "--verify").want(t, 1, "", "Error: VERSION file not found\n")
	writeTree(t, root, map[string]string{"VERSION": "one\n"})
	runBump(root, nil, "--patch").want(t, 1, "", "Error: Invalid VERSION file content: one\n")
}

// The repository itself: every version file names VERSION's version
func TestBumpVersionOnTheRepository(t *testing.T) {
	if r := runCommand(bumpVersion, repoRoot(t), "--verify"); r.code != 0 {
		t.Errorf("exit code %d:\n%s%s", r.code, r.stdout, r.stderr)
	}
}
