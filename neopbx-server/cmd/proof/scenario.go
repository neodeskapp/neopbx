package main

import (
	"context"
	"encoding/binary"
	"fmt"
	"maps"
	"math"
	"net/url"
	"slices"
	"strings"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calls/sandbox"
	"github.com/neodeskapp/neopbx/neopbx-server/carriersim"
	"github.com/neodeskapp/neopbx/neopbx-server/fax/document"
	"github.com/neodeskapp/neopbx/neopbx-server/ipp/ipptest"
	"github.com/neodeskapp/neopbx/neopbx-server/phonefarm"
)

const (
	aliceTone    = 1550.0
	bobTone      = 2200.0
	greetingTone = 1900.0
	outsideTone  = 2500.0
)

// rig is one server under proof with its phones and its provider, the
// carrier simulator. Simulator and phones live as long as the program, so
// they go through every update as a customer's do.
type rig struct {
	m          *machine
	api        *api
	sim        *carriersim.Sim
	alice, bob *phonefarm.Phone
	trunk, box string // the line, Bob's mailbox
	faxBox     string
	noWayBack  bool
	postgres   bool
	halfway    bool // after a native console update, before update --download
	vmRun      *vm // the VM of vm.go
	desk       *deskPhone
	refusals   bool
	unheard    int      // silent greetings (restore.go)
	links      []string // the folders that are links (links.go)
	bobExt     string
	seededAt   time.Time
	token      string // an API token from before the update
	printing   bool   // received faxes go to the printer now
	slowFax    bool   // the highest speed from before holds now
	paper      *ipptest.Printer

	fridaPassword string
	to            string            // the release under proof as the matrix names it
	proving       string            // the version it says
	kept          map[string]string // what was there before the update: name to sum
}

// setUp makes what a small office has, through the API: two extensions with
// a phone each and, with a line, the line, its numbers, the outbound rule
// and the emergency route.
func (r *rig) setUp(ctx context.Context, withLine bool) {
	step("set up: two extensions with a phone each")
	r.api.signIn(ctx)
	me := str(r.api.get(ctx, "/api/auth/state"), "user", "id")
	if me == "" {
		for _, u := range r.api.items(ctx, "/api/users") {
			if str(u, "username") == "owner" {
				me = str(u, "id")
			}
		}
	}
	var aliceExt, bobExt string
	aliceExt, r.alice = r.extension(ctx, "201", "Alice", me, aliceTone)
	bobExt, r.bob = r.extension(ctx, "202", "Bob", "", bobTone)
	_, r.bobExt = aliceExt, bobExt
	pass("extensions 201 and 202, both phones are registered")
	if !withLine {
		return
	}

	step("set up: a line to the simulated provider")
	did := carriersim.RegistrationDID
	r.trunk = str(r.api.do(ctx, "POST", "/api/trunks", obj{
		"name": "Simulated provider", "template_id": "generic", "transport": "udp",
		"enabled": true, "inbound": true, "outbound": true,
		"password": r.sim.RegistrationPassword(),
		"settings": obj{"mode": "register", "host": r.sim.IP(), "port": 5060, "username": carriersim.RegistrationUser,
			"from_user": carriersim.RegistrationUser, "caller_id_mode": "pai", "number_format": "e164",
			"codecs": []string{"alaw", "ulaw"}, "t38": true},
	}), "id")
	for _, b := range r.api.items(ctx, "/api/fax/boxes") {
		if str(b, "kind") == "user" {
			r.faxBox = str(b, "id")
		}
	}
	if r.faxBox == "" {
		fail("the owner has no fax box although 201 is theirs")
	}
	r.api.do(ctx, "POST", "/api/dids", obj{"number": did(0), "trunk_id": r.trunk, "destination": obj{"kind": "extension", "id": bobExt}})
	r.api.do(ctx, "POST", "/api/dids", obj{"number": did(1), "trunk_id": r.trunk, "destination": obj{"kind": "fax", "id": r.faxBox}})
	r.api.do(ctx, "PATCH", "/api/trunks/"+r.trunk, obj{"main_number": did(0)})
	r.api.do(ctx, "POST", "/api/outbound-rules", obj{"name": "All calls", "trunk_ids": []string{r.trunk}})
	r.api.do(ctx, "PUT", "/api/emergency", obj{"trunk_id": r.trunk, "caller_id": did(0)})
	r.api.do(ctx, "POST", "/api/recording-rules", obj{"name": "Calls inside", "applies_to": "server", "direction": "internal", "mode": "always"})
	r.waitLine(ctx)
	pass("the line is registered at the simulator, with two numbers, an outbound rule and the emergency route")
}

