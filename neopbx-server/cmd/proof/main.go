// Command proof proves on a throwaway machine that a NeoPBX release installs
// and that an older one updates to it, with real calls against the carrier
// simulator (proof/README.md on the branch). It never dials anything but the
// simulator, which has no route out.
//
//	proof -kind docker|native -how update|console|command|fresh -from X -to Y
package main

import (
	"context"
	"flag"
	"fmt"
	"net"
	"os"
	"strings"
	"sync"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calls/sandbox"
	"github.com/neodeskapp/neopbx/neopbx-server/carriersim"
)

var (
	secretsMu sync.Mutex
	secrets   []string
)

// hide keeps a value out of everything the program prints.
func hide(s string) {
	if s == "" {
		return
	}
	secretsMu.Lock()
	defer secretsMu.Unlock()
	secrets = append(secrets, s)
}

func clean(s string) string {
	secretsMu.Lock()
	defer secretsMu.Unlock()
	for _, x := range secrets {
		s = strings.ReplaceAll(s, x, "***")
	}
	return s
}

func say(format string, a ...any)  { fmt.Println(clean(fmt.Sprintf(format, a...))) }
func step(format string, a ...any) { say("\n=== "+format, a...) }
func pass(format string, a ...any) { say("ok   "+format, a...) }

type failure struct{ msg string }

func fail(format string, a ...any) { panic(failure{fmt.Sprintf(format, a...)}) }

func must(err error) {
	if err != nil {
		fail("%v", err)
	}
}

func pause(ctx context.Context, d time.Duration) {
	select {
	case <-ctx.Done():
	case <-time.After(d):
	}
}

func poll(ctx context.Context, d time.Duration, what func() string, done func() bool) {
	for end := time.Now().Add(d); ; pause(ctx, 400*time.Millisecond) {
		if done() {
			return
		}
		if time.Now().After(end) || ctx.Err() != nil {
			fail("%s (waited %s)", what(), d)
		}
	}
}

func main() {
	m := &machine{}
	r := &rig{m: m}
	flag.StringVar(&m.kind, "kind", "docker", "docker or native")
	how := flag.String("how", "update", "update or tarballs (Docker), console, command, advice, back-and-forth, back-and-forth-console, undo, chain or automatic (native), fresh")
	from := flag.String("from", "", "the installed release, X.Y.Z")
	to := flag.String("to", "", "the release under proof, X.Y.Z, or main for the build this checkout pins")
	via := flag.String("via", "", "chain: the release between")
	flag.StringVar(&m.container, "container", "", "the systemd container to install into; empty is this machine")
	flag.StringVar(&m.repo, "repo", ".", "the checkout, for -to main")
	flag.StringVar(&m.work, "work", "/var/tmp/proof", "a folder for downloads, the same path in the container")
	flag.StringVar(&m.shots, "shots", "shots", "where the screenshots go")
	network := flag.String("network", "neopbx-proof", "the internal Docker network of the simulator")
	disk := flag.String("disk", "", "vm: the disk to start")
	link := flag.String("link", "", "native: folders to turn into links before the data is made: data, or data,config")
	flag.BoolVar(&r.refusals, "refusals", false, "undo: also check that it says no when it may not change the database")
	flag.BoolVar(&r.postgres, "postgres", false, "native: the server uses PostgreSQL on the same machine")
	level := flag.Int("level", 0, "the build level of Asterisk after the update; 0 checks none")
	noWayBack := flag.Bool("known-no-way-back", false, "native: the way back after a console update is known to fail in this release (#3051); say what a person sees and go on")
	flag.Parse()

	ctx, cancel := context.WithTimeout(context.Background(), 50*time.Minute)
	defer cancel()
	r.noWayBack = *noWayBack
	if *link != "" {
		r.links = strings.Split(*link, ",")
	}
	code := 0
	func() {
		defer func() {
			if x := recover(); x != nil {
				f, ok := x.(failure)
				if !ok {
					panic(x)
				}
				say("FAIL %s", f.msg)
				r.explain()
				code = 1
			}
		}()
		r.to, r.proving = *to, m.versionOf(*to)
		if m.kind == "vm" {
			r.vmProof(ctx, *how, *from, *to, *disk)
			step("proven")
			return
		}
		m.prepare(ctx, *network)
		sb, err := sandbox.Outside(ctx, *network, "proof")
		must(err)
		r.sim, err = carriersim.StartIn(ctx, sb, carriersim.Options{})
		must(err)
		hide(r.sim.RegistrationPassword())
		m.tarballs = *how == "tarballs"
		switch *how {
		case "fresh":
			r.fresh(ctx, *to, *level)
		case "restore":
			r.restores(ctx, *from, *to)
		case "chain":
			r.chain(ctx, *from, *via, *to, *level)
		case "automatic":
			r.automatic(ctx, *from, *to)
		default:
			r.update(ctx, *how, *from, *to, *level)
		}
		step("proven")
	}()
	if r.sim != nil {
		_ = r.sim.Close(context.Background())
	}
	os.Exit(code)
}

