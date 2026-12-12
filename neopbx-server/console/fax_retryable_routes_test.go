package console

import (
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// A fax answer's retryable says whether Send again goes through for the
// request (#1576): for each reader and each state of the sender, the
// member of GET /api/faxes/{id} and of the list matches what
// POST /api/faxes/{id}/retry then does. The sender with an extension may
// send again, and so may fax.edit; once the sender lost the extension or
// the account, nobody may, though the fax and its box are unchanged.
func TestAFaxSaysWhetherSendAgainGoesThrough(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, map[string]string{"NEOPBX_MEDIA_DIR": t.TempDir(), "NEOPBX_ASTERISK_SPOOL_DIR": t.TempDir()})
		owner := s.setup()
		owner.stepUp(ownerPassword)
		main := defaultDepartment(t, owner)
		ben := s.addUser(owner, "ben", main, "user")
		ext := owner.do("POST", "/api/extensions", map[string]any{"number": "201", "name": "Ben", "account_id": ben}).want(t, 201, "ben's extension").data()["id"].(string)
		b := s.login("ben", "ben-password", "192.0.2.81")
		id := b.sendFax(map[string]string{"number": "030 23125950"}, faxPNG()).want(t, 201, "send").data()["id"].(string)

		// What a reader is told, and what the route does: a fax that went
		// again is stopped once more for the next reader
		check := func(name string, c *client, want bool) {
			t.Helper()
			one := c.do("GET", "/api/faxes/"+id, nil).want(t, 200, name+" reads the fax").data()
			inList := false
			for _, it := range c.do("GET", "/api/faxes", nil).want(t, 200, name+"'s faxes").items() {
				if f := it.(map[string]any); f["id"] == id {
					inList = f["retryable"] == true
				}
			}
			a := c.do("POST", "/api/faxes/"+id+"/retry", nil)
			went := a.status == 200
			if went {
				owner.do("POST", "/api/faxes/"+id+"/cancel", nil).want(t, 200, "stop it again")
			}
			if one["retryable"] != want || inList != want || went != want {
				t.Errorf("%s: retryable %v, in the list %v, the route let it through %v (%d %s); want %v",
					name, one["retryable"], inList, went, a.status, a.raw, want)
			}
		}

		// Queued: nothing to send again
		check("ben, queued", b, false)
		b.do("POST", "/api/faxes/"+id+"/cancel", nil).want(t, 200, "cancel")
		check("ben", b, true)
		check("the owner (fax.edit)", owner, true)

		owner.do("PATCH", "/api/extensions/"+ext, map[string]any{"account_id": ""}).want(t, 200, "ben loses his extension")
		check("ben without an extension", b, false)
		check("the owner, ben without an extension", owner, false)

		owner.do("PATCH", "/api/extensions/"+ext, map[string]any{"account_id": ben}).want(t, 200, "ben has it again")
		check("the owner, ben with it again", owner, true)
		owner.do("POST", "/api/users/"+ben+"/disable", nil).want(t, 200, "ben leaves")
		check("the owner, ben gone", owner, false)
	})
}
