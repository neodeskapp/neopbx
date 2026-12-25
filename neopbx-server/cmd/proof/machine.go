package main

import (
	"bufio"
	"context"
	"crypto/tls"
	"encoding/json"
	"fmt"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"strings"
)

const releases = "https://github.com/neo-stk/neopbx/releases/download"

// machine is where NeoPBX is installed: this one, or a container that boots
// systemd for a system GitHub has no runner of.
type machine struct {
	kind, container, repo, work, shots string
	tarballs                           bool   // update from the release's image tarballs
	refusing                           bool   // the command may refuse (failing.go)
	ip                                 string // its address on the simulator's network
	phoneIP                            string // this program's address there
}

func (m *machine) command(ctx context.Context, script string) *exec.Cmd {
	if m.container != "" {
		return exec.CommandContext(ctx, "docker", "exec", m.container, "bash", "-c", script)
	}
	return exec.CommandContext(ctx, "sudo", "bash", "-c", script)
}

// try runs a command as root there and returns what it printed.
func (m *machine) try(ctx context.Context, script string) (string, error) {
	out, err := m.command(ctx, script).CombinedOutput()
	return string(out), err
}

// attempt shows the command and its output as they come.
func (m *machine) attempt(ctx context.Context, script string) (string, error) {
	say("$ %s", script)
	cmd := m.command(ctx, script)
	pr, pw := io.Pipe()
	cmd.Stdout, cmd.Stderr = pw, pw
	var all strings.Builder
	done := make(chan struct{})
	go func() {
		defer close(done)
		s := bufio.NewScanner(pr)
		s.Buffer(nil, 1<<20)
		for s.Scan() {
			all.WriteString(s.Text() + "\n")
			say("  | %s", s.Text())
		}
		_, _ = io.Copy(io.Discard, pr)
	}()
	err := cmd.Run()
	_ = pw.Close()
	<-done
	if s := refusal(all.String()); s != "" && !m.refusing {
		fail("FINDING: a run that should go through says %q", s)
	}
	return all.String(), err
}

func (m *machine) run(ctx context.Context, script string) string {
	out, err := m.attempt(ctx, script)
	if err != nil {
		fail("%q ended with %v", script, err)
	}
	return out
}

func local(ctx context.Context, name string, args ...string) string {
	out, err := exec.CommandContext(ctx, name, args...).CombinedOutput()
	if err != nil {
		fail("%s %s: %v\n%s", name, args[0], err, out)
	}
	return strings.TrimSpace(string(out))
}

func (m *machine) prepare(ctx context.Context, network string) {
	m.phoneIP = local(ctx, "docker", "network", "inspect", "-f", "{{(index .IPAM.Config 0).Gateway}}", network)
	m.ip = m.phoneIP
	if m.container != "" {
		m.ip = local(ctx, "docker", "inspect", "-f", `{{(index .NetworkSettings.Networks "`+network+`").IPAddress}}`, m.container)
	}
	m.run(ctx, "mkdir -p "+m.work)
}

func (m *machine) logs() string {
	if m.kind == "docker" {
		return "docker ps -a --format '{{.Names}} {{.Image}} {{.Status}}'; docker logs --tail 70 neopbx-server 2>&1; docker logs --tail 70 neopbx-asterisk 2>&1"
	}
	return "systemctl --no-pager list-units 'neopbx*'; journalctl -u 'neopbx*' -n 140 --no-pager"
}

func (m *machine) ownerPassword(ctx context.Context) string {
	data := "/var/lib/neopbx"
	if m.kind == "docker" {
		data = "/opt/neopbx/data/neopbx"
	}
	out, err := m.try(ctx, "sed -n 's/^Password: *//p' "+data+"/first-owner-password")
	if err != nil || strings.TrimSpace(out) == "" {
		fail("the install left no first owner password")
	}
	return strings.TrimSpace(out)
}