func (r *rig) extension(ctx context.Context, number, name, account string, tone float64) (string, *phonefarm.Phone) {
	return r.phone(ctx, number, name, account, tone, phonefarm.UDP, false)
}

func (r *rig) phone(ctx context.Context, number, name, account string, tone float64, over phonefarm.Transport, once bool) (string, *phonefarm.Phone) {
	in := obj{"number": number, "name": name}
	if account != "" {
		in["account_id"] = account
	}
	ext := str(r.api.do(ctx, "POST", "/api/extensions", in), "id")
	dev := str(r.api.do(ctx, "POST", "/api/devices", obj{"extension_id": ext, "name": name + "'s desk", "kind": "desk_phone", "transport": string(over)}), "id")
	sip := r.api.do(ctx, "POST", "/api/devices/"+dev+"/password/reveal", obj{})
	hide(str(sip, "sip_password"))
	p, err := phonefarm.NewPhone(phonefarm.Config{User: str(sip, "sip_username"), Password: str(sip, "sip_password"),
		DisplayName: name, Registrar: r.m.ip + ":5060", IP: r.m.phoneIP, Transport: over, Tone: tone, NoRefresh: once})
	must(err)
	r.register(ctx, p, name)
	return ext, p
}

// register signs a phone in. The server writes a new device a moment after
// it is made, and Asterisk may just have started.
func (r *rig) register(ctx context.Context, p *phonefarm.Phone, name string) {
	var last error
	poll(ctx, 90*time.Second, func() string { return fmt.Sprintf("%s's phone does not register: %v", name, last) }, func() bool {
		c, cancel := context.WithTimeout(ctx, 10*time.Second)
		defer cancel()
		last = p.Register(c)
		return last == nil
	})
}

func (r *rig) waitLine(ctx context.Context) {
	start, said := time.Now(), false
	var s obj
	poll(ctx, 2*time.Minute, func() string { return fmt.Sprintf("the line does not register: %v", s) }, func() bool {
		s = r.api.get(ctx, "/api/trunks/"+r.trunk+"/status")
		if str(s, "registered") == "true" {
			return true
		}
		if str(s, "state") == "up" && !said {
			said = true
			say("NOTE the line counts as up (%s) and registered is %q", str(s, "reason"), str(s, "registered"))
		}
		return false
	})
	say("  the line is registered after %.0f s: state %s, reason %s, since %s", time.Since(start).Seconds(), str(s, "state"), str(s, "reason"), str(s, "since"))
}

// seed makes the data an update must keep: a recorded call, a greeting, a
// voicemail message, a fax each way and a backup.
func (r *rig) seed(ctx context.Context) {
	step("data: a recorded call, a greeting, a voicemail message, a fax each way, a backup")
	r.callInside(ctx)
	var rec obj
	poll(ctx, time.Minute, func() string {
		return "the call has no finished recording: " + str(rec, "state") + " " + str(rec, "error")
	}, func() bool {
		for _, x := range r.api.items(ctx, "/api/recordings") {
			rec = x
			return str(x, "state") == "ready"
		}
		return false
	})
	audio := r.api.file(ctx, "/api/recordings/"+str(rec, "id")+"/audio")
	hearsWAV("the recording", audio, aliceTone, bobTone)
	pass("the recording holds both sides")

	for _, b := range r.api.items(ctx, "/api/voicemail/boxes") {
		if str(b, "number") == "202" {
			r.box = str(b, "id")
		}
	}
	if r.box == "" {
		fail("202 has no voicemail box")
	}
	r.api.form(ctx, "PUT", "/api/voicemail/boxes/"+r.box+"/greetings/unavailable", nil, "greeting.wav",
		sandbox.ToneWAV([]float64{greetingTone}, 4*time.Second))
	r.voicemail(ctx)

	r.faxOut(ctx, false)
	r.faxIn(ctx, false)
	r.seedAccess(ctx)
	r.addDesk(ctx)

	before := len(r.api.items(ctx, "/api/backups"))
	r.api.do(ctx, "POST", "/api/backups", obj{"name": "Before the proof"})
	poll(ctx, 2*time.Minute, func() string { return "the backup did not finish" }, func() bool {
		return len(r.api.items(ctx, "/api/backups")) > before
	})
	pass("a backup")
	r.seededAt = time.Now().Add(-time.Second)
	r.kept = r.inventory(ctx)
	say("  kept for the comparison: %s", strings.Join(slices.Sorted(maps.Keys(r.kept)), ", "))
}

