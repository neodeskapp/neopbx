package main

import (
	"context"
	"strings"
	"time"
)

// Folders of a native install that are links to another file system, as on a
// second disk (#3185).

const disk = "/srv/disk2"

// linkable are the folders -link names, with the owner and mode the script
// gives them.
var linkable = map[string]struct{ path, rights string }{
	"data":   {"/var/lib/neopbx", "neopbx:neopbx 700"},
	"config": {"/etc/asterisk", "neopbx:asterisk 2750"},
}

// moveToDisk does what an admin does: stop, move the folders with their
// rights, leave links, start again.
func (r *rig) moveToDisk(ctx context.Context, from string) {
	step("move %s to a second file system and leave links", strings.Join(r.links, " and "))
	script := "set -e; mkdir -p " + disk + "; mount -t tmpfs -o size=3g,mode=755 disk2 " + disk + "; systemctl stop neopbx-server neopbx-asterisk"
	for _, name := range r.links {
		l, ok := linkable[name]
		if !ok || r.m.kind != "native" {
			fail("-link takes data and config of a native install, not %q", name)
		}
		script += "; cp -a " + l.path + " " + disk + "/" + name + "; mv " + l.path + " " + l.path + ".moved; ln -s " + disk + "/" + name + " " + l.path
	}
	r.m.run(ctx, script+"; systemctl start neopbx-asterisk neopbx-server")
	r.waitUp(ctx, from)
	r.linksHold(ctx)
}

// linksHold checks that the folders are still links, that what they lead to
// has the rights the script gives, and that the data goes there.
func (r *rig) linksHold(ctx context.Context) {
	for _, name := range r.links {
		l := linkable[name]
		out, err := r.m.try(ctx, "readlink "+l.path+" && stat -Lc '%U:%G %a' "+l.path)
		if want := disk + "/" + name + "\n" + l.rights; err != nil || strings.TrimSpace(out) != want {
			fail("FINDING: %s is not the link with its rights any more: %q, not %q", l.path, out, want)
		}
	}
	if len(r.links) > 0 {
		pass("%s: still links, with the rights as before", strings.Join(r.links, " and "))
	}
}

// backupAgain makes a backup of the folders behind the links.
func (r *rig) backupAgain(ctx context.Context) {
	if len(r.links) == 0 {
		return
	}
	before := len(r.api.items(ctx, "/api/backups"))
	r.api.do(ctx, "POST", "/api/backups", obj{"name": "Behind the links"})
	poll(ctx, 2*time.Minute, func() string { return "FINDING: a backup of linked folders did not finish" }, func() bool {
		return len(r.api.items(ctx, "/api/backups")) > before
	})
	pass("a backup with the folders behind links")
}

// refused is an update of an install whose data folder leads to a folder of
// root's that the service may use through its group: 1.1.0 works there, and
// the update stops before it touches anything.
func (r *rig) refused(ctx context.Context, from, to string, level int) {
	step("the linked data folder belongs to root, the service writes there through its group")
	r.m.run(ctx, "systemctl stop neopbx-server && chown root:neopbx "+disk+"/data && chmod 2770 "+disk+"/data && systemctl start neopbx-server")
	r.waitUp(ctx, from)
	r.api.signIn(ctx)
	r.calls(ctx, true)
	pass("%s works like that", from)

	const state = "stat -c '%U:%G %a' " + disk + "/data; systemctl show -p MainPID neopbx-server neopbx-asterisk; sha256sum /opt/neopbx/bin/neopbx-server"
	before := r.m.run(ctx, state)
	step("update to %s, which has to refuse", to)
	out, err := r.m.tryUpdate(ctx, to)
	if err == nil || !strings.Contains(out, "Could not set the rights of /var/lib/neopbx.") {
		fail("FINDING: the update does not stop at the folder of root's: %v", err)
	}
	if strings.Contains(out, "fault in the installer") {
		fail("FINDING: the refusal is reported as a fault in the installer")
	}
	if after := r.m.run(ctx, state); after != before {
		fail("FINDING: the refused update changed something:\n%s\nbefore:\n%s", after, before)
	}
	r.waitUp(ctx, from)
	r.stillThere(ctx)
	r.calls(ctx, true)
	pass("the update stops with its reason, and %s goes on running, never restarted", from)

	step("the folder belongs to the service again, and the update goes through")
	r.m.run(ctx, "chown neopbx:neopbx "+disk+"/data")
	r.m.update(ctx, to)
	r.check(ctx, r.proving, level, true, "after-refusal-"+to)
}