// explain prints what a failed run needs to be understood.
func (r *rig) explain() {
	ctx, cancel := context.WithTimeout(context.Background(), time.Minute)
	defer cancel()
	if r.alice != nil {
		say("--- Alice's phone\n%s", tail(r.alice.Log(), 60))
	}
	if r.bob != nil {
		say("--- Bob's phone\n%s", tail(r.bob.Log(), 60))
	}
	if r.vmRun != nil {
		say("--- the VM's serial port\n%s", tail(r.vmRun.log(), 40))
		return
	}
	out, _ := r.m.try(ctx, r.m.logs())
	say("--- the server and Asterisk\n%s", tail(out, 160))
	if r.sim != nil && r.sim.Asterisk() != nil {
		say("--- the simulator\n%s", tail(r.sim.Asterisk().Report(ctx), 60))
	}
}

func tail(s string, n int) string {
	l := strings.Split(strings.TrimRight(s, "\n"), "\n")
	return strings.Join(l[max(0, len(l)-n):], "\n")
}

func (r *rig) connect(ctx context.Context) {
	pw := r.m.ownerPassword(ctx)
	hide(pw)
	r.api = newAPI("https://"+net.JoinHostPort(r.m.ip, "443"), pw)
}

// check is what must hold after each change of the version.
func (r *rig) check(ctx context.Context, version string, level int, progress bool, shot string) {
	r.waitUp(ctx, version)
	proving, since := version == r.proving, time.Now().Add(-time.Second)
	// At once, before anything else takes time: the phones are signed in
	// since before the change and must ring (#3064). The release before may
	// have the fault, the one under proof may not.
	r.ringsAtOnce(ctx, proving)
	r.api.signIn(ctx)
	pass("healthy, says %s, connected to Asterisk", str(r.api.health(ctx), "version"))
	ast := r.api.get(ctx, "/api/pbx/status")
	build := str(ast, "asterisk", "build", "level")
	recipe := str(ast, "asterisk", "build", "recipe")
	say("  Asterisk %s, build level %s, recipe %s", str(ast, "asterisk", "version"), build, recipe)
	if level > 0 && build != fmt.Sprint(level) {
		fail("Asterisk is not the build of level %d but of %q", level, build)
	}
	// 1.1.0 has level 13 too, so only the recipe tells its build from the new one
	if want := r.m.recipe(ctx, r.to); level > 0 && recipe != want {
		fail("Asterisk is the build %s, not %s", recipe, want)
	}
	if v := str(ast, "config", "matches_disk"); v != "true" {
		fail("the configuration does not match the disk: %s", v)
	}
	if r.kept != nil {
		r.stillThere(ctx)
	}
	if r.m.kind == "native" {
		packs, _ := r.m.try(ctx, "ls /var/lib/neopbx-media/sounds")
		if !strings.Contains(packs, "music-default") && !r.halfway {
			r.fault(proving, "the sound packs are not installed: %q", packs)
		}
	}
	r.printing, r.slowFax = false, false
	if r.sim != nil {
		r.access(ctx, proving)
		if proving {
			if !r.postgres {
				r.wayBack(ctx)
			}
			r.faxSettings(ctx)
			r.printer(ctx)
			r.printing = true
		}
	}
	r.deskStill(ctx, proving)
	r.linksHold(ctx)
	r.owners(ctx)
	r.calls(ctx, progress)
	r.backupAgain(ctx)
	if r.kept != nil {
		r.audit(ctx, since, proving)
	}
	kinds := r.home(ctx, shot)
	if r.sim != nil {
		if r.halfway {
			delete(kinds, "asterisk_outdated")
		}
		r.quiet(kinds, proving)
	}
}