// voicemail leaves Bob a message and checks that the caller hears the
// uploaded greeting first and that the message holds what they said.
func (r *rig) voicemail(ctx context.Context) {
	had := len(r.api.items(ctx, "/api/voicemail/boxes/"+r.box+"/messages"))
	c, cancel := context.WithTimeout(ctx, time.Minute)
	defer cancel()
	out, err := r.alice.Dial(c, "*4202")
	must(err)
	out.Mute(true)
	must(out.WaitAnswered(c))
	must(out.Hears(c, greetingTone))
	// The greeting is four seconds long and the tone follows it; after that
	// Asterisk only listens and sends nothing
	pause(ctx, 6*time.Second)
	out.Mute(false)
	pause(ctx, 6*time.Second)
	must(out.Hangup(c))
	var msg obj
	poll(ctx, time.Minute, func() string { return "no voicemail message arrived" }, func() bool {
		list := r.api.items(ctx, "/api/voicemail/boxes/"+r.box+"/messages")
		for _, m := range list {
			if msg == nil || str(m, "received_at") > str(msg, "received_at") {
				msg = m
			}
		}
		return len(list) > had
	})
	hearsWAV("the message", r.api.file(ctx, "/api/voicemail/messages/"+str(msg, "id")+"/audio"), aliceTone)
	pass("the caller heard the uploaded greeting and the message holds what they said")
}

// inventory reads everything back through the API, files included, and sums
// it by name.
func (r *rig) inventory(ctx context.Context) map[string]string {
	out := map[string]string{}
	for _, x := range r.api.items(ctx, "/api/extensions") {
		out["extension "+str(x, "number")] = str(x, "name")
	}
	for _, x := range r.api.items(ctx, "/api/calls?limit=200") {
		out["call "+str(x, "id")] = str(x, "outcome") + " " + str(x, "from_number") + " " + str(x, "to_number")
	}
	for _, x := range r.api.items(ctx, "/api/recordings") {
		b := r.api.file(ctx, "/api/recordings/"+str(x, "id")+"/audio")
		hearsWAV("recording "+str(x, "id"), b, aliceTone, bobTone)
		out["recording "+str(x, "id")] = sum(b)
	}
	for _, x := range r.api.items(ctx, "/api/voicemail/boxes/"+r.box+"/messages") {
		b := r.api.file(ctx, "/api/voicemail/messages/"+str(x, "id")+"/audio")
		hearsWAV("message "+str(x, "id"), b, aliceTone)
		out["message "+str(x, "id")] = sum(b)
	}
	for _, x := range r.api.items(ctx, "/api/voicemail/boxes/"+r.box+"/greetings") {
		out["greeting "+str(x, "kind")] = sum(r.api.file(ctx, "/api/voicemail/boxes/"+r.box+"/greetings/"+str(x, "kind")+"/audio"))
	}
	for _, x := range r.api.items(ctx, "/api/faxes") {
		id := str(x, "id")
		out["fax "+str(x, "direction")+" "+id] = str(x, "status") + " " + sum(r.api.file(ctx, "/api/faxes/"+id+"/document"))
	}
	for _, x := range r.api.items(ctx, "/api/backups") {
		if str(x, "kind") == "manual" && str(x, "name") == "Before the proof" {
			out["backup "+str(x, "id")] = sum(r.api.file(ctx, "/api/backups/"+str(x, "id")+"/download"))
		}
	}
	for _, x := range r.api.items(ctx, "/api/audit-log?limit=100&to="+url.QueryEscape(r.seededAt.UTC().Format(time.RFC3339))) {
		out["audit "+str(x, "id")] = str(x, "action") + " " + str(x, "actor_name") + " " + str(x, "target_type") + " " + str(x, "target_id")
	}
	for _, x := range r.api.items(ctx, "/api/park-slots") {
		out["slot "+str(x, "number")] = str(x, "timeout_seconds")
	}
	for _, x := range r.api.items(ctx, "/api/dids") {
		out["number "+str(x, "number")] = str(x, "destination", "kind") + " " + str(x, "destination", "id")
	}
	return out
}

