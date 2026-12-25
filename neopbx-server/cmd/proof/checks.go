package main

import (
	"context"
	"crypto/rand"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"net/http"
	"net/url"
	"slices"
	"strings"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/ipp"
	"github.com/neodeskapp/neopbx/neopbx-server/ipp/ipptest"
	"github.com/neodeskapp/neopbx/neopbx-server/phonefarm"
)

// What 1.2.0 changes for an install that updates: rights, the fax speed, the
// fax printers, the audit log and the phones a restart of Asterisk loses.

const (
	parkSlot    = "701"
	parkSeconds = 10
	frida       = "frida" // a receptionist's account from before the update
	helperRole  = "desk_helper"
)

// seedAccess makes who has rights before the update: a receptionist, a role
// and an API token with the old right for status and forwarding.
func (r *rig) seedAccess(ctx context.Context) {
	b := make([]byte, 12)
	_, _ = rand.Read(b)
	r.fridaPassword = "Frida-" + hex.EncodeToString(b)
	hide(r.fridaPassword)
	r.api.do(ctx, "POST", "/api/users", obj{"username": frida, "password": r.fridaPassword, "role": "receptionist"})
	r.api.do(ctx, "POST", "/api/roles", obj{"key": helperRole, "name": "Desk helper", "base_role": "user",
		"permissions": []string{"presence.view", "account.view", "extension.view", "status.edit"}})
	r.token = str(r.api.do(ctx, "POST", "/api/tokens", obj{"name": "Status script", "permissions": []string{"status.edit"}}), "token")
	hide(r.token)
	if r.token == "" {
		fail("the new API token is not in the answer")
	}
	r.api.do(ctx, "POST", "/api/park-slots", obj{"number": parkSlot, "name": "Front desk", "timeout_seconds": parkSeconds})
	// A speed the releases before offered and did not hold
	if _, err := r.api.try(ctx, "PATCH", "/api/fax/settings", obj{"min_rate_bps": 2400, "max_rate_bps": 7200}); err != nil {
		// 1.2.0 has neither (the restore jobs start on it)
		r.api.do(ctx, "PATCH", "/api/fax/settings", obj{"max_rate_bps": 9600})
	}
	pass("a receptionist, a role and an API token with status.edit, a parking slot, 7200 as the highest fax speed")
}

// access checks that the account and the token from before still sign in, and
// what they may do.
func (r *rig) access(ctx context.Context, proving bool) {
	f := newAPI(r.api.base, r.fridaPassword)
	f.do(ctx, "POST", "/api/auth/login", obj{"username": frida, "password": r.fridaPassword})
	script := newAPI(r.api.base, "")
	script.bearer = r.token
	granted := func(m obj) []string {
		list, _ := m["permissions"].([]any)
		var out []string
		for _, x := range list {
			out = append(out, fmt.Sprint(x))
		}
		return out
	}
	tokenHas := granted(script.get(ctx, "/api/tokens/current"))
	helper := granted(r.api.get(ctx, "/api/roles/"+helperRole))
	if !slices.Contains(tokenHas, "status.edit") || !slices.Contains(helper, "status.edit") {
		fail("status.edit is gone: the token has %v, the role %v", tokenHas, helper)
	}
	if !proving {
		pass("the receptionist and the API token still sign in, the role is as before")
		return
	}
	if !slices.Contains(tokenHas, "forwarding.edit") || !slices.Contains(helper, "forwarding.edit") {
		fail("FINDING: whoever had status.edit has both rights after the update: the token has %v, the role %v", tokenHas, helper)
	}
	for role, want := range map[string]bool{"receptionist": false, "manager": true} {
		has := granted(r.api.get(ctx, "/api/roles/"+role))
		if !slices.Contains(has, "status.edit") || slices.Contains(has, "forwarding.edit") != want {
			fail("FINDING: the role %s has %v", role, has)
		}
	}
	base := "/api/extensions/" + r.bobExt
	may := func(who string, a *api, method, path string, in obj, want bool) {
		body, _ := json.Marshal(in)
		code, data, err := a.raw(ctx, method, base+path, "application/json", body)
		must(err)
		if (code/100 == 2) != want || !want && code != http.StatusForbidden {
			fail("FINDING: %s, %s %s answered %d: %.300s", who, method, path, code, data)
		}
	}
	status, forwarding := obj{"status": "available"}, obj{"mobile_number": ""}
	may("the receptionist", f, "PUT", "/status", status, true)
	may("the receptionist", f, "PATCH", "/forwarding", forwarding, false)
	may("the token", script, "PUT", "/status", status, true)
	may("the token", script, "PATCH", "/forwarding", forwarding, true)
	pass("rights: the receptionist sets a status and no forwarding, the token and the role from before do both")
}