func (r *rig) waitUp(ctx context.Context, version string) {
	var h obj
	poll(ctx, 4*time.Minute, func() string { return fmt.Sprintf("the server is not up as %s: %v", version, h) }, func() bool {
		h = r.api.health(ctx)
		return str(h, "asterisk") == "connected" && (version == "" || str(h, "version") == version)
	})
}

// home prints what Admin Home asks for and takes its picture.
func (r *rig) home(ctx context.Context, shot string) map[string]bool {
	kinds := map[string]bool{}
	list, _ := r.api.get(ctx, "/api/console/home")["attention"].([]any)
	var names []string
	for _, x := range list {
		if m, ok := x.(obj); ok {
			kinds[str(m, "kind")] = true
			names = append(names, str(m, "kind"))
		}
	}
	say("  Admin Home names: %s", strings.Join(names, ", "))
	if shot != "" {
		r.m.shot(ctx, r.api, shot)
	}
	return kinds
}

func (r *rig) update(ctx context.Context, how, from, to string, level int) {
	step("install %s (%s)", from, r.m.kind)
	if r.postgres {
		r.m.usePostgres(ctx)
	}
	r.m.installOld(ctx, from)
	r.connect(ctx)
	r.waitUp(ctx, from)
	if len(r.links) > 0 {
		r.moveToDisk(ctx, from)
	}
	r.setUp(ctx, true)
	r.seed(ctx)
	r.home(ctx, "before-"+from)
	switch {
	case how == "refused" && r.m.kind == "docker":
		r.refusedDocker(ctx, from, to, level)
		return
	case how == "refused":
		r.refused(ctx, from, to, level)
		return
	case how == "failing":
		r.failing(ctx, from, to, level)
		return
	}

	step("update %s to %s (%s, %s)", from, to, r.m.kind, how)
	want := r.proving
	if how == "console" || how == "back-and-forth-console" {
		r.consoleUpdate(ctx, to)
	} else if how == "call-up" {
		r.callUp(ctx, to)
	} else {
		r.m.update(ctx, to)
	}
	progress := to != "1.0.0"
	r.check(ctx, want, level, progress, "after-"+to)

	if how == "call-up" {
		return
	}
	if strings.HasPrefix(how, "back-and-forth") {
		r.backAndForth(ctx, from, to, want, level)
		return
	}
	if how == "undo" {
		r.undo(ctx, from, want, level)
		return
	}
	step("rollback to %s", from)
	if !r.m.rollback(ctx, how != "advice") {
		r.waitUp(ctx, want)
		r.expect("after this update there is no way back to %s: the older server refuses the database and the update kept no copy; the server runs %s on", from, want)
	} else {
		r.check(ctx, from, 0, false, "")
	}

	step("forward again to %s", to)
	r.m.update(ctx, to)
	r.check(ctx, want, level, progress, "forward-"+to)
	r.afterwards(ctx)
}