// stillThere compares with what was there before the update.
func (r *rig) stillThere(ctx context.Context) {
	now := r.inventory(ctx)
	var bad []string
	for _, k := range slices.Sorted(maps.Keys(r.kept)) {
		if now[k] != r.kept[k] {
			bad = append(bad, fmt.Sprintf("%s: %q before, %q now", k, r.kept[k], now[k]))
		}
	}
	if len(bad) > 0 {
		fail("not as before the update:\n  %s", strings.Join(bad, "\n  "))
	}
	pass("all %d things made before are there with the same content: the recording, the message and the greeting play", len(r.kept))
}

// calls proves the phone system: inside, out, in, 112 and a fax each way.
func (r *rig) calls(ctx context.Context, progress bool) {
	r.register(ctx, r.alice, "Alice")
	r.register(ctx, r.bob, "Bob")
	r.callInside(ctx)
	if r.sim == nil {
		return
	}
	r.waitLine(ctx)
	r.callOut(ctx)
	r.callIn(ctx)
	r.emergency(ctx)
	r.park(ctx)
	r.voicemail(ctx)
	r.faxOut(ctx, progress)
	r.faxIn(ctx, progress)
}

// ringsAtOnce calls 202 without signing the phones in again and counts how
// long calls go to voicemail instead.
func (r *rig) ringsAtOnce(ctx context.Context, proving bool) {
	start, tries := time.Now(), 0
	poll(ctx, 100*time.Second, func() string { return "202 is signed in and does not ring" }, func() bool {
		tries++
		c, cancel := context.WithTimeout(ctx, 4*time.Second)
		defer cancel()
		out, err := r.alice.Dial(c, "202")
		must(err)
		in, err := r.bob.WaitCall(c)
		if err == nil {
			_ = in.Ring(c)
		}
		h, stop := context.WithTimeout(ctx, 10*time.Second)
		defer stop()
		_ = out.Hangup(h)
		if in != nil {
			_ = in.WaitEnded(h)
		}
		return err == nil
	})
	if tries > 1 {
		r.fault(proving, "calls to 202, which is signed in, went to voicemail for %.0f s", time.Since(start).Seconds())
		return
	}
	pass("the first call right after the start rings 202")
}

func (r *rig) callInside(ctx context.Context) {
	c, cancel := context.WithTimeout(ctx, time.Minute)
	defer cancel()
	out, err := r.alice.Dial(c, "202")
	must(err)
	in, err := r.bob.WaitCall(c)
	must(err)
	must(in.Ring(c))
	must(out.WaitRinging(c))
	must(in.Answer(c))
	must(out.WaitAnswered(c))
	must(out.HearsOnly(c, bobTone))
	must(in.HearsOnly(c, aliceTone))
	pause(ctx, 4*time.Second) // long enough for a recording with both sides
	must(in.Hangup(c))
	must(out.WaitEnded(c))
	pass("201 calls 202, audio both ways")
}

func (r *rig) callOut(ctx context.Context) {
	c, cancel := context.WithTimeout(ctx, time.Minute)
	defer cancel()
	number := carriersim.ToneNumber(outsideTone)
	since := time.Now().Add(-2 * time.Second)
	out, err := r.alice.Dial(c, national(number))
	must(err)
	if err := out.WaitAnswered(c); err != nil {
		up, _ := r.sim.Registered(ctx, carriersim.RegistrationUser)
		fail("the call out: %v; the provider has the line's sign-in: %t; the server says of the line: %v", err, up, r.api.get(ctx, "/api/trunks/"+r.trunk+"/status"))
	}
	must(out.HearsOnly(c, outsideTone))
	rec, err := r.sim.WaitRecord(c, func(x carriersim.Record) bool {
		return x.Source == "pbx" && x.Answered() && x.At.After(since) && strings.HasSuffix(x.Number, number[len(number)-6:])
	})
	must(err)
	must(out.Hangup(c))
	pass("201 calls out over the line (%s), the provider saw the caller %q", rec.Trunk, rec.CallerNumber)
}

