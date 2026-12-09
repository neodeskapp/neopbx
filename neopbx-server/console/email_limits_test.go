package console

import (
	"fmt"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// Mails that confirm an address are limited per account (one a minute),
// per recipient address and per address of the asker, so several
// accounts cannot mail one outside address through the company's mail
// server once a minute each (#997).
func TestConfirmationMailsAreLimitedPerAddressAndPerSource(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s, owner, _, _, mails := confirmingServer(t, db, nil)
		dept := defaultDepartment(t, owner)
		n := 0
		// asker signs in and steps up from an address of its own, then
		// asks from ip
		asker := func(name, ip string) *client {
			s.addUser(owner, name, dept, "user")
			n++
			c := s.login(name, name+"-password", fmt.Sprintf("192.0.2.%d", 100+n))
			c.stepUp(name + "-password")
			c.ip = ip
			return c
		}

		// Four accounts from four addresses mail one outside address
		for i := range 4 {
			c := asker(fmt.Sprintf("to%d", i), fmt.Sprintf("198.51.100.%d", 10+i))
			a := c.do("PATCH", "/api/me", map[string]any{"email": "Someone@Example.org"})
			if i < 3 && a.status != 200 {
				t.Fatalf("mail %d to the address: %d %s", i+1, a.status, a.raw)
			}
			if i == 3 && (a.status != 429 || a.code() != "email_confirmation_recent") {
				t.Fatalf("a fourth account mails the address in the hour: %d %s", a.status, a.raw)
			}
		}
		if got := mails(); len(got) != 3 {
			t.Fatalf("%d mails went out, want 3", len(got))
		}
		// The address in another letter case is the same address, also
		// through the mail that confirms an address the account has
		c := asker("to9", "198.51.100.30")
		setEmail(t, db, "to9", "someone@example.ORG")
		if _, err := db.Exec(t.Context(), `UPDATE accounts SET email_confirmed = 0 WHERE username = 'to9'`); err != nil {
			t.Fatal(err)
		}
		if a := c.do("POST", "/api/me/email-confirmation", nil); a.status != 429 || a.code() != "email_confirmation_recent" {
			t.Fatalf("the address in another case: %d %s", a.status, a.raw)
		}

		// One source mails ten addresses in the hour, not eleven
		for i := range 11 {
			c := asker(fmt.Sprintf("from%d", i), "203.0.113.50")
			a := c.do("PATCH", "/api/me", map[string]any{"email": fmt.Sprintf("person%d@example.org", i)})
			if i < 10 && a.status != 200 {
				t.Fatalf("mail %d from the source: %d %s", i+1, a.status, a.raw)
			}
			if i == 10 && (a.status != 429 || a.code() != "email_confirmation_recent") {
				t.Fatalf("an eleventh mail from one source: %d %s", a.status, a.raw)
			}
		}
		// Another source is not held up by it
		asker("other", "203.0.113.90").do("PATCH", "/api/me", map[string]any{"email": "other@example.org"}).want(t, 200, "another source")
	})
}
