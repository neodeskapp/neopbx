package main

import (
	"context"
	"fmt"
	"time"
)

// mediaRights gives Asterisk the media folder of a native install again.
const mediaRights = "cd /var/lib/neopbx-media && chgrp -R asterisk . && chmod -R u=rwX,g=rX,o= . && find . -type d -exec chmod g+s {} +"

// restores restores a backup of a native install in the console and with the
// command line, and looks each time whether callers hear the greeting.
func (r *rig) restores(ctx context.Context, version string) {
	step("install %s (%s)", version, r.m.kind)
	r.m.installOld(ctx, version)
	r.connect(ctx)
	r.waitUp(ctx, version)
	r.setUp(ctx, true)
	r.seed(ctx)
	id := ""
	for _, b := range r.api.items(ctx, "/api/backups") {
		if str(b, "name") == "Before the proof" {
			id = str(b, "id")
		}
	}
	silent := 0
	look := func(how string) {
		r.waitUp(ctx, version)
		r.api.signIn(ctx)
		r.stillThere(ctx)
		if err := r.greetingPlays(ctx); err != nil {
			silent++
			say("NOTE after a restore %s callers do not hear the greeting: %v", how, err)
			_, _ = r.m.attempt(ctx, "journalctl -u neopbx-server --no-pager -o cat | grep -i 'media folder' | tail -3; "+
				"find /var/lib/neopbx-media -maxdepth 3 -printf '%u:%g %m %P\\n' | grep -v ' sounds/' | head -20")
			r.m.run(ctx, mediaRights)
			if err := r.greetingPlays(ctx); err != nil {
				fail("the command does not repair it: %v", err)
			}
			pass("this command repairs it: %s", mediaRights)
			return
		}
		pass("after a restore %s callers hear the greeting", how)
	}

	step("restore in the console")
	r.api.stepUp(ctx)
	r.api.do(ctx, "POST", "/api/backups/"+id+"/restore", obj{"confirm": "Before the proof"})
	pause(ctx, 20*time.Second)
	look("in the console")

	step("restore with neopbx local restore")
	const file = "/var/tmp/proof-backup.tar"
	r.m.run(ctx, "set -e; install -o neopbx -g neopbx -m 0600 /var/lib/neopbx/backups/"+id+"*.tar "+file+
		"; systemctl stop neopbx-server; cd /; neopbx local restore "+file+" --yes; systemctl start neopbx-server")
	look("on the command line")
	if silent > 0 {
		fail("FINDING: %d of 2 restores leave the greeting silent", silent)
	}
}

// greetingPlays calls the mailbox and says why its greeting is not heard.
func (r *rig) greetingPlays(ctx context.Context) error {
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
	heard := out.Hears(c, greetingTone)
	end, stop := context.WithTimeout(ctx, 10*time.Second)
	defer stop()
	_ = out.Hangup(end)
	return heard
}