// undo is a rollback the power cuts off just as the server from before
// starts with its database, and the way to the newest database after that.
func (r *rig) undo(ctx context.Context, from, want string, level int) {
	step("rollback --undo without a rollback that was cut off")
	out, err := r.m.attempt(ctx, "bash /opt/neopbx/neopbx.sh rollback --undo --yes")
	if err == nil || !strings.Contains(out, "Nothing changed") {
		fail("FINDING: rollback --undo with nothing to undo: %v", err)
	}
	r.waitUp(ctx, want)
	r.kept = r.inventory(ctx) // what came since the update counts too
	seeded := r.kept
	step("a rollback --with-database that is cut off as %s starts", from)
	_, _ = r.m.attempt(ctx, "bash -c '. /opt/neopbx/neopbx.sh; wait_server() { kill -9 $$; }; main rollback --with-database --yes'")
	r.waitUp(ctx, from)
	r.kept = nil // the older database, without what came since
	r.check(ctx, from, 0, false, "")
	step("status after the cut, then rollback --undo")
	_, _ = r.m.attempt(ctx, "bash /opt/neopbx/neopbx.sh status")
	if r.refusals {
		// The service's account may not change the database; the server that
		// runs has it open already
		r.m.run(ctx, "chown root:root "+dataDir+"/neopbx.db")
		r.m.untouched(ctx, func() {
			r.m.expecting(ctx, manager+"rollback --undo --yes", "The server's account may not change "+dataDir+"/neopbx.db", "The database cannot be taken back")
		})
		r.m.run(ctx, "chown neopbx:neopbx "+dataDir+"/neopbx.db")
		pass("rollback --undo says no before it stops the server")
	}
	if _, err := r.m.attempt(ctx, "bash /opt/neopbx/neopbx.sh rollback --undo --yes"); err != nil {
		fail("FINDING: rollback --undo after a cut: %v; health answers %v", err, r.api.health(ctx))
	}
	r.kept = seeded
	r.check(ctx, want, 0, true, "after-undo")
	if build := str(r.api.get(ctx, "/api/pbx/status"), "asterisk", "build", "level"); level > 0 && build != fmt.Sprint(level) {
		say("NOTE after rollback --undo %s runs with Asterisk of level %s; Admin Home says so: %t", want, build, r.home(ctx, "")["asterisk_outdated"])
		r.m.run(ctx, "bash /opt/neopbx/neopbx.sh update --download")
		r.check(ctx, want, level, true, "")
		pass("update --download brings its Asterisk back")
	}
	pass("rollback --undo brings %s back with all that came since the update", want)
}

// chain is a server that takes every release: from one over the release
// between to the next, one step back and forward again.
func (r *rig) chain(ctx context.Context, from, via, to string, level int) {
	step("install %s, update to %s", from, via)
	r.m.installOld(ctx, from)
	r.connect(ctx)
	r.waitUp(ctx, from)
	r.setUp(ctx, true)
	r.seed(ctx)
	r.m.update(ctx, via)
	r.check(ctx, via, 0, true, "")
	r.kept = r.inventory(ctx) // with what was made on the release between
	step("update %s to %s", via, to)
	if to == "main" {
		r.m.update(ctx, to)
	} else {
		r.consoleUpdate(ctx, to)
	}
	r.check(ctx, r.proving, level, true, "after-"+via+"-"+to)
	step("rollback to %s", via)
	r.m.rollback(ctx, true)
	r.check(ctx, via, 0, true, "")
	step("forward again to %s", to)
	r.m.update(ctx, to)
	r.check(ctx, r.proving, level, true, "")
	r.afterwards(ctx)
}

// backAndForth is what a person may do who is not sure (#3101): a plain
// rollback, one with the database, forward, and back with the database once
// more. The data and the calls are checked at each stop.
func (r *rig) backAndForth(ctx context.Context, from, to, want string, level int) {
	const back = "bash /opt/neopbx/neopbx.sh rollback --yes --timeout 90"
	step("a plain rollback")
	_, err := r.m.attempt(ctx, back)
	pause(ctx, 5*time.Second)
	switch h := r.api.health(ctx); {
	case err == nil:
		r.check(ctx, from, 0, false, "")
	case str(h, "version") == want:
		r.check(ctx, want, level, true, "")
		pass("the plain rollback says no and leaves %s running", want)
	default:
		say("NOTE the plain rollback failed and leaves the server down: health answers %v", h)
		r.callsWithoutServer(ctx)
	}
	if str(r.api.health(ctx), "version") != from {
		step("rollback --with-database right after it")
		if _, err := r.m.attempt(ctx, back+" --with-database"); err != nil {
			fail("FINDING: rollback --with-database right after a plain rollback: %v; health answers %v", err, r.api.health(ctx))
		}
		r.check(ctx, from, 0, false, "")
	}
	step("forward again to %s", to)
	r.m.update(ctx, to)
	r.check(ctx, want, level, true, "")
	step("rollback --with-database once more")
	r.m.run(ctx, back+" --with-database")
	r.check(ctx, from, 0, false, "")
}

