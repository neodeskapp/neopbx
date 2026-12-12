package fax

import (
	"net/http"

	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/fax"
)

// What a request may do with a box and its faxes. Each rule is one
// function that the routes run before they act and that the box answers'
// `allowed` member reports (docs/fax.md, "Who reaches a box"), so a page
// that offers what `allowed` says is never refused by the route. reads is
// whether the account reads the box itself (fax.Reads, fax.ReadsBoxes).

// maySendFrom: a department or shared box where the request holds
// fax.send (sendsByPermission), or a box the account reads itself when the
// request may send from those (sendsOwnBoxes). A person's own box is sent
// from by that person only (decision P107).
func maySendFrom(r *http.Request, b fax.Box, reads bool) bool {
	return sendsByPermission(r, b) || (reads && sendsOwnBoxes(r))
}

// mayResend: send a fax of the box again or stop it: whoever may send
// from the box, and fax.edit in its department, which helps when a fax
// fails (decision P107).
func mayResend(r *http.Request, b fax.Box, reads bool) bool {
	return authn.Grants(r).HasIn("fax.edit", b.DepartmentID) || maySendFrom(r, b, reads)
}

// mayDeleteFaxes: fax.edit in the box's department, or reading the box
// itself where the request may change those (sendsOwnBoxes: a token made
// to read faxes deletes none).
func mayDeleteFaxes(r *http.Request, b fax.Box, reads bool) bool {
	return authn.Grants(r).HasIn("fax.edit", b.DepartmentID) || (reads && sendsOwnBoxes(r))
}

// forwardsBox: the document leaves the system, so a request forwards what
// it may send from or, for a session, what it reads; never while an admin
// is signed in as the person, since the mail names them.
func forwardsBox(r *http.Request, b fax.Box) bool {
	return authn.From(r).Impersonator == nil && (sendsOwnBoxes(r) || sendsByPermission(r, b))
}

// mayForward: forwardsBox while the server lets faxes be forwarded at all
// (the setting forward, decision P109); with it off the route answers
// fax_forward_off.
func mayForward(r *http.Request, b fax.Box, set fax.Settings) bool {
	return set.Forward != fax.ForwardOff && forwardsBox(r, b)
}

// mayEdit: fax.edit in the box's department.
func mayEdit(r *http.Request, b fax.Box) bool {
	return authn.Grants(r).HasIn("fax.edit", b.DepartmentID)
}

// allowedOn is the `allowed` member of a box the request sees. hasExtension
// is whether the account has an extension: a person's own box is sent from
// only with one (decision P108, as GET /api/fax/boxes?sendable=true and
// sending decide); from a department or shared box a person without one
// still reaches the server's other boxes, and is refused an outside number
// when sending.
func allowedOn(r *http.Request, b fax.Box, set fax.Settings, reads, hasExtension bool) *fax.Allowed {
	w := writes(r)
	return &fax.Allowed{
		Read:    true,
		Send:    w && maySendFrom(r, b, reads) && (hasExtension || b.Kind != fax.KindUser),
		Retry:   w && mayResend(r, b, reads),
		Cancel:  w && mayResend(r, b, reads),
		Delete:  w && mayDeleteFaxes(r, b, reads),
		Unread:  w,
		Forward: w && mayForward(r, b, set),
		Edit:    w && mayEdit(r, b),
	}
}

// writes reports whether the request may change anything at all: a
// read-only token is refused every request that is not a read before any
// route runs (authn, token_read_only), so its boxes allow only reading.
func writes(r *http.Request) bool {
	p := authn.From(r)
	return p == nil || p.Token == nil || !p.Token.ReadOnly
}

// withAllowed sets `allowed` on boxes the request sees, with one query for
// the boxes the account reads and one for its extension.
func (h *handlers) withAllowed(r *http.Request, boxes []fax.Box) error {
	ids := make([]int64, len(boxes))
	for i, b := range boxes {
		ids[i] = b.ID
	}
	reads, err := fax.ReadsBoxes(r.Context(), h.d.Store, accountID(r), ids)
	if err != nil {
		return err
	}
	ext, err := fax.HasExtension(r.Context(), h.d.Store, accountID(r))
	if err != nil {
		return err
	}
	set := h.s.Settings()
	for i := range boxes {
		boxes[i].Allowed = allowedOn(r, boxes[i], set, reads[boxes[i].ID], ext)
	}
	return nil
}