// versionOf is the version the server says after an install of to.
func (m *machine) versionOf(to string) string {
	if to != "main" && to != "branch" {
		return to
	}
	name := "VERSION"
	b, err := os.ReadFile(filepath.Join(m.repo, name))
	must(err)
	v := strings.TrimSpace(string(b))
	if m.kind == "native" && to == "main" {
		b, err = os.ReadFile(filepath.Join(m.repo, "install/neopbx.sh"))
		must(err)
		_, rest, _ := strings.Cut(string(b), `PIN_VERSION="`)
		v, _, _ = strings.Cut(rest, `"`)
	}
	return v
}

// fetch downloads files of a release into a folder of their own.
func (m *machine) fetch(ctx context.Context, version string, names ...string) string {
	dir := m.work + "/" + version
	script := "set -e; mkdir -p " + dir + "; cd " + dir
	for _, n := range names {
		script += fmt.Sprintf("; [ -f %[1]s ] || curl -fsSLO --retry 3 %[2]s/v%[3]s/%[1]s", n, releases, version)
	}
	m.run(ctx, script)
	return dir
}

// files gets a release's images (Docker) or its server binary and Asterisk
// tarball (native) as files. 1.0.0 and the candidates before it name a
// registry path that answers 403 since the organisation's rename, so files
// are the way they still install.
func (m *machine) files(ctx context.Context, version string) string {
	if m.kind == "docker" {
		return m.fetch(ctx, version, "install.sh", "neopbx-docker.sh", "compose.yml", "SHA256SUMS", "SHA256SUMS.sig",
			"neopbx-image-linux-amd64.tar.gz", "neopbx-asterisk-image-linux-amd64.tar.gz")
	}
	dir := m.fetch(ctx, version, "install.sh", "neopbx.sh", "SHA256SUMS")
	// The two blobs and the sound packs the release's own script names, from
	// the registry path of today, checked against the script's digests
	m.run(ctx, `set -e; cd `+dir+`
sha256sum -c --ignore-missing --quiet SHA256SUMS
pin() { sed -n "s/^PIN_$1=\"\(.*\)\"$/\1/p" neopbx.sh; }
blob() {
	[ -f "$3" ] && return
	t=$(curl -fsS "https://ghcr.io/token?scope=repository:neo-stk/$1:pull" | sed -n 's/.*"token":"\([^"]*\)".*/\1/p')
	curl -fsSL --retry 3 -H "Authorization: Bearer $t" -o "$3" "https://ghcr.io/v2/neo-stk/$1/blobs/$2"
	echo "${2#sha256:}  $3" | sha256sum -c --quiet
}
s=neopbx-server-$(pin VERSION)-linux-amd64
a=neopbx-asterisk-$(pin ASTERISK_REF)-linux-amd64.tar.gz
blob neopbx "$(pin SERVER_AMD64)" $s
blob neopbx-asterisk "$(pin ASTERISK_AMD64)" $a
sha256sum $s >$s.sha256; sha256sum $a >$a.sha256; ls -l`)
	return dir
}

func (m *machine) installOld(ctx context.Context, version string) {
	native := ""
	if m.kind == "native" {
		native = " --native"
	}
	if version != "1.0.0" {
		dir := m.fetch(ctx, version, "install.sh")
		m.run(ctx, "bash "+dir+"/install.sh"+native+" --release "+version+" --yes")
		return
	}
	dir := m.files(ctx, version)
	if m.kind == "docker" {
		m.run(ctx, "cd "+dir+" && bash install.sh --images-from . --yes")
		return
	}
	m.run(ctx, "cd "+dir+" && bash install.sh --native --from . --yes")
}

// recipe is the Asterisk build a release brings, as its neopbx.sh names it.
func (m *machine) recipe(ctx context.Context, version string) string {
	text := ""
	if version == "main" || version == "branch" {
		b, err := os.ReadFile(filepath.Join(m.repo, "install/neopbx.sh"))
		must(err)
		text = string(b)
	} else {
		text = local(ctx, "curl", "-fsSL", "--retry", "3", releases+"/v"+version+"/neopbx.sh")
	}
	_, rest, _ := strings.Cut(text, `PIN_ASTERISK_REF="`)
	ref, _, _ := strings.Cut(rest, `"`)
	if ref == "" {
		fail("neopbx.sh of %s names no build of Asterisk", version)
	}
	return ref
}