func (r *rig) callIn(ctx context.Context) {
	c, cancel := context.WithTimeout(ctx, time.Minute)
	defer cancel()
	key, err := r.sim.Call(c, carriersim.CallRequest{Trunk: carriersim.Registration, To: carriersim.RegistrationDID(0),
		From: carriersim.National(carriersim.PhoneNumber(42)), Name: "Outside Caller", PAI: true, Tone: outsideTone})
	must(err)
	in, err := r.bob.WaitCall(c)
	must(err)
	must(in.Ring(c))
	must(in.Answer(c))
	must(in.HearsOnly(c, outsideTone))
	must(r.sim.Hangup(c, key))
	must(in.WaitEnded(c))
	pass("a call in over the line rings 202, which hears the caller")
}

func (r *rig) emergency(ctx context.Context) {
	c, cancel := context.WithTimeout(ctx, time.Minute)
	defer cancel()
	since := time.Now().Add(-2 * time.Second)
	out, err := r.alice.Dial(c, "112")
	must(err)
	must(out.WaitAnswered(c))
	must(out.HearsOnly(c, carriersim.EmergencyTone))
	rec, err := r.sim.WaitRecord(c, func(x carriersim.Record) bool { return x.Emergency() && x.At.After(since) })
	must(err)
	must(out.Hangup(c))
	if !strings.HasSuffix(rec.CallerNumber, carriersim.RegistrationDID(0)[3:]) {
		fail("the control room saw the caller %q, not the emergency caller ID", rec.CallerNumber)
	}
	pass("112 reaches the simulated control room, which sees the emergency caller ID")
}

// watchFax follows a fax until it ended and collects its stages.
func (r *rig) watchFax(ctx context.Context, find func() obj, progress bool, moving string) obj {
	stages := map[string]bool{}
	var order []string
	estimate, left, fax := 0.0, 0.0, obj(nil)
	poll(ctx, 5*time.Minute, func() string {
		return fmt.Sprintf("the fax did not end: %s %s %s, stages %v", str(fax, "status"), str(fax, "error"), str(fax, "detail"), order)
	}, func() bool {
		x := find()
		if x == nil {
			return false
		}
		fax = x
		if s := str(x, "stage"); s != "" && !stages[s] {
			stages[s] = true
			order = append(order, s)
		}
		estimate = max(estimate, num(x, "page_estimate_ms"))
		left = max(left, num(x, "left_ms"))
		return slices.Contains([]string{"sent", "received", "failed", "cancelled"}, str(x, "status"))
	})
	if s := str(fax, "status"); s != "sent" && s != "received" {
		fail("the fax %s: %s %s", s, str(fax, "error"), str(fax, "detail"))
	}
	say("  stages %v, T.38 %s, %s bit/s, estimate %.0f ms, left %.0f ms", order, str(fax, "t38"), str(fax, "rate_bps"), estimate, left)
	if progress && (!stages[moving] || estimate == 0) {
		fail("the fax showed no progress: stages %v, page estimate %.0f ms", order, estimate)
	}
	return fax
}

func (r *rig) faxOut(ctx context.Context, progress bool) {
	number := carriersim.FaxNumber(0)
	since := time.Now().Add(-2 * time.Second)
	sent := r.api.form(ctx, "POST", "/api/faxes", map[string]string{"box_id": r.faxBox, "number": number}, "page.tif", faxPage())
	id := str(sent, "id")
	if id == "" {
		id = str(sent, "fax", "id")
	}
	r.watchFax(ctx, func() obj { return r.api.get(ctx, "/api/faxes/"+id) }, progress, "sending")
	c, cancel := context.WithTimeout(ctx, 30*time.Second)
	defer cancel()
	rec, err := r.sim.WaitRecord(c, func(x carriersim.Record) bool { return x.Fax != nil && x.Source == "pbx" && x.At.After(since) })
	must(err)
	if rec.Fax.Status != "SUCCESS" || rec.Fax.Pages != 1 {
		fail("the provider's fax machine got %s with %d pages: %s", rec.Fax.Status, rec.Fax.Pages, rec.Fax.Error)
	}
	r.heldRate(r.api.get(ctx, "/api/faxes/"+id))
	pass("a fax out, whole at the other machine (%s)", rec.Fax.Mode)
}

