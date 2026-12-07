package console

import (
	"context"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/fake"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	intclock "github.com/neodeskapp/neopbx/neopbx-server/internal/clock"
	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
)

// A person's own devices and their live calls on them
// (docs/own-devices.md): every browser is a device of its own, the person
// lists, renames and removes the ones their clients made, sees where each
// live call is and moves it, and nobody else moves it.
func TestOwnDevicesRoutes(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		dir := t.TempDir()
		src := &controlSource{dir: dir}
		ast := fake.New(intclock.Real(), fake.Options{})
		svc, err := pbx.New(pbx.Options{ConfigDir: dir, Source: src, Control: &pbxControl{}, Link: controlLink{ast}})
		if err != nil {
			t.Fatal(err)
		}
		svc.Start(context.Background())
		t.Cleanup(svc.Stop)
		s := newServerWith(t, db, nil, func(o *Options) { o.PBX = svc })
		owner := s.setup()
		main := defaultDepartment(t, owner)
		uma := s.addUser(owner, "uma", main, "user")
		s.addUser(owner, "vic", main, "user")
		ownerID := owner.do("GET", "/api/me", nil).want(t, 200, "me").data()["id"].(string)

		ext := func(number, name, account string) string {
			body := map[string]any{"number": number, "name": name}
			if account != "" {
				body["account_id"] = account
			}
			return owner.do("POST", "/api/extensions", body).want(t, 201, "extension "+number).data()["id"].(string)
		}
		x201, x202 := ext("201", "Uma Example", uma), ext("202", "Bob Example", "")
		ext("205", "Olivia Example", ownerID)
		owner.stepUp(ownerPassword)
		desk := owner.do("POST", "/api/devices", map[string]any{"extension_id": x201, "name": "Desk phone", "kind": "desk_phone"}).
			want(t, 201, "desk phone").data()["id"].(string)
		bob := owner.do("POST", "/api/devices", map[string]any{"extension_id": x202, "name": "Bob's phone", "kind": "desk_phone"}).
			want(t, 201, "bob's phone").data()["id"].(string)

		// Two browsers of uma: two devices with their own logins (#270).
		office := s.login("uma", "uma-password", "192.0.2.181")
		office.headers["User-Agent"] = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"
		laptop := s.login("uma", "uma-password", "192.0.2.182")
		laptop.headers["User-Agent"] = "Mozilla/5.0 (X11; Linux x86_64; rv:133.0) Gecko/20100101 Firefox/133.0"
		c1 := office.do("POST", "/api/webcaller/credentials", map[string]any{"client_id": "office-browser-00001"}).want(t, 200, "office").data()
		c2 := laptop.do("POST", "/api/webcaller/credentials", map[string]any{"client_id": "laptop-browser-00002"}).want(t, 200, "laptop").data()
		if c1["device_id"] == c2["device_id"] || c1["password"] == c2["password"] ||
			c1["device_name"] != "Chrome on Windows" || c2["device_name"] != "Firefox on Linux" || c1["client_kind"] != "web" {
			t.Fatalf("two browsers: %v and %v", c1, c2)
		}
		if a := office.do("POST", "/api/webcaller/credentials", map[string]any{"client_id": "short"}); a.status != 400 || a.code() != "client_invalid" {
			t.Errorf("a client id that is too short: %d %s", a.status, a.raw)
		}
		web1, web2 := c1["device_id"].(string), c2["device_id"].(string)

		list := office.do("GET", "/api/me/devices", nil).want(t, 200, "list").items()
		if len(list) != 3 {
			t.Fatalf("devices %v", list)
		}
		if d := list[0].(map[string]any); d["id"] != desk || d["own"] != false || d["kind"] != "desk_phone" {
			t.Errorf("desk phone %v", d)
		}
		if d := list[1].(map[string]any); d["id"] != web1 || d["own"] != true || d["client_kind"] != "web" || d["last_seen_at"] == nil {
			t.Errorf("office browser %v", d)
		}
		vic := s.login("vic", "vic-password", "192.0.2.183")
		if a := vic.do("GET", "/api/me/devices", nil); a.status != 409 || a.code() != "no_extension" {
			t.Errorf("devices without an extension: %d %s", a.status, a.raw)
		}

		// Renaming: own devices only.
		if d := office.do("PATCH", "/api/me/devices/"+web1, map[string]any{"name": "Office PC"}).want(t, 200, "rename").data(); d["name"] != "Office PC" {
			t.Errorf("renamed %v", d)
		}
		if a := office.do("PATCH", "/api/me/devices/"+desk, map[string]any{"name": "Mine"}); a.status != 409 || a.code() != "device_not_own" {
			t.Errorf("renaming the desk phone: %d %s", a.status, a.raw)
		}
		if a := vic.do("PATCH", "/api/me/devices/"+web1, map[string]any{"name": "Taken"}); a.status != 404 {
			t.Errorf("someone else renaming it: %d %s", a.status, a.raw)
		}

		// The engine knows the devices.
		src.mu.Lock()
		src.users = []engine.Extension{{ID: x201, Number: "201", Name: "Uma Example", DepartmentID: main}, {ID: x202, Number: "202", Name: "Bob Example", DepartmentID: main}}
		src.devices = []engine.Device{{ID: desk, ExtensionID: x201}, {ID: web1, ExtensionID: x201}, {ID: web2, ExtensionID: x201}, {ID: bob, ExtensionID: x202}}
		src.mu.Unlock()
		if _, err := svc.Apply(context.Background()); err != nil {
			t.Fatal(err)
		}
		phones := map[string]*fake.Phone{}
		for _, id := range []string{desk, web1, web2} {
			phones[id] = ast.AddPhone("dev-"+id, asterisk.Party{Name: "Uma Example", Number: "201"}, fake.Behaviour{})
		}
		b1 := ast.AddPhone("dev-"+bob, asterisk.Party{Name: "Bob Example", Number: "202"}, fake.Behaviour{})

		b1.Dial("201")
		waitFor(t, func() bool { return phones[desk].Ringing() && phones[web1].Ringing() && phones[web2].Ringing() })
		ringing := office.do("GET", "/api/me/calls", nil).want(t, 200, "own calls").items()
		if len(ringing) != 1 || len(ringing[0].(map[string]any)["ringing_device_ids"].([]any)) != 3 {
			t.Fatalf("ringing %v", ringing)
		}
		phones[desk].Answer()
		var call map[string]any
		waitFor(t, func() bool {
			items := office.do("GET", "/api/me/calls", nil).want(t, 200, "own calls").items()
			if len(items) == 1 && items[0].(map[string]any)["device_id"] == desk {
				call = items[0].(map[string]any)
				return true
			}
			return false
		})
		if call["device_name"] != "Desk phone" || call["movable"] != true || call["state"] != "talking" ||
			call["remote"].(map[string]any)["extension"] != "202" || call["move"] != nil {
			t.Fatalf("own call %v", call)
		}
		id := call["id"].(string)

		// Nobody else moves it: not an admin with an extension of their own,
		// not someone without one.
		if a := owner.do("POST", "/api/me/calls/"+id+"/move", map[string]any{"device_id": web1}); a.status != 404 {
			t.Errorf("the owner moving uma's call: %d %s", a.status, a.raw)
		}
		if a := vic.do("POST", "/api/me/calls/"+id+"/move", map[string]any{"device_id": web1}); a.status != 409 || a.code() != "no_extension" {
			t.Errorf("vic moving it: %d %s", a.status, a.raw)
		}
		for _, c := range []struct {
			body map[string]any
			code string
		}{
			{map[string]any{}, "move_target_missing"},
			{map[string]any{"to": "mobile"}, "no_mobile"},
			{map[string]any{"device_id": desk}, "same_device"},
			{map[string]any{"device_id": bob}, "device_not_found"},
		} {
			if a := office.do("POST", "/api/me/calls/"+id+"/move", c.body); a.code() != c.code {
				t.Errorf("move %v: %d %s, want %s", c.body, a.status, a.raw, c.code)
			}
		}

		// Take it in the office browser: only it rings, with the mark.
		m := office.do("POST", "/api/me/calls/"+id+"/take", map[string]any{"device_id": web1}).want(t, 200, "take").data()
		if m["state"] != "ringing" || m["take"] != true || m["from_device_id"] != desk || m["to_device_id"] != web1 {
			t.Fatalf("take %v", m)
		}
		waitFor(t, func() bool { return phones[web1].Ringing() })
		if phones[web2].Ringing() {
			t.Error("the laptop rings for a take in the office")
		}
		if got := phones[web1].Variables()["PJSIP_HEADER(add,"+engine.TakeHeader+")"]; got != id {
			t.Errorf("take mark %q", got)
		}
		if a := office.do("POST", "/api/me/calls/"+id+"/move", map[string]any{"device_id": web2}); a.code() != "move_in_progress" {
			t.Errorf("a second move at once: %d %s", a.status, a.raw)
		}
		phones[web1].Answer()
		waitFor(t, func() bool {
			items := office.do("GET", "/api/me/calls", nil).want(t, 200, "own calls").items()
			return len(items) == 1 && items[0].(map[string]any)["device_id"] == web1
		})
		waitFor(t, func() bool { return phones[desk].Calls() == 0 && b1.TalksTo(phones[web1]) })

		// The audit log has the take.
		entries := owner.do("GET", "/api/audit-log?action=call.take_started", nil).want(t, 200, "audit").items()
		if len(entries) != 1 {
			t.Errorf("audit %v", entries)
		}

		// Removing the laptop ends it; the desk phone stays the admin's.
		laptop.do("DELETE", "/api/me/devices/"+web2, nil).want(t, 200, "remove")
		if a := laptop.do("DELETE", "/api/me/devices/"+desk, nil); a.status != 409 || a.code() != "device_not_own" {
			t.Errorf("removing the desk phone: %d %s", a.status, a.raw)
		}
		if n := len(office.do("GET", "/api/me/devices", nil).want(t, 200, "list").items()); n != 2 {
			t.Errorf("%d devices after the removal", n)
		}
		admin := owner.do("GET", "/api/devices?extension_id="+x201, nil).want(t, 200, "admin list").items()
		for _, it := range admin {
			d := it.(map[string]any)
			if d["id"] == web1 && (d["client_kind"] != "web" || d["last_seen_at"] == nil || d["name"] != "Office PC") {
				t.Errorf("the admin's view of the browser %v", d)
			}
		}
		b1.HangUp()
		waitFor(t, func() bool { return len(office.do("GET", "/api/me/calls", nil).want(t, 200, "own calls").items()) == 0 })

		// An admin signed in as uma changes none of her devices or calls.
		owner.do("POST", "/api/impersonation/start", map[string]any{"user_id": uma, "reason": "Ticket 42"}).want(t, 200, "sign in as")
		owner.headers["X-NeoPBX-Viewing-As"] = "1"
		for _, c := range []struct{ method, path string }{
			{"PATCH", "/api/me/devices/" + web1}, {"DELETE", "/api/me/devices/" + web1},
			{"POST", "/api/me/calls/" + id + "/move"}, {"POST", "/api/me/calls/" + id + "/take"},
			{"POST", "/api/me/calls/" + id + "/answer"},
		} {
			if a := owner.do(c.method, c.path, map[string]any{"name": "Taken", "device_id": web1}); a.status != 403 || a.code() != "not_while_impersonating" {
				t.Errorf("%s %s while signed in as uma: %d %s", c.method, c.path, a.status, a.raw)
			}
		}
		owner.do("POST", "/api/impersonation/stop", nil).want(t, 200, "stop")
		delete(owner.headers, "X-NeoPBX-Viewing-As")

		// Exact pending call pickup (#654): two calls ring Uma at once and her
		// waking app device takes the second call specifically via POST /api/me/calls/{id}/answer.
		x203 := ext("203", "Carol Example", "")
		owner.stepUp(ownerPassword)
		carolDev := owner.do("POST", "/api/devices", map[string]any{"extension_id": x203, "name": "Carol's phone", "kind": "desk_phone"}).
			want(t, 201, "carol's phone").data()["id"].(string)
		appCred := office.do("POST", "/api/webcaller/credentials", map[string]any{
			"client_id": "mobile-app-0000001", "client_kind": "mobile", "client_name": "Pixel 8",
		}).want(t, 200, "app creds").data()
		app1 := appCred["device_id"].(string)
		src.mu.Lock()
		src.users = append(src.users, engine.Extension{ID: x203, Number: "203", Name: "Carol Example", DepartmentID: main})
		src.devices = append(src.devices,
			engine.Device{ID: carolDev, ExtensionID: x203},
			engine.Device{ID: app1, ExtensionID: x201},
		)
		src.mu.Unlock()
		if _, err := svc.Apply(context.Background()); err != nil {
			t.Fatal(err)
		}
		c1Phone := ast.AddPhone("dev-"+carolDev, asterisk.Party{Name: "Carol Example", Number: "203"}, fake.Behaviour{})
		appPhone := ast.AddPhone("dev-"+app1, asterisk.Party{Name: "Uma Example", Number: "201"}, fake.Behaviour{})
		appPhone.SetOnline(false)

		// Bob dials Uma first, then Carol dials Uma second.
		b1.Dial("201")
		waitFor(t, func() bool {
			return len(office.do("GET", "/api/me/calls", nil).want(t, 200, "first ringing").items()) == 1
		})
		firstCallID := office.do("GET", "/api/me/calls", nil).want(t, 200, "first call").items()[0].(map[string]any)["id"].(string)

		c1Phone.Dial("201")
		var secondCallID string
		waitFor(t, func() bool {
			items := office.do("GET", "/api/me/calls", nil).want(t, 200, "two ringing").items()
			if len(items) == 2 {
				secondCallID = items[1].(map[string]any)["id"].(string)
				return true
			}
			return false
		})

		// Validation & authorization checks.
		if a := office.do("POST", "/api/me/calls/"+secondCallID+"/answer", map[string]any{}); a.status != 400 || a.code() != "move_target_missing" {
			t.Errorf("missing device_id: %d %s", a.status, a.raw)
		}
		if a := owner.do("POST", "/api/me/calls/"+secondCallID+"/answer", map[string]any{"device_id": app1}); a.status != 404 {
			t.Errorf("another account using uma's device: %d %s", a.status, a.raw)
		}
		if a := vic.do("POST", "/api/me/calls/"+secondCallID+"/answer", map[string]any{"device_id": app1}); a.status != 409 || a.code() != "no_extension" {
			t.Errorf("account without extension: %d %s", a.status, a.raw)
		}

		// App comes online and answers the second call specifically.
		appPhone.SetOnline(true)
		ans := office.do("POST", "/api/me/calls/"+secondCallID+"/answer", map[string]any{"device_id": app1}).want(t, 200, "answer pending").data()
		if ans["call_id"] != secondCallID || ans["device_id"] != app1 || ans["state"] != "ringing" {
			t.Fatalf("answer pending response: %v", ans)
		}
		waitFor(t, func() bool { return appPhone.Ringing() })
		if got := appPhone.Variables()["PJSIP_HEADER(add,"+engine.TakeHeader+")"]; got != secondCallID {
			t.Fatalf("take header on pending answer = %q, want %q", got, secondCallID)
		}
		appPhone.Answer()
		waitFor(t, func() bool { return c1Phone.TalksTo(appPhone) && appPhone.TalksTo(c1Phone) })
		if b1.TalksTo(appPhone) {
			t.Fatal("app picked up first call instead of second")
		}
		if a := office.do("POST", "/api/me/calls/"+secondCallID+"/answer", map[string]any{"device_id": app1}); a.status != 409 || a.code() != "call_not_ringing" {
			t.Errorf("answering already answered call: %d %s", a.status, a.raw)
		}
		// Audit log recorded the answer.
		if entries := owner.do("GET", "/api/audit-log?action=call.answer_started", nil).want(t, 200, "audit answer").items(); len(entries) != 1 {
			t.Errorf("call.answer_started audit entries: %v", entries)
		}
		// First call is still ringing and stops cleanly on hangup.
		items := office.do("GET", "/api/me/calls", nil).want(t, 200, "calls after second answered").items()
		foundFirstRinging := false
		for _, raw := range items {
			it := raw.(map[string]any)
			if it["id"] == firstCallID && it["state"] == "ringing" {
				foundFirstRinging = true
			}
		}
		if !foundFirstRinging {
			t.Fatalf("first call %s did not stay ringing: %v", firstCallID, items)
		}
		b1.HangUp()
		appPhone.HangUp()
		waitFor(t, func() bool { return len(office.do("GET", "/api/me/calls", nil).want(t, 200, "clean").items()) == 0 })
	})
}