// consoleUpdate is Settings, Backup and updates: the channel, Check now,
// Install.
func (r *rig) consoleUpdate(ctx context.Context, to string) {
	r.askConsole(ctx, to)
	r.waitUp(ctx, to)
	r.api.signIn(ctx)
	pass("the server says %s; the update's result: %v", to, r.api.get(ctx, "/api/system/updates")["last_result"])
	if to == "1.0.0" {
		// Only from 1.1.0 on does the server renew the manager; 1.0.0's
		// own cannot download any more, so the rehearsal gives it files
		return
	}
	if r.m.kind == "docker" {
		// The host's update service goes on with Asterisk and the keeper
		// after the server is up, and then writes its result
		var last obj
		poll(ctx, 6*time.Minute, func() string { return fmt.Sprintf("the update service wrote no result: %v", last) }, func() bool {
			last, _ = r.api.get(ctx, "/api/system/updates")["last_result"].(obj)
			return str(last, "to") == to
		})
		if str(last, "outcome") != "installed" || str(last, "reason") != "" {
			fail("FINDING: the console's update ended with %v", last)
		}
		_, _ = r.m.attempt(ctx, "journalctl -u 'neopbx*update*' --no-pager -o cat | tail -40")
		pass("the host's update service installed %s: %v", to, last)
		return
	}
	poll(ctx, 5*time.Minute, func() string { return "/opt/neopbx/neopbx.sh is still not the release's" }, func() bool {
		out, _ := r.m.try(ctx, "bash /opt/neopbx/neopbx.sh version")
		return strings.Contains(out, to)
	})
	pass("the server had /opt/neopbx/neopbx.sh replaced with the release's")
	say("NOTE until the next command Asterisk is still %s, the new one is %s; Admin Home says so: %t",
		str(r.api.get(ctx, "/api/pbx/status"), "asterisk", "build", "recipe"), r.m.recipe(ctx, to), r.home(ctx, "after-console-"+to)["asterisk_outdated"])
	step("%s goes on with the Asterisk from before", to)
	// 1.0.0 was installed from files without sound packs, and its Asterisk is
	// one Admin Home rightly names: both come with the next command
	r.halfway = true
	r.check(ctx, to, 0, true, "")
	r.halfway = false
	step("neopbx.sh update --download brings the new Asterisk")
	r.m.run(ctx, "bash /opt/neopbx/neopbx.sh update --download")
}

// askConsole sets the channel, looks for the release and asks for it.
func (r *rig) askConsole(ctx context.Context, to string) {
	r.api.stepUp(ctx)
	channel := "stable"
	if strings.Contains(to, "-") {
		channel = "prerelease"
	}
	r.api.do(ctx, "PUT", "/api/settings/updates", obj{"channel": channel, "check_enabled": true})
	// The server asks GitHub without an account, 60 times an hour for each
	// address, which a runner shares with others
	var st obj
	for try := range 4 {
		if st = r.api.do(ctx, "POST", "/api/system/updates/check", nil); str(st, "check_error") == "" {
			break
		}
		left, _ := r.m.try(ctx, "curl -s https://api.github.com/rate_limit | grep -A6 '\"core\"' | tr -d ' \n'")
		say("NOTE the server could not ask for releases (try %d): %s; GitHub's limit for this address: %s", try+1, str(st, "check_error"), left)
		pause(ctx, time.Minute)
	}
	if str(st, "available", "version") != to {
		fail("the Updates page offers %q, not %s: %s", str(st, "available", "version"), to, str(st, "check_error"))
	}
	pass("the Updates page offers %s on the channel %s", to, channel)
	r.api.stepUp(ctx)
	r.api.do(ctx, "POST", "/api/system/updates/install", nil)
}

