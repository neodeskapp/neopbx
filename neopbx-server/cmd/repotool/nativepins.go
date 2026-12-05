package main

import (
	"flag"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"regexp"
	"strings"
)

// nativePinsPath is the native manager, which names the build of main it
// downloads by the SHA-256 of each file.
const nativePinsPath = "install/neopbx.sh"

const nativePinsUsage = `Usage: go run ./cmd/repotool native-pins --check
       go run ./cmd/repotool native-pins --set --version V --commit SHA --asterisk-ref REF \
         --server-amd64 sha256:... --server-arm64 sha256:... \
         --asterisk-amd64 sha256:... --asterisk-arm64 sha256:...

The build install/neopbx.sh downloads with --download: the server binary of
version V and the Asterisk tarball of recipe REF, each for amd64 and arm64,
by the digest of its blob in the registry.

  --check   The pinned block is there and either empty or complete and well formed
  --set     Write the block (the Native pins workflow runs this on main)
`

// nativePin is one line of the block: its variable and how a value looks.
type nativePin struct {
	name, flag string
	valid      *regexp.Regexp
}

var (
	reDigest     = regexp.MustCompile(`^sha256:[0-9a-f]{64}$`)
	reCommit     = regexp.MustCompile(`^[0-9a-f]{40}$`)
	reRecipeRef  = regexp.MustCompile(`^\d+\.\d+\.\d+-[0-9a-f]{12}$`)
	reNativePins = regexp.MustCompile(`(?s)# ---- The pinned build ----\n.*?# ---- End of the pinned build ----\n`)
	rePinLine    = regexp.MustCompile(`(?m)^(PIN_[A-Z0-9_]+)="([^"\n]*)"$`)
)

// nativePins are the block's lines in their order.
var nativePins = []nativePin{
	{"PIN_VERSION", "version", reSemver},
	{"PIN_COMMIT", "commit", reCommit},
	{"PIN_SERVER_AMD64", "server-amd64", reDigest},
	{"PIN_SERVER_ARM64", "server-arm64", reDigest},
	{"PIN_ASTERISK_REF", "asterisk-ref", reRecipeRef},
	{"PIN_ASTERISK_AMD64", "asterisk-amd64", reDigest},
	{"PIN_ASTERISK_ARM64", "asterisk-arm64", reDigest},
}

func nativePinsCmd(root string, args []string, stdout, stderr io.Writer) int {
	fs := flag.NewFlagSet("native-pins", flag.ContinueOnError)
	fs.SetOutput(io.Discard)
	check := fs.Bool("check", false, "")
	set := fs.Bool("set", false, "")
	values := map[string]*string{}
	for _, p := range nativePins {
		values[p.name] = fs.String(p.flag, "", "")
	}
	if err := fs.Parse(args); err != nil || fs.NArg() > 0 || *check == *set {
		fmt.Fprint(stderr, nativePinsUsage)
		return 2
	}
	path := filepath.Join(root, filepath.FromSlash(nativePinsPath))
	data, err := os.ReadFile(path)
	if err != nil {
		fmt.Fprintln(stderr, "native-pins:", err)
		return 1
	}
	block := reNativePins.FindString(string(data))
	if block == "" {
		fmt.Fprintf(stderr, "native-pins: %s has no pinned block (# ---- The pinned build ---- ... # ---- End of the pinned build ----)\n", nativePinsPath)
		return 1
	}
	if *check {
		return checkNativePins(block, stdout, stderr)
	}
	var bad []string
	for _, p := range nativePins {
		if v := *values[p.name]; !p.valid.MatchString(v) {
			bad = append(bad, fmt.Sprintf("--%s %q", p.flag, v))
		}
	}
	if len(bad) > 0 {
		fmt.Fprintf(stderr, "native-pins: these values do not read: %s\n", strings.Join(bad, ", "))
		return 2
	}
	updated := block
	for _, p := range nativePins {
		line := regexp.MustCompile(`(?m)^` + p.name + `="[^"\n]*"$`)
		if !line.MatchString(updated) {
			fmt.Fprintf(stderr, "native-pins: the pinned block has no line %s=\"...\"\n", p.name)
			return 1
		}
		updated = line.ReplaceAllLiteralString(updated, p.name+`="`+*values[p.name]+`"`)
	}
	if updated == block {
		fmt.Fprintf(stdout, "%s pins %s already.\n", nativePinsPath, *values["PIN_VERSION"])
		return 0
	}
	out := strings.Replace(string(data), block, updated, 1)
	if err := os.WriteFile(path, []byte(out), 0o755); err != nil {
		fmt.Fprintln(stderr, "native-pins:", err)
		return 1
	}
	fmt.Fprintf(stdout, "%s pins %s with Asterisk %s now.\n", nativePinsPath, *values["PIN_VERSION"], *values["PIN_ASTERISK_REF"])
	return 0
}

// checkNativePins: every line is there, and the values are all empty (no
// build pinned yet) or all well formed
func checkNativePins(block string, stdout, stderr io.Writer) int {
	got := map[string]string{}
	for _, m := range rePinLine.FindAllStringSubmatch(block, -1) {
		got[m[1]] = m[2]
	}
	var problems []string
	empty := 0
	for _, p := range nativePins {
		v, ok := got[p.name]
		switch {
		case !ok:
			problems = append(problems, p.name+" is missing")
		case v == "":
			empty++
		case !p.valid.MatchString(v):
			problems = append(problems, fmt.Sprintf("%s=%q does not read", p.name, v))
		}
	}
	if len(got) != len(nativePins) {
		problems = append(problems, fmt.Sprintf("the block has %d PIN_ lines, not %d", len(got), len(nativePins)))
	}
	if empty != 0 && empty != len(nativePins) {
		problems = append(problems, "some values are empty and some are not: pin all of them or none")
	}
	if len(problems) > 0 {
		fmt.Fprintf(stderr, "native-pins: %s:\n  - %s\n", nativePinsPath, strings.Join(problems, "\n  - "))
		return 1
	}
	if empty == len(nativePins) {
		fmt.Fprintf(stdout, "%s pins no build yet.\n", nativePinsPath)
	} else {
		fmt.Fprintf(stdout, "%s pins %s with Asterisk %s.\n", nativePinsPath, got["PIN_VERSION"], got["PIN_ASTERISK_REF"])
	}
	return 0
}
