package main

import (
	"context"
	"crypto/rand"
	"encoding/hex"
	"strings"
	"time"
)

// An update that fails and goes back by itself, and a rollback with the
// database, on SQLite and on PostgreSQL. After each step the server runs with
// its data, and the data folder's files belong to the service's account.

const (
	dataDir = "/var/lib/neopbx"
	manager = "bash /opt/neopbx/neopbx.sh "
	dropIn  = "/etc/systemd/system/neopbx-server.service.d/proof.conf"
	hook    = "/usr/local/sbin/proof-hook"
)

// refusals are the manager's words when it may not go on. attempt fails the
// proof when one shows in a run that does not expect it.
var refusals = []string{"Could not set the rights of", "account may not", "cannot be put in place", "cannot be taken back",
	"The copy of the database failed", "stopped before it changed anything"}

func refusal(out string) string {
	for _, s := range refusals {
		if strings.Contains(out, s) {
			return s
		}
	}
	return ""
}

// expecting runs a command that has to end with an error that says all words.
func (m *machine) expecting(ctx context.Context, script string, words ...string) string {
	m.refusing = true
	defer func() { m.refusing = false }()
	out, err := m.attempt(ctx, script)
	if err == nil {
		fail("FINDING: it went through instead of ending with an error")
	}
	for _, w := range words {
		if !strings.Contains(out, w) {
			fail("FINDING: the error does not say %q", w)
		}
	}
	if strings.Contains(out, "fault in the installer") {
		fail("FINDING: the error is reported as a fault in the installer")
	}
	return out
}

// untouched runs what and checks that the server and Asterisk were neither
// stopped nor replaced.
func (m *machine) untouched(ctx context.Context, what func()) {
	state := "systemctl show -p MainPID neopbx-server neopbx-asterisk; sha256sum /opt/neopbx/bin/neopbx-server"
	if m.kind == "docker" {
		state = "docker inspect -f '{{.Id}} {{.State.StartedAt}}' neopbx-server neopbx-asterisk"
	}
	before := m.run(ctx, state)
	what()
	if after := m.run(ctx, state); after != before {
		fail("FINDING: the server or Asterisk was stopped or replaced:\n%s\nbefore:\n%s", after, before)
	}
}

// owners checks who the files of a native install's data folder belong to.
func (r *rig) owners(ctx context.Context) {
	if r.m.kind != "native" {
		return
	}
	out, err := r.m.try(ctx, "find -H "+dataDir+` ! \( -user neopbx -group neopbx \) -printf '%u:%g %m %p\n'`)
	must(err)
	if out = strings.TrimSpace(out); out != "" {
		fail("FINDING: files of the data folder do not belong to the service's account:\n%s", out)
	}
	pass("every file of the data folder belongs to the service's account")
}

// usePostgres puts PostgreSQL on the machine and its address into the
// settings before the install.
func (m *machine) usePostgres(ctx context.Context) {
	b := make([]byte, 12)
	_, _ = rand.Read(b)
	pw := hex.EncodeToString(b)
	hide(pw)
	m.run(ctx, `set -e; export DEBIAN_FRONTEND=noninteractive; apt-get update -q >/dev/null
apt-get install -y -q --no-install-recommends postgresql util-linux >/dev/null; systemctl start postgresql
until runuser -u postgres -- psql -qc 'select 1' >/dev/null 2>&1; do sleep 1; done
runuser -u postgres -- psql -qc "create role neopbx login password '`+pw+`'" -c 'create database neopbx owner neopbx'
install -d -m 0755 /etc/neopbx; umask 027
printf '%s\n' NEOPBX_HTTPS=on NEOPBX_PLAIN_HOST=127.0.0.1 'NEOPBX_DATABASE_URL=postgres://neopbx:`+pw+`@127.0.0.1:5432/neopbx?sslmode=disable' >/etc/neopbx/neopbx.env`)
}

// newFails makes the server of version fail from its next start on, and no
// other. late: it starts, migrates and is healthy for itself, and root gets no
// answer from it. Otherwise it ends before it opens the database.
func (m *machine) newFails(ctx context.Context, version string, late bool) {
	then, unit := "exit 1", `ExecStart=\nExecStart=`+hook
	last := "exec /opt/neopbx/bin/neopbx-server"
	if late {
		unit, last = "ExecStartPre=+"+hook, "exit 0"
		then = "nft 'add table inet proof; add chain inet proof out { type filter hook output priority 0; }; add rule inet proof out meta skuid 0 tcp dport 3376 drop'"
	}
	m.run(ctx, `set -e; mkdir -p `+strings.TrimSuffix(dropIn, "/proof.conf")+`
cat >`+hook+` <<'E'
#!/bin/bash
[ "$(id -u)" != 0 ] || nft delete table inet proof 2>/dev/null
case "$(env -u NEOPBX_ENV_FILE /opt/neopbx/bin/neopbx-server version)" in "neopbx-server `+version+` "* | "neopbx-server `+version+`") `+then+` ;; esac
`+last+`
E
chmod 0755 `+hook+`; printf '[Service]\n`+unit+`\n' >`+dropIn+`; systemctl daemon-reload`)
}