func (m *machine) installNew(ctx context.Context, to string) {
	native := ""
	if m.kind == "native" {
		native = " --native"
	}
	if to == "main" {
		how := " --pull"
		if m.kind == "native" {
			how = " --download"
		}
		m.run(ctx, "bash "+m.repo+"/install/install.sh"+native+how+" --yes")
		return
	}
	m.run(ctx, "cd "+m.work+" && "+m.website(ctx, to))
}

// website is what the website tells people to type for a new install, word
// for word, with the release under proof in place of the one it names.
func (m *machine) website(ctx context.Context, to string) string {
	page := "https://docs.neopbx.org/getting-started/install.md"
	if m.kind == "native" {
		page = "https://docs.neopbx.org/server/native-install.md"
	}
	text := local(ctx, "curl", "-fsSL", page)
	found := regexp.MustCompile(`(?m)^(curl \S+ https://github\.com/\S+/download/v(\S+)/install\.sh)\n(sudo bash install\.sh .*--release (\S+))$`).FindStringSubmatch(text)
	if found == nil || found[2] != found[4] {
		fail("%s names no two commands to install a release", page)
	}
	if !strings.Contains(to, "-") && found[2] != to {
		fail("FINDING: %s names %s, not %s", page, found[2], to)
	}
	say("  the website says, for %s:\n    %s\n    %s", found[2], found[1], found[3])
	script := strings.ReplaceAll(found[1]+" && "+found[3], found[2], to)
	if m.container != "" {
		// The container has root and no sudo
		script = strings.ReplaceAll(script, "sudo ", "")
	}
	return script
}

// update is the command CHANGELOG.md prints under Upgrading from 1.1.0.
func (m *machine) update(ctx context.Context, to string) {
	switch {
	case m.kind == "docker" && (to == "main" || to == "branch"):
		m.run(ctx, m.dockerUpdate(to))
	case m.kind == "docker" && to == "1.0.0":
		// The rehearsal: 1.0.0's own images come from its files
		dir := m.files(ctx, to)
		// An install from tarballs keeps its tag at the next update from
		// tarballs and stays on the old server; without the tag it moves
		m.run(ctx, "sed -i -E '/^(SERVER|ASTERISK)_TAG=/d' /opt/neopbx/.env")
		m.run(ctx, "bash /opt/neopbx/neopbx-docker.sh update --release 1.0.0 --images-from "+dir)
	case m.kind == "docker" && m.tarballs:
		// docs/install.md: an update without the registry (#3055)
		m.run(ctx, "bash /opt/neopbx/neopbx-docker.sh update --release "+to+" --images-from "+m.files(ctx, to))
	case m.kind == "docker":
		m.run(ctx, m.dockerUpdate(to))
	case to == "main":
		m.run(ctx, m.nativeUpdate(to))
	case to == "1.0.0":
		dir := m.files(ctx, to)
		m.run(ctx, "bash "+dir+"/neopbx.sh update --from "+dir)
	default:
		m.run(ctx, m.nativeUpdate(to))
	}
}

// nativeUpdate is the update by hand of a native install.
func (m *machine) nativeUpdate(to string) string {
	if to == "branch" {
		// The build of this checkout, made in the workflow's first job, with
		// the Asterisk its script pins
		return `set -e; d=` + m.work + `/branch; rm -rf $d; mkdir -p $d; cp ` + m.repo + `/branch-build/neopbx-server-* $d/; cd $d
pin() { sed -n "s/^PIN_$1=\"\(.*\)\"$/\1/p" ` + m.repo + `/install/neopbx.sh; }
a=neopbx-asterisk-$(pin ASTERISK_REF)-linux-amd64.tar.gz; h=$(pin ASTERISK_AMD64)
t=$(curl -fsS "https://ghcr.io/token?scope=repository:neo-stk/neopbx-asterisk:pull" | sed -n 's/.*"token":"\([^"]*\)".*/\1/p')
curl -fsSL --retry 3 -H "Authorization: Bearer $t" -o $a "https://ghcr.io/v2/neo-stk/neopbx-asterisk/blobs/$h"
echo "${h#sha256:}  $a" | sha256sum -c --quiet
for f in neopbx-*; do sha256sum $f >$f.sha256; done
bash ` + m.repo + `/install/neopbx.sh update --from $d`
	}
	if to == "main" {
		return "bash " + m.repo + "/install/neopbx.sh update --download"
	}
	return "cd " + m.work + " && curl -fsSLO " + releases + "/v" + to + "/neopbx.sh && bash neopbx.sh update --download"
}

