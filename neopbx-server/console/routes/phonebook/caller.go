package phonebook

import (
	"errors"
	"net/http"
	"slices"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/routeutil"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
)

const recentCallerLookup = 24 * time.Hour

func noCallerLookup(w http.ResponseWriter, r *http.Request) {
	routeutil.Fail(w, r, http.StatusNotFound, "api_errors.call_not_found", "call_not_found")
}

func (h *handlers) hasCallWith(w http.ResponseWriter, r *http.Request, extension calling.Extension, raw, number string) bool {
	ctx := r.Context()
	id := routeutil.IDText(extension.ID)
	if h.d.PBX != nil {
		calls, err := h.d.PBX.Calls(ctx)
		if err != nil && !errors.Is(err, engine.ErrStopped) {
			routeutil.Internal(w, r, "live calls", err)
			return false
		}
		for _, c := range calls {
			if c.Monitor != nil || c.State == engine.CallEnded {
				continue
			}
			matches := func(p engine.Party) bool {
				return p.Number == number || p.Number == raw || p.Extension == raw
			}
			if c.From.ExtensionID == id && matches(c.To) {
				return true
			}
			if slices.ContainsFunc(c.Parties, func(p engine.Party) bool { return p.ExtensionID == id }) &&
				slices.ContainsFunc(c.Parties, func(p engine.Party) bool { return p.ExtensionID != id && matches(p) }) {
				return true
			}
			if c.From.ExtensionID == id || !matches(c.From) {
				continue
			}
			if c.To.ExtensionID == id || (c.AnsweredBy != nil && c.AnsweredBy.ExtensionID == id) {
				return true
			}
			if len(c.Ringing) > 0 {
				ringing := access.Scope{}
				for _, d := range c.Ringing {
					if deviceID, ok := routeutil.ParseID(d); ok {
						ringing.IDs = append(ringing.IDs, deviceID)
					}
				}
				cond, args := ringing.SQL("id")
				var ownDevice bool
				err := h.d.Store.QueryRow(ctx, `SELECT EXISTS (SELECT 1 FROM devices WHERE extension_id = ? AND `+cond+`)`,
					append([]any{extension.ID}, args...)...).Scan(&ownDevice)
				if err != nil {
					routeutil.Internal(w, r, "ringing devices", err)
					return false
				}
				if ownDevice {
					return true
				}
			}
		}
	}
	found, err := calling.RecentCallWith(ctx, h.d.Store, id, raw, number, h.now().Add(-recentCallerLookup))
	if err != nil {
		routeutil.Internal(w, r, "recent calls", err)
		return false
	}
	if !found {
		noCallerLookup(w, r)
	}
	return found
}
