package routeutil

import (
	"net/http"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// OwnExtension is the extension of the request's account, for routes where
// a person acts on their own extension without a permission: their calls,
// phones and keys, voicemail, forwarding, recordings. found is false when
// the account has none, and for a request that may not act for itself
// (access.Grants.ActsForSelf): a scoped API token counts as having no
// extension of its own, so the route asks for the permission it needs for
// anyone's extension (#354).
func OwnExtension(r *http.Request, q store.Querier) (calling.Extension, bool, error) {
	p := authn.From(r)
	if p == nil || !p.Grants.ActsForSelf() {
		return calling.Extension{}, false, nil
	}
	return calling.ExtensionOfAccount(r.Context(), q, p.Account.ID)
}