func (m *machine) newWorks(ctx context.Context) {
	m.run(ctx, "rm -f "+dropIn+" "+hook+"; systemctl daemon-reload; nft delete table inet proof 2>/dev/null; true")
}

func (r *rig) failing(ctx context.Context, from, to string, level int) {
	const back = manager + "rollback --with-database --yes"
	want := r.proving
	r.owners(ctx)

	step("update to %s by hand, which fails and goes back by itself", to)
	r.m.newFails(ctx, want, !r.postgres)
	r.m.expecting(ctx, r.m.nativeUpdate(to)+" --timeout 90", "The update failed and was rolled back")
	r.m.newWorks(ctx)
	r.check(ctx, from, 0, true, "")
	pass("the failed update leaves %s running with its data", from)

	if r.postgres {
		r.postgresBack(ctx, from, to, level)
		return
	}

	step("the same, and the database's folder is not the service's any more")
	r.m.newFails(ctx, want, true)
	const away = dataDir + "/elsewhere"
	r.m.run(ctx, "set -e; systemctl stop neopbx-server; cd "+dataDir+"; install -d -o neopbx -g neopbx -m 0755 elsewhere; mv neopbx.db elsewhere/; "+
		"[ ! -f neopbx.db-wal ] || mv neopbx.db-wal elsewhere/; ln -s elsewhere/neopbx.db neopbx.db; chown -h neopbx:neopbx neopbx.db; systemctl start neopbx-server")
	r.waitUp(ctx, from)
	// The new server keeps the database from before and then changes its own;
	// from that moment on the folder is root's
	stamp, _ := r.m.try(ctx, "cat "+dataDir+"/before-update/.version.json")
	watching, stop := context.WithCancel(ctx)
	changed := make(chan bool, 1)
	go func() {
		for watching.Err() == nil {
			now, err := r.m.try(watching, "cat "+dataDir+"/before-update/.version.json")
			if err == nil && now != stamp {
				pause(watching, 5*time.Second)
				_, err = r.m.try(watching, "chown root:root "+away+" && chmod 0755 "+away)
				changed <- err == nil
				return
			}
			pause(watching, time.Second)
		}
		changed <- false
	}()
	r.m.expecting(ctx, r.m.nativeUpdate(to)+" --timeout 90", "account may not change "+away, "The server stays "+want)
	stop()
	if !<-changed {
		fail("the new server kept no database from before, so this step proved nothing")
	}
	r.m.newWorks(ctx)
	r.waitUp(ctx, want)
	r.api.signIn(ctx)
	r.stillThere(ctx)
	pass("%s stays with its database and comes up again", want)
	r.m.run(ctx, "set -e; systemctl stop neopbx-server; cd "+dataDir+"; chown neopbx:neopbx elsewhere; rm neopbx.db; mv elsewhere/neopbx.db .; "+
		"[ ! -s elsewhere/neopbx.db-wal ] || mv elsewhere/neopbx.db-wal .; rm -rf elsewhere; systemctl start neopbx-server")
	r.m.update(ctx, to)
	r.check(ctx, want, level, true, "after-failed-"+to)

	step("rollback --with-database while the database is a link to a file of root's")
	r.m.run(ctx, "set -e; install -d -m 0755 /srv/other; cd "+dataDir+"; cp neopbx.db /srv/other/neopbx.db; chown root:root /srv/other/neopbx.db; "+
		"chmod 0600 /srv/other/neopbx.db; mv neopbx.db neopbx.db.kept; ln -s /srv/other/neopbx.db neopbx.db")
	r.m.untouched(ctx, func() {
		out := r.m.expecting(ctx, back, "The server's account may not change /srv/other/neopbx.db", "The copy cannot be put in place",
			"Put a file of the server's own there and run the rollback again.")
		if strings.Contains(out, "Free some disk space") {
			fail("FINDING: the error speaks of a full disk")
		}
	})
	r.m.run(ctx, "set -e; cd "+dataDir+"; rm neopbx.db; mv neopbx.db.kept neopbx.db; [ \"$(stat -c '%U %a' /srv/other/neopbx.db)\" = 'root 600' ]; rm -r /srv/other")
	r.waitUp(ctx, want)
	pass("the rollback says no before it stops the server")

	step("rollback --with-database with a copy that belongs to root")
	r.m.run(ctx, "chown root:root "+dataDir+"/before-update/*")
	const give = "chown -hR neopbx:neopbx " + dataDir + "/before-update"
	r.m.untouched(ctx, func() {
		out := r.m.expecting(ctx, back, "The server's account may not read and change "+dataDir+"/before-update", "The copy cannot be put in place",
			"Give the kept copy to it and run the rollback again: sudo "+give)
		if strings.Contains(out, "Free some disk space") {
			fail("FINDING: the error speaks of a full disk")
		}
	})
	r.waitUp(ctx, want)
	r.m.run(ctx, give)
	r.m.run(ctx, back)
	r.check(ctx, from, 0, true, "")

	step("forward again to %s, then a restore as the server's account", to)
	r.m.update(ctx, to)
	r.check(ctx, want, level, true, "")
	id := ""
	for _, b := range r.api.items(ctx, "/api/backups") {
		if str(b, "name") == "Before the proof" {
			id = str(b, "id")
		}
	}
	const file = "/var/tmp/proof-backup.tar"
	r.m.run(ctx, "set -e; install -o neopbx -g neopbx -m 0600 "+dataDir+"/backups/"+id+"*.tar "+file+"; systemctl stop neopbx-server")
	how := ""
	for _, c := range []string{"neopbx local restore " + file + " --yes",
		"runuser -u neopbx -- env NEOPBX_ENV_FILE=/etc/neopbx/neopbx.env /opt/neopbx/bin/neopbx-server restore " + file + " --yes"} {
		if _, err := r.m.attempt(ctx, "cd /; "+c); err == nil {
			how = c
			break
		}
		say("NOTE this does not restore: %s", c)
	}
	if how == "" {
		fail("FINDING: no command restores the backup as the server's account")
	}
	r.m.run(ctx, "systemctl start neopbx-server")
	r.waitUp(ctx, want)
	r.api.signIn(ctx)
	r.stillThere(ctx)
	r.owners(ctx)
	r.printer(ctx) // the backup is from before the printer
	r.calls(ctx, true)
	pass("the restore brings the data back: %s", how)
}