func (r *rig) faxIn(ctx context.Context, progress bool) {
	had, onPaper := map[string]bool{}, 0
	if r.printing {
		onPaper = r.paper.Count()
	}
	for _, x := range r.api.items(ctx, "/api/faxes") {
		had[str(x, "id")] = true
	}
	_, err := r.sim.SendFax(ctx, carriersim.FaxRequest{Trunk: carriersim.Registration, To: carriersim.RegistrationDID(1),
		From: carriersim.National(carriersim.PhoneNumber(43)), Pages: faxPage()})
	must(err)
	fax := r.watchFax(ctx, func() obj {
		for _, x := range r.api.items(ctx, "/api/faxes") {
			if !had[str(x, "id")] {
				return x
			}
		}
		return nil
	}, progress, "receiving")
	if num(fax, "pages") != 1 {
		fail("the received fax has %v pages", num(fax, "pages"))
	}
	r.heldRate(fax)
	pass("a fax in, one page in the box")
	if r.printing {
		r.printed(ctx, str(fax, "id"), onPaper)
	}
}

// faxPage is a page of coarse lines: some ten seconds at 14400 bit/s, enough
// to see the progress. A finely dotted page takes minutes.
func faxPage() []byte {
	p := document.NewPage(document.FaxWidth, document.A4Rows(document.FineYRes), document.FaxXRes, document.FineYRes)
	for line := range 24 {
		y := 200 + line*80
		for x := 200; x < 1500; x++ {
			for dy := range 12 {
				if (x/20+line)%3 != 0 {
					p.Set(x, y+dy)
				}
			}
		}
	}
	data, err := document.WriteTIFF([]*document.Page{p})
	must(err)
	return data
}

// hearsWAV fails unless each tone is in the file: 16 bit PCM, one or two
// channels, which is what the server serves for a browser to play.
func hearsWAV(what string, b []byte, tones ...float64) {
	if len(b) < 44 || string(b[:4]) != "RIFF" || string(b[8:12]) != "WAVE" {
		fail("%s is no WAV file (%d bytes)", what, len(b))
	}
	var rate, channels, bits int
	var data []byte
	for at := 12; at+8 <= len(b); {
		size := int(binary.LittleEndian.Uint32(b[at+4:]))
		end := min(at+8+size, len(b))
		body := b[at+8 : end]
		switch string(b[at : at+4]) {
		case "fmt ":
			channels, rate, bits = int(binary.LittleEndian.Uint16(body[2:])), int(binary.LittleEndian.Uint32(body[4:])), int(binary.LittleEndian.Uint16(body[14:]))
		case "data":
			data = body
		}
		at = end + size%2
	}
	if bits != 16 || channels == 0 || rate == 0 {
		fail("%s is a WAV file of %d bits, %d channels", what, bits, channels)
	}
	frames := len(data) / 2 / channels
	block := rate / 10
	for _, hz := range tones {
		best := 0.0
		for ch := range channels {
			for from := 0; from+block <= frames; from += block {
				var re, im, power float64
				for i := range block {
					v := float64(int16(binary.LittleEndian.Uint16(data[((from+i)*channels+ch)*2:])))
					re += v * math.Cos(2*math.Pi*hz*float64(i)/float64(rate))
					im += v * math.Sin(2*math.Pi*hz*float64(i)/float64(rate))
					power += v * v
				}
				// A quiet block holds nothing to measure
				if power/float64(block) > 100*100 {
					best = max(best, 2*(re*re+im*im)/float64(block)/power)
				}
			}
		}
		if best < 0.2 {
			fail("%s does not hold the tone of %.0f Hz (share %.2f of %d frames)", what, hz, best, frames)
		}
	}
}