// dockerUpdate is the update by hand of a Docker install.
func (m *machine) dockerUpdate(to string) string {
	if to == "branch" {
		return "bash " + m.repo + "/install/neopbx-docker.sh update --images-from " + m.repo + "/branch-build --load-unchecked-images --dir /opt/neopbx"
	}
	if to == "main" {
		return "bash " + m.repo + "/install/neopbx-docker.sh update --pull --dir /opt/neopbx"
	}
	return "bash /opt/neopbx/neopbx-docker.sh update --release " + to
}

// rollback goes back to the version before and says whether it could.
// direct goes with the database at once, as after an update from the console;
// otherwise it goes the long way a person takes who follows the script's words.
func (m *machine) rollback(ctx context.Context, direct bool) bool {
	if m.kind == "docker" {
		m.run(ctx, "bash /opt/neopbx/neopbx-docker.sh rollback --yes")
		return true
	}
	if !direct {
		out, err := m.attempt(ctx, "bash /opt/neopbx/neopbx.sh rollback --yes --timeout 90")
		if err == nil {
			return true
		}
		if !strings.Contains(out, "--with-database") {
			fail("the rollback failed and names no way on")
		}
		m.follow(ctx, out)
		return true
	}
	out, err := m.attempt(ctx, "bash /opt/neopbx/neopbx.sh rollback --with-database --yes")
	if err == nil {
		return true
	}
	if !strings.Contains(out, "There is no copy of the database") {
		fail("the rollback with the database failed")
	}
	return false
}

var namedStep = regexp.MustCompile(`sudo bash (/opt/neopbx/neopbx\.sh (?:rollback --with-database|rollback --undo|rollback|update --download))`)

// follow runs the first command a refusal names, as a person would, and fails
// when the refusal names none or the command does not help.
func (m *machine) follow(ctx context.Context, out string) string {
	found := namedStep.FindStringSubmatch(out)
	if found == nil {
		fail("FINDING: the message names no step that helps:\n%s", out)
	}
	say("  the message names: %s", found[1])
	if _, err := m.attempt(ctx, "bash "+found[1]+" --yes"); err != nil {
		fail("FINDING: the step the message names does not help: %s", found[1])
	}
	return found[1]
}

// shot takes Admin Home with the runner's Chrome, signed in as the owner.
func (m *machine) shot(ctx context.Context, a *api, name string) {
	in, _ := json.Marshal(obj{"url": a.base, "password": a.password, "out": filepath.Join(m.shots, m.kind+"-"+name+".png")})
	cmd := exec.CommandContext(ctx, "node", filepath.Join(m.repo, "proof/shot.mjs"))
	cmd.Stdin = strings.NewReader(string(in))
	if out, err := cmd.CombinedOutput(); err != nil {
		// A picture is no proof: the run goes on without it
		say("NOTE no screenshot %s: %v %s", name, err, out)
	}
}

// certificate checks that HTTPS serves the server's own certificate for the
// address it is reached at.
func (r *rig) certificate() {
	c, err := tls.Dial("tcp", r.m.ip+":443", &tls.Config{InsecureSkipVerify: true}) //nolint:gosec // looks at the certificate itself
	must(err)
	defer c.Close()
	certs := c.ConnectionState().PeerCertificates
	leaf := certs[0]
	say("  certificate: %s, issued by %s, names %v %v, until %s", leaf.Subject, leaf.Issuer, leaf.DNSNames, leaf.IPAddresses, leaf.NotAfter.Format("2006-01-02"))
	pass("HTTPS answers on 443 with the server's own certificate")
}