// expect is a fault: it ends the proof unless it is known in this release.
func (r *rig) expect(format string, a ...any) {
	if !r.noWayBack {
		fail("FINDING: "+format, a...)
	}
	say("NOTE known in this release (#3051): "+format, a...)
}

// fault ends the proof when the release under proof has it, and is only
// noted for the release before.
func (r *rig) fault(proving bool, format string, a ...any) {
	if proving {
		fail("FINDING: "+format, a...)
	}
	say("NOTE in the release before: "+format, a...)
}

// automatic is a console update to a version that never gets healthy: it
// starts and migrates, and its own look at its health is blocked like the
// update service's. The version before must run again then, with its data.
func (r *rig) automatic(ctx context.Context, from, to string) {
	step("install %s (%s)", from, r.m.kind)
	r.m.installOld(ctx, from)
	r.connect(ctx)
	r.waitUp(ctx, from)
	r.setUp(ctx, true)
	r.seed(ctx)
	step("update to %s from the console, and it never gets healthy: nobody on the machine reaches port 3376, the server's own check included", to)
	r.m.run(ctx, "nft 'add table inet proof; add chain inet proof out { type filter hook output priority 0; }; add rule inet proof out tcp dport 3376 drop'")
	r.askConsole(ctx, to)
	const result = "/var/lib/neopbx/updates/result.json"
	var out string
	poll(ctx, 6*time.Minute, func() string { return "the update service wrote no result: " + out }, func() bool {
		out, _ = r.m.try(ctx, "cat "+result+"; systemctl is-active neopbx-update.service")
		return strings.Contains(out, "outcome") && !strings.Contains(out, "activating")
	})
	say("  the update's result: %s", out)
	r.m.run(ctx, "nft delete table inet proof")
	pause(ctx, 45*time.Second)
	h := r.api.health(ctx)
	_, _ = r.m.attempt(ctx, "systemctl --no-pager show -p ActiveState,SubState,NRestarts neopbx-server; /opt/neopbx/bin/neopbx-server version; journalctl -u neopbx-server -n 12 --no-pager -o cat; bash /opt/neopbx/neopbx.sh status")
	if str(h, "version") == from {
		r.check(ctx, from, 0, false, "")
		pass("the automatic way back leaves %s running with its data", from)
		step("the new version again, and nothing in its way")
		r.m.update(ctx, to)
		r.check(ctx, r.m.versionOf(to), 0, true, "after-way-back-"+to)
	} else {
		r.expect("the automatic way back leaves the server down: health answers %v", h)
		if r.alice != nil {
			r.callsWithoutServer(ctx)
		}
		step("the way on: the printed command")
		r.m.update(ctx, to)
		r.waitUp(ctx, r.m.versionOf(to))
		r.api.signIn(ctx)
		r.calls(ctx, false)
		pass("the printed command brings the server up as %s with its data", to)
	}
}

// callsWithoutServer says whether the phones still reach each other.
func (r *rig) callsWithoutServer(ctx context.Context) {
	c, cancel := context.WithTimeout(ctx, 20*time.Second)
	defer cancel()
	out, err := r.alice.Dial(c, "202")
	if err == nil {
		err = out.WaitRinging(c)
		_ = out.Hangup(c)
	}
	say("NOTE without the server 201 calls 202: %v (nil means it rings)", err)
}

func (r *rig) fresh(ctx context.Context, to string, level int) {
	step("fresh install of %s (%s)", to, r.m.kind)
	r.m.installNew(ctx, to)
	r.connect(ctx)
	r.waitUp(ctx, r.m.versionOf(to))
	r.api.signIn(ctx)
	pass("the first run is done: the owner signs in with the password from the file, over HTTPS")
	r.certificate()
	sim := r.sim
	r.sim = nil
	r.setUp(ctx, false)
	r.check(ctx, r.m.versionOf(to), level, false, "fresh-"+to)
	r.sim = sim
	if r.home(ctx, "")["plain_http_open"] {
		fail("a new install leaves the plain HTTP port open")
	}
	pass("a new install keeps port 3376 to itself")
	r.phonesBack(ctx)
}