// postgresBack is the way back on PostgreSQL: the manager keeps no copy there
// and says so, and a dump made before the update goes back first.
func (r *rig) postgresBack(ctx context.Context, from, to string, level int) {
	const pg = "runuser -u postgres -- "
	r.m.run(ctx, pg+"pg_dump -Fc -f /var/tmp/before.dump neopbx")
	step("update to %s", to)
	r.m.update(ctx, to)
	r.check(ctx, r.proving, level, true, "after-postgres-"+to)

	step("rollback --with-database, which PostgreSQL does not have")
	r.m.untouched(ctx, func() {
		r.m.expecting(ctx, manager+"rollback --with-database --yes", "The database is PostgreSQL", "Nothing changed")
	})
	step("the way back it names: stop, put the dump back, roll back without --with-database")
	r.m.run(ctx, "set -e; systemctl stop neopbx-server; cd /; "+pg+"dropdb neopbx; "+pg+"createdb -O neopbx neopbx; "+pg+"pg_restore -d neopbx /var/tmp/before.dump")
	r.m.run(ctx, manager+"rollback --yes")
	r.check(ctx, from, 0, true, "")
	step("forward again to %s", to)
	r.m.update(ctx, to)
	r.check(ctx, r.proving, level, true, "")
}

// refusedDocker is the check of a folder of root's (links.go) for Docker: the
// media folder of the server, inside its data.
func (r *rig) refusedDocker(ctx context.Context, from, to string, level int) {
	const data = "/opt/neopbx/data/neopbx"
	// The image does not start on a media folder that is not its own, so the
	// link comes while the server runs
	step("the media folder is a link to a folder of root's, the service writes there through its group")
	r.m.run(ctx, "set -e; cd "+data+"; chown 0:5060 media; chmod 2770 media; mv media media.root; ln -s media.root media")
	r.calls(ctx, true)
	step("update to %s, which has to refuse", to)
	r.m.untouched(ctx, func() {
		r.m.expecting(ctx, r.m.dockerUpdate(to), "Could not set the rights of "+data+"/media.", "Is it a link? It has to be a folder.")
	})
	r.m.run(ctx, `[ "$(stat -c '%u:%g %a' `+data+`/media.root)" = '0:5060 2770' ]`)
	r.stillThere(ctx)
	r.calls(ctx, true)
	pass("the update stops with its reason, and %s goes on running", from)
	r.m.run(ctx, "set -e; cd "+data+"; rm media; mv media.root media; chown 5061:5060 media; chmod 2750 media")
	r.m.update(ctx, to)
	r.check(ctx, r.proving, level, true, "after-refusal-"+to)
}
