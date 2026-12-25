package main

import (
	"context"
	"fmt"
	"strings"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calls/sandbox"
)

const laterTone = 1300.0 // a greeting uploaded after a restore

// restores is what callers hear at a mailbox after a restore: on from, where
// it is silent on a native install, after the update of that server to to, and
// after a restore in the console and one on the command line there, each time
// with the restored greeting and one uploaded afterwards.
func (r *rig) restores(ctx context.Context, from, to string) {
	step("install %s (%s)", from, r.m.kind)
	r.m.installOld(ctx, from)
	r.connect(ctx)
	r.waitUp(ctx, from)
	r.setUp(ctx, true)
	r.seed(ctx)
	id := ""
	for _, b := range r.api.items(ctx, "/api/backups") {
		if str(b, "name") == "Before the proof" {
			id = str(b, "id")
		}
	}

	step("a restore on the command line of %s", from)
	r.restoreByHand(ctx, id)
	r.afterRestore(ctx, from)
	err := r.greetingPlays(ctx, greetingTone)
	say("  callers of %s after it: %v (nil means they hear the greeting)", from, err)
	if err == nil && r.m.kind == "native" {
		fail("the greeting is not silent on %s, so the update below proves nothing", from)
	}
	r.mediaRights(ctx)

	step("update that server to %s", to)
	r.m.update(ctx, to)
	r.waitUp(ctx, r.proving)
	r.api.signIn(ctx)
	r.stillThere(ctx)
	r.hear(ctx, "after the update, with no other command", greetingTone)
	r.mediaRights(ctx)
	r.upload(ctx, laterTone)
	r.hear(ctx, "uploaded after the update", laterTone)
	if r.m.kind == "native" {
		r.settled(ctx)
		r.hear(ctx, "after one more restart", laterTone)
	}

	step("a restore in the console of %s", to)
	r.api.signIn(ctx)
	r.api.do(ctx, "POST", "/api/backups/"+id+"/restore", obj{"confirm": "Before the proof"})
	pause(ctx, 20*time.Second)
	r.afterRestore(ctx, r.proving)
	r.hear(ctx, "after the restore in the console", greetingTone)
	r.mediaRights(ctx)
	r.upload(ctx, laterTone)
	r.hear(ctx, "uploaded after the restore in the console", laterTone)

	step("a restore on the command line of %s", to)
	r.restoreByHand(ctx, id)
	r.afterRestore(ctx, r.proving)
	r.hear(ctx, "after the restore on the command line", greetingTone)
	r.upload(ctx, laterTone)
	r.hear(ctx, "uploaded after the restore on the command line", laterTone)
	r.owners(ctx)
	r.upload(ctx, greetingTone) // the one calls listens for
	r.calls(ctx, true)
	if r.unheard > 0 {
		fail("FINDING: %d of these checks failed", r.unheard)
	}
}

func (r *rig) afterRestore(ctx context.Context, version string) {
	r.waitUp(ctx, version)
	r.api.signIn(ctx)
	r.stillThere(ctx)
}

// restoreByHand types the restore the docs name.
func (r *rig) restoreByHand(ctx context.Context, id string) {
	const file = "/var/tmp/proof-backup.tar"
	if r.m.kind == "docker" {
		r.m.run(ctx, "set -e; cp /opt/neopbx/data/neopbx/backups/"+id+"*.tar "+file+"; bash /opt/neopbx/neopbx-docker.sh restore "+file+" --yes")
		return
	}
	r.m.run(ctx, "set -e; install -o neopbx -g neopbx -m 0600 /var/lib/neopbx/backups/"+id+"*.tar "+file+
		"; systemctl stop neopbx-server; cd /; neopbx local restore "+file+" --yes; systemctl start neopbx-server")
}

func (r *rig) upload(ctx context.Context, tone float64) {
	r.api.signIn(ctx)
	r.api.form(ctx, "PUT", "/api/voicemail/boxes/"+r.box+"/greetings/unavailable", nil, "greeting.wav",
		sandbox.ToneWAV([]float64{tone}, 4*time.Second))
}

// hear notes a silent greeting and goes on, so one run shows them all.
func (r *rig) hear(ctx context.Context, when string, tone float64) {
	if err := r.greetingPlays(ctx, tone); err != nil {
		r.unheard++
		say("NOTE SILENT %s: %v", when, err)
		return
	}
	pass("callers hear the greeting %s", when)
}

// settled restarts the server and checks that it leaves the media folder
// alone: the same folders and files, by inode, with the same rights.
func (r *rig) settled(ctx context.Context) {
	const list = "cd /var/lib/neopbx-media && find . -printf '%i %y %u:%g %m %p\\n' | sort -k5"
	step("one more restart")
	before, err := r.m.try(ctx, list)
	must(err)
	for l := range strings.Lines(before) {
		if f := strings.Fields(l); len(f) >= 4 && (f[1] == "d" && f[3] != "2750" || f[1] == "f" && f[3] != "640" || f[1] != "l" && f[2] != "neopbx:asterisk") {
			say("NOTE other rights than 2750 and 640 for neopbx:asterisk: %s", strings.TrimSpace(l))
		}
	}
	r.m.run(ctx, "touch /var/tmp/restarted; systemctl restart neopbx-server")
	r.waitUp(ctx, r.proving)
	pause(ctx, 5*time.Second)
	after, err := r.m.try(ctx, list)
	must(err)
	out, _ := r.m.try(ctx, "journalctl -u neopbx-server --no-pager -o cat --since \"$(stat -c %y /var/tmp/restarted | cut -c1-19)\" | grep -F '[media]'")
	say("  the server says of the media folder: %q", strings.TrimSpace(out))
	if after != before {
		had := map[string]bool{}
		for l := range strings.Lines(before) {
			had[l] = true
		}
		for l := range strings.Lines(after) {
			if !had[l] {
				say("    new or changed: %s", strings.TrimSpace(l))
			}
		}
		r.unheard++
		say("NOTE CHANGED: the second start changed the media folder")
		return
	}
	pass("the second start changes nothing in the media folder, %d folders and files", strings.Count(before, "\n"))
}

// mediaRights shows whom the voicemail folders belong to.
func (r *rig) mediaRights(ctx context.Context) {
	dir := "/var/lib/neopbx-media"
	if r.m.kind == "docker" {
		dir = "/opt/neopbx/data/neopbx/media"
	}
	out, _ := r.m.try(ctx, "find "+dir+"/voicemail -printf '%U:%G %m %P\\n' | head -12")
	say("  voicemail in the media folder:\n    %s", strings.ReplaceAll(strings.TrimSpace(out), "\n", "\n    "))
	if r.m.kind == "native" {
		out, _ = r.m.try(ctx, "journalctl -u neopbx-server --no-pager -o cat | grep -F '[media]' | tail -3")
		say("    %s", strings.TrimSpace(out))
	}
}

// greetingPlays calls the mailbox and says why its greeting is not heard.
func (r *rig) greetingPlays(ctx context.Context, tone float64) error {
	r.register(ctx, r.alice, "Alice")
	c, cancel := context.WithTimeout(ctx, 20*time.Second)
	defer cancel()
	out, err := r.alice.Dial(c, "*4202")
	if err != nil {
		return err
	}
	out.Mute(true)
	if err := out.WaitAnswered(c); err != nil {
		return fmt.Errorf("the mailbox does not answer: %w", err)
	}
	heard := out.Hears(c, tone)
	end, stop := context.WithTimeout(ctx, 10*time.Second)
	defer stop()
	_ = out.Hangup(end)
	return heard
}