// audit checks that the log goes on and names the plays of this check.
func (r *rig) audit(ctx context.Context, since time.Time, proving bool) {
	if !proving {
		return // its entries from before are compared by the inventory
	}
	q := "&from=" + url.QueryEscape(since.UTC().Format(time.RFC3339))
	for _, action := range []string{"recording.played", "voicemail.message_listened"} {
		if len(r.api.items(ctx, "/api/audit-log?limit=50&action="+action+q)) == 0 {
			fail("FINDING: the audit log has no %s although one was just played", action)
		}
	}
	pass("the audit log names the recording and the message that were just played")
}

// wayBack checks that the update left what a rollback needs.
func (r *rig) wayBack(ctx context.Context) {
	if r.m.kind == "native" {
		r.m.run(ctx, "test -n \"$(ls -A /var/lib/neopbx/before-update)\" && ls -l /var/lib/neopbx/before-update")
		pass("the update kept a copy of the database")
		return
	}
	for _, b := range r.api.items(ctx, "/api/backups") {
		if str(b, "name") == "Before the update" {
			size := len(r.api.file(ctx, "/api/backups/"+str(b, "id")+"/download"))
			pass("the update made a backup, of %s with schema %s, %d bytes", str(b, "product_version"), str(b, "schema_version"), size)
			return
		}
	}
	fail("FINDING: the update left no backup")
}

// park parks a caller with a blind transfer; nobody takes the call, so it
// rings the one who parked it.
func (r *rig) park(ctx context.Context) {
	c, cancel := context.WithTimeout(ctx, time.Minute)
	defer cancel()
	out, err := r.alice.Dial(c, "202")
	must(err)
	in, err := r.bob.WaitCall(c)
	must(err)
	must(in.Answer(c))
	must(out.WaitAnswered(c))
	must(out.HearsOnly(c, bobTone))
	must(in.Transfer(c, parkSlot))
	code, err := in.WaitTransferResult(c)
	must(err)
	if code != 200 {
		fail("parking on %s answered %d", parkSlot, code)
	}
	parked := time.Now()
	must(in.WaitEnded(c))
	must(out.HearsOtherAudio(c))
	back, err := r.bob.WaitCall(c)
	must(err)
	after := time.Since(parked)
	must(back.Answer(c))
	must(back.HearsOnly(c, aliceTone))
	must(out.HearsOnly(c, bobTone))
	must(out.Hangup(c))
	must(back.WaitEnded(c))
	if after < (parkSeconds-3)*time.Second || after > (parkSeconds+15)*time.Second {
		fail("the parked call came back after %.0f s, not after %d", after.Seconds(), parkSeconds)
	}
	pass("a parked caller hears music and comes back to 202 after %.0f s, audio both ways", after.Seconds())
}

// heldRate fails when a fax ran faster than the setting from before allows.
func (r *rig) heldRate(fax obj) {
	if !r.slowFax {
		return
	}
	if rate := num(fax, "rate_bps"); rate == 0 || rate > 9600 {
		fail("FINDING: the highest speed was 7200, so 9600 holds, and the fax ran at %.0f bit/s", rate)
	}
}

// faxSettings checks what became of the speed from before.
func (r *rig) faxSettings(ctx context.Context) {
	s := r.api.get(ctx, "/api/fax/settings")
	if num(s, "max_rate_bps") != 9600 {
		fail("FINDING: the highest fax speed was 7200 and is %v, not 9600", s["max_rate_bps"])
	}
	r.slowFax = true
	pass("the highest fax speed of 7200 counts as 9600")
}

// printer is a network printer at the simulator's side.
func (r *rig) printer(ctx context.Context) {
	if r.paper == nil {
		p := &ipptest.Printer{Formats: []string{ipp.FormatPDF, ipp.FormatPWG}, Ready: []string{ipp.A4.Name}, State: 3, UpTime: 100_000,
			Finish: true, Lose: map[uint16]bool{}, Refuse: map[uint16]uint16{}}
		// 631 is the only port the server takes for a printer on its own
		// machine, which the proof's address is there (proof/run.sh opens it)
		srv := &http.Server{Addr: r.m.phoneIP + ":631", Handler: p, ReadHeaderTimeout: 10 * time.Second}
		failed := make(chan error, 1)
		go func() { failed <- srv.ListenAndServe() }()
		select {
		case err := <-failed:
			fail("the printer does not start: %v", err)
		case <-time.After(300 * time.Millisecond):
		}
		r.paper = p
	}
	if len(r.api.items(ctx, "/api/fax/printers")) == 0 {
		id := str(r.api.do(ctx, "POST", "/api/fax/printers", obj{"name": "Front office", "address": "ipp://" + r.m.phoneIP + ":631/ipp/print"}), "id")
		r.api.do(ctx, "PATCH", "/api/fax/boxes/"+r.faxBox, obj{"printer_id": id})
	}
}

