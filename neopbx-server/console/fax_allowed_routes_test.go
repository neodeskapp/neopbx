package console

import (
	"fmt"
	"sort"
	"strings"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// A box's `allowed` says what the request may do with the box and its
// faxes, and the routes agree with it: for every role of two departments
// and every box it sees, each action is tried against its route, and the
// route lets it through exactly when `allowed` says so. Decision P107
// shows in it: fax.edit on a colleague's own box manages it and retries
// and cancels its faxes but sends from none, a front desk with fax.view and
// fax.send does not see that box, a person without an extension reads
// their box and sends nothing, a token follows the send rule, and an admin
// signed in as a person forwards nothing; with forwarding off on the
// server, nobody does.
func TestAFaxBoxSaysWhatTheRoutesAllow(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, map[string]string{"NEOPBX_MEDIA_DIR": t.TempDir(), "NEOPBX_ASTERISK_SPOOL_DIR": t.TempDir()})
		w := newFaxWorld(t, s)
		owner := w.owner

		// Sales: a manager (fax.edit), a front desk (fax.view and fax.send),
		// and Paul, who reads his own box but lost his extension
		s.addUser(owner, "mia", w.sales, "manager")
		rita := s.addUser(owner, "rita", w.sales, "receptionist")
		paul := s.addUser(owner, "paul", w.sales, "user")
		owner.do("POST", "/api/extensions", map[string]any{"number": "403", "name": "Rita", "account_id": rita, "department_id": w.sales}).want(t, 201, "rita's extension")
		paulExt := owner.do("POST", "/api/extensions", map[string]any{"number": "404", "name": "Paul", "account_id": paul, "department_id": w.sales}).want(t, 201, "paul's extension").data()["id"].(string)
		owner.do("GET", "/api/fax/boxes", nil).want(t, 200, "make the boxes")
		owner.do("DELETE", "/api/extensions/"+paulExt, nil).want(t, 200, "paul without an extension")

		clients := map[string]*client{
			"owner": owner,
			"ben":   w.ben,
			"tina":  w.tina,
			"vera":  w.vera,
			"mia":   s.login("mia", "mia-password", "192.0.2.231"),
			"rita":  s.login("rita", "rita-password", "192.0.2.232"),
			"paul":  s.login("paul", "paul-password", "192.0.2.233"),
			// A token of vera's that only reads, and one of the owner's that only sends
			"vera-token":  w.token(t, w.vera, "192.0.2.234", map[string]any{"name": "reader", "permissions": []string{"fax.view"}}),
			"owner-token": w.token(t, owner, "192.0.2.235", map[string]any{"name": "sender", "permissions": []string{"fax.send"}}),
			// Read-only tokens: the server refuses every write of theirs
			// before a route runs, whatever they hold
			"owner-look":      w.token(t, owner, "192.0.2.238", map[string]any{"name": "look", "read_only": true, "permissions": []string{"fax.view", "fax.send", "fax.edit"}}),
			"owner-read-only": w.token(t, owner, "192.0.2.239", map[string]any{"name": "look all", "read_only": true, "full": true}),
		}
		// An admin signed in as tina
		as := s.login("olivia", ownerPassword, "192.0.2.236")
		as.stepUp(ownerPassword)
		as.do("POST", "/api/impersonation/start", map[string]string{"user_id": w.tinaID, "reason": "help with a fax"}).want(t, 200, "sign in as tina")
		clients["as-tina"] = as

		// Every box gets a fax in, a fax sent (retry and cancel find it not
		// retryable, once the rule let them through) and one being sent
		// (delete finds it in use)
		boxes := owner.do("GET", "/api/fax/boxes?limit=500", nil).want(t, 200, "every box").items()
		type probe struct{ in, out, busy string }
		probes := map[string]probe{}
		now := store.TimeValue(time.Now())
		for _, it := range boxes {
			b := it.(map[string]any)
			id := b["id"].(string)
			add := func(direction, status string) string {
				fx, err := db.Insert(t.Context(), `INSERT INTO faxes (box_id, department_id, direction, status, remote_number, created_at)
					SELECT id, department_id, ?, ?, '03023125950', ? FROM fax_boxes WHERE id = ?`, direction, status, now, id)
				if err != nil {
					t.Fatal(err)
				}
				return fmt.Sprint(fx)
			}
			probes[id] = probe{in: add("in", "received"), out: add("out", "sent"), busy: add("out", "sending")}
		}

		// What a route answered: let through (true), refused (false)
		through := func(a answer) bool {
			if a.status == 403 || a.status == 404 {
				return false
			}
			// Sending needs an extension of one's own as well
			return a.code() != "fax_no_extension"
		}
		var report []string
		for name, c := range clients {
			seen := map[string]bool{}
			for _, it := range c.do("GET", "/api/fax/boxes?limit=500", nil).want(t, 200, name+"'s boxes").items() {
				b := it.(map[string]any)
				id := b["id"].(string)
				seen[id] = true
				allowed, ok := b["allowed"].(map[string]any)
				if !ok {
					t.Fatalf("%s: box %s answers no allowed: %v", name, id, b)
				}
				p := probes[id]
				got := map[string]bool{
					"read": through(c.do("GET", "/api/fax/boxes/"+id, nil)),
					// The Sales box's internal number: past the extension's check, and no fax goes out without a file
					"send":    through(c.faxForm("/api/faxes", map[string]string{"box_id": id, "number": "888"})),
					"retry":   through(c.do("POST", "/api/faxes/"+p.out+"/retry", nil)),
					"cancel":  through(c.do("POST", "/api/faxes/"+p.out+"/cancel", nil)),
					"delete":  through(c.do("DELETE", "/api/faxes/"+p.busy, nil)),
					"unread":  through(c.do("POST", "/api/faxes/"+p.in+"/unread", nil)),
					"forward": through(c.do("POST", "/api/faxes/"+p.in+"/forward", map[string]any{"to": []string{}})),
					"edit":    through(c.do("PATCH", "/api/fax/boxes/"+id, map[string]any{})),
				}
				for action, route := range got {
					if allowed[action] != route {
						t.Errorf("%s on %s (%s): allowed says %v, the route %v", name, b["name"], id, allowed[action], route)
					}
				}
				var yes []string
				for _, a := range []string{"read", "send", "retry", "cancel", "delete", "unread", "forward", "edit"} {
					if allowed[a] == true {
						yes = append(yes, a)
					}
				}
				report = append(report, fmt.Sprintf("%s %s: %s", name, b["name"], strings.Join(yes, " ")))
			}
			// It adds no knowledge: a box not listed answers 404
			for id := range probes {
				if !seen[id] {
					if a := c.do("GET", "/api/fax/boxes/"+id, nil); a.status != 404 {
						t.Errorf("%s reads box %s it does not see: %d", name, id, a.status)
					}
				}
			}
		}
		sort.Strings(report)
		got := strings.Join(report, "\n") + "\n"

		// Decision P107, in words
		want := []string{
			// fax.edit on a colleague's own box: manage, retry, cancel, delete; no send
			"mia tina: read retry cancel delete unread forward edit",
			// A person without an extension reads their box and sends nothing
			"paul paul: read retry cancel delete unread forward",
			// A front desk sends from the department box
			"rita Sales fax: read send retry cancel delete unread forward",
			// A token that only reads may only read
			"vera-token Sales fax: read unread",
			// A read-only token reads, whatever it holds
			"owner-look Sales fax: read\n",
			"owner-read-only Sales fax: read\n",
			// Signed in as tina: what tina may do, but forwarding
			"as-tina tina: read send retry cancel delete unread",
		}
		for _, line := range want {
			if !strings.Contains(got, line) {
				t.Errorf("want %q in\n%s", line, got)
			}
		}
		// The front desk does not see a colleague's own box
		for _, line := range report {
			if strings.HasPrefix(line, "rita tina:") || strings.HasPrefix(line, "rita paul:") {
				t.Errorf("the front desk sees a person's own box: %s", line)
			}
		}

		// With forwarding off on the server, no box offers it and no route lets it through
		owner.do("PATCH", "/api/fax/settings", map[string]any{"forward": "off"}).want(t, 200, "forwarding off")
		for name, c := range clients {
			for _, it := range c.do("GET", "/api/fax/boxes?limit=500", nil).want(t, 200, name+"'s boxes").items() {
				b := it.(map[string]any)
				id := b["id"].(string)
				if b["allowed"].(map[string]any)["forward"] != false {
					t.Errorf("%s on %s: allowed offers forward while it is off", name, b["name"])
				}
				if a := c.do("POST", "/api/faxes/"+probes[id].in+"/forward", map[string]any{"to": []string{"a@example.com"}}); through(a) {
					t.Errorf("%s forwards from %s while it is off: %d", name, b["name"], a.status)
				}
			}
		}
	})
}