// printed waits until the received fax is on paper, once.
func (r *rig) printed(ctx context.Context, id string, before int) {
	var state string
	poll(ctx, time.Minute, func() string { return "the received fax is not printed: " + state }, func() bool {
		state = str(r.api.get(ctx, "/api/faxes/"+id), "print", "state")
		return state == "printed"
	})
	if n := r.paper.Count() - before; n != 1 {
		fail("FINDING: the received fax came out %d times", n)
	}
	pass("the received fax came out on the network printer, once")
}

// phonesBack is #3149 against a real Asterisk: two phones on TCP, one of
// which does not come back after a restart. Admin Home counts it, also after
// a restart of server and Asterisk together, names it after five minutes and
// is quiet once it is back.
func (r *rig) phonesBack(ctx context.Context) {
	step("phones that are not back after a restart of Asterisk")
	_, carl := r.phone(ctx, "203", "Carl", "", 1750, phonefarm.TCP, false)
	_, dora := r.phone(ctx, "204", "Dora", "", 2050, phonefarm.TCP, true)
	// The server learns of a sign-in a moment later, and remembers it from then
	pause(ctx, 5*time.Second)
	notice := func() obj {
		list, _ := r.api.get(ctx, "/api/console/home")["attention"].([]any)
		for _, x := range list {
			if m, ok := x.(obj); ok && str(m, "kind") == "phones_not_back" {
				return m
			}
		}
		return nil
	}
	if n := notice(); n != nil {
		fail("FINDING: Admin Home misses phones before any restart: %v", n)
	}
	// alone waits until only Dora is missing; Carl's phone renews its sign-in
	// by itself, as a desk phone does
	alone := func(start time.Time) {
		var n obj
		poll(ctx, 3*time.Minute, func() string {
			return fmt.Sprintf("FINDING: Admin Home does not come to one missing phone: %v\n%s", n, tail(carl.Log(), 30))
		}, func() bool { n = notice(); return str(n, "count") == "1" })
		took := time.Since(start)
		say("  one phone is missing %.0f s after the restart, late %s", took.Seconds(), str(n, "details", "late"))
		// 90 seconds of registration, and the time Asterisk was away
		if took > 110*time.Second {
			fail("FINDING: a phone on TCP came back only %.0f s after the restart", took.Seconds())
		}
	}
	r.api.stepUp(ctx)
	start := time.Now()
	r.api.do(ctx, "POST", "/api/pbx/restart", obj{"when": "now"})
	pause(ctx, 5*time.Second)
	r.waitUp(ctx, "")
	r.ringsAtOnce(ctx, true)
	alone(start)
	pass("after a restart of Asterisk Admin Home counts the phone that is not back, and not those that are")

	step("server and Asterisk start again together, as with an update")
	start = time.Now()
	if r.m.kind == "native" {
		r.m.run(ctx, "systemctl restart neopbx-server neopbx-asterisk")
	} else {
		r.m.run(ctx, "docker restart neopbx-server neopbx-asterisk")
	}
	r.waitUp(ctx, "")
	r.api.signIn(ctx)
	alone(start)
	var n obj
	poll(ctx, 7*time.Minute, func() string {
		return fmt.Sprintf("FINDING: Admin Home does not name the phone after five minutes: %v", n)
	}, func() bool {
		pause(ctx, 3*time.Second)
		n = notice()
		return str(n, "details", "late") == "true"
	})
	if names := str(n, "details", "names"); names != "204 Dora" || str(n, "count") != "1" {
		fail("FINDING: Admin Home names %q, count %s", names, str(n, "count"))
	}
	r.m.shot(ctx, r.api, "phones-not-back")
	pass("%.0f s after the restart Admin Home names 204 Dora", time.Since(start).Seconds())
	r.register(ctx, dora, "Dora")
	poll(ctx, time.Minute, func() string { return fmt.Sprintf("FINDING: the phone is back and the notice stays: %v", notice()) }, func() bool { return notice() == nil })
	pass("the phone signs in again and the notice is gone")
}

// quiet fails on notices of Admin Home that nothing here asks for.
func (r *rig) quiet(kinds map[string]bool, proving bool) {
	var wrong []string
	for k := range kinds {
		wrong = append(wrong, k)
	}
	if slices.Sort(wrong); len(wrong) > 0 {
		r.fault(proving, "Admin Home names %s on an install that lacks nothing", strings.Join(wrong, ", "))
	}
}
