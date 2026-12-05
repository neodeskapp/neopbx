package calling

import (
	"errors"
	"net/http"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/auditlog"
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/kit"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/routeutil"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
)

// A person's own calls need no permission: the journal and the live list
// show them their calls, and they may make and end calls of their own
// extension. call.view and call.control reach the calls of the departments
// they are granted in.
func (h *handlers) registerCalls() {
	d := h.d
	d.Router.Get("/api/calls", h.listCalls, d.RequireAuth)
	d.Router.Post("/api/calls", h.makeCall, d.RequireAuth)
	d.Router.Get("/api/calls/live", h.liveCalls, d.RequireAuth)
	d.Router.Get("/api/calls/{id}", h.getCall, d.RequireAuth)
	d.Router.Post("/api/calls/{id}/hangup", h.hangUp, d.RequireAuth)
}

// ownExtension is the extension of the signed-in account, "" for none.
func (h *handlers) ownExtension(r *http.Request) (calling.Extension, bool) {
	p := authn.From(r)
	if p == nil {
		return calling.Extension{}, false
	}
	x, found, err := calling.ExtensionOfAccount(r.Context(), h.d.Store, p.Account.ID)
	return x, found && err == nil
}

func (h *handlers) listCalls(w http.ResponseWriter, r *http.Request) {
	limit, offset, ok := kit.PageParams(w, r, 50, 500)
	if !ok {
		return
	}
	q := r.URL.Query()
	f := calling.CallFilter{ExtensionID: q.Get("extension_id"), Direction: q.Get("direction"), Outcome: q.Get("outcome"),
		TrunkID: q.Get("trunk_id"), Number: q.Get("number")}
	for _, t := range []struct {
		name string
		to   *time.Time
	}{{"from", &f.From}, {"to", &f.To}} {
		if v := q.Get(t.name); v != "" {
			var at httpx.Time
			if err := at.UnmarshalText([]byte(v)); err != nil {
				routeutil.Fail(w, r, http.StatusBadRequest, "api_errors.filter_invalid", "filter_invalid")
				return
			}
			*t.to = at.Time
		}
	}
	if x, ok := h.ownExtension(r); ok {
		f.Own = idText(x.ID)
	}
	items, total, err := calling.ListCalls(r.Context(), h.d.Store, authn.Grants(r).Scope("call.view"), f, limit, offset)
	if err != nil {
		routeutil.Internal(w, r, "list", err)
		return
	}
	kit.OK(w, r, page(items, total, limit, offset))
}

// mayRead reports whether the account may see a call: call.view in its
// department, or it is a call of its own extension.
func (h *handlers) mayRead(r *http.Request, dept string, extensions ...string) bool {
	if id, ok := routeutil.ParseID(dept); ok && authn.Grants(r).HasIn("call.view", id) {
		return true
	}
	if x, ok := h.ownExtension(r); ok {
		for _, e := range extensions {
			if e != "" && e == idText(x.ID) {
				return true
			}
		}
	}
	return false
}

func (h *handlers) getCall(w http.ResponseWriter, r *http.Request) {
	c, found, err := calling.GetCall(r.Context(), h.d.Store, r.PathValue("id"))
	if err != nil {
		routeutil.Internal(w, r, "read", err)
		return
	}
	if !found || !h.mayRead(r, c.DepartmentID, c.FromExtensionID, c.ToExtensionID, c.AnsweredExtensionID) {
		routeutil.Fail(w, r, http.StatusNotFound, "api_errors.call_not_found", "call_not_found")
		return
	}
	kit.OK(w, r, c)
}

type liveParty struct {
	ExtensionID string `json:"extension_id"`
	Extension   string `json:"extension"`
	Name        string `json:"name"`
	DeviceID    string `json:"device_id"`
	Number      string `json:"number"`
	TrunkID     string `json:"trunk_id"`
}

type liveCall struct {
	ID           string      `json:"id"`
	State        string      `json:"state"`
	Direction    string      `json:"direction"`
	DepartmentID string      `json:"department_id"`
	TrunkID      string      `json:"trunk_id"`
	Emergency    bool        `json:"emergency"`
	From         liveParty   `json:"from"`
	To           liveParty   `json:"to"`
	AnsweredBy   *liveParty  `json:"answered_by"`
	Ringing      []string    `json:"ringing_device_ids"`
	StartedAt    httpx.Time  `json:"started_at"`
	AnsweredAt   *httpx.Time `json:"answered_at"`
	// Parties are who talk now (two, or three in a conference of three);
	// a transfer changes them. OnHold is set while a party holds the call.
	Parties []liveParty `json:"parties"`
	OnHold  bool        `json:"on_hold"`
	HeldBy  *liveParty  `json:"held_by"`
}

func partyOf(p engine.Party) liveParty {
	return liveParty{ExtensionID: p.ExtensionID, Extension: p.Extension, Name: p.Name, DeviceID: p.DeviceID, Number: p.Number, TrunkID: p.TrunkID}
}

// liveCalls answers the calls up now, from the engine's state.
func (h *handlers) liveCalls(w http.ResponseWriter, r *http.Request) {
	out := kit.Page[liveCall]{Items: []liveCall{}}
	if h.d.PBX == nil {
		kit.OK(w, r, out)
		return
	}
	calls, err := h.d.PBX.Calls(r.Context())
	if err != nil && !errors.Is(err, engine.ErrStopped) {
		routeutil.Internal(w, r, "live", err)
		return
	}
	for _, c := range calls {
		if !h.mayRead(r, c.DepartmentID, callExtensions(c)...) {
			continue
		}
		lc := liveCall{ID: c.ID, State: string(c.State), Direction: string(c.Direction), DepartmentID: c.DepartmentID,
			TrunkID: c.TrunkID, Emergency: c.Emergency, From: partyOf(c.From), To: partyOf(c.To), Ringing: c.Ringing,
			StartedAt: httpx.TimeOf(c.StartedAt), AnsweredAt: routeutil.TimeOrNil(c.AnsweredAt)}
		if lc.Ringing == nil {
			lc.Ringing = []string{}
		}
		if c.AnsweredBy != nil {
			p := partyOf(*c.AnsweredBy)
			lc.AnsweredBy = &p
		}
		lc.Parties = []liveParty{}
		for _, p := range c.Parties {
			lc.Parties = append(lc.Parties, partyOf(p))
		}
		lc.OnHold = c.Held
		if c.HeldBy != nil {
			p := partyOf(*c.HeldBy)
			lc.HeldBy = &p
		}
		out.Items = append(out.Items, lc)
	}
	out.Total, out.Limit = len(out.Items), len(out.Items)
	kit.OK(w, r, out)
}

type callStarted struct {
	ID string `json:"id"`
}

// makeCall starts a call for an extension: it rings the extension's device
// (or all of them) and dials the number from there once it answers. A
// person may do this for their own extension; for others it takes
// call.control in the extension's department.
func (h *handlers) makeCall(w http.ResponseWriter, r *http.Request) {
	var in struct {
		ExtensionID string `json:"extension_id"`
		DeviceID    string `json:"device_id"`
		Number      string `json:"number"`
		Anonymous   bool   `json:"anonymous"`
	}
	if !kit.Bind(w, r, &in) {
		return
	}
	var x calling.Extension
	if in.ExtensionID == "" {
		own, ok := h.ownExtension(r)
		if !ok {
			problem(w, r, calling.ErrExtensionNotFound)
			return
		}
		x = own
	} else {
		id, ok := routeutil.ParseID(in.ExtensionID)
		if !ok {
			problem(w, r, calling.ErrExtensionNotFound)
			return
		}
		var err error
		if x, err = calling.GetExtension(r.Context(), h.d.Store, id); err != nil {
			fail(w, r, "read", err)
			return
		}
		own, isOwn := h.ownExtension(r)
		if !(isOwn && own.ID == x.ID) && !reach(w, r, "call.view", "call.control", x.DepartmentID, calling.ErrExtensionNotFound) {
			return
		}
	}
	if in.Number == "" || len(in.Number) > 40 {
		routeutil.Fail(w, r, http.StatusBadRequest, "api_errors.number_invalid", "number_invalid")
		return
	}
	if h.d.PBX == nil {
		off(w, r)
		return
	}
	id, err := h.d.PBX.MakeCall(r.Context(), engine.CallRequest{ExtensionID: idText(x.ID), DeviceID: in.DeviceID, Number: in.Number, Anonymous: in.Anonymous})
	switch {
	case errors.Is(err, engine.ErrNoDevice):
		routeutil.Fail(w, r, http.StatusConflict, "api_errors.no_device_online", "no_device_online")
		return
	case errors.Is(err, engine.ErrUnknown):
		problem(w, r, calling.ErrExtensionNotFound)
		return
	case err != nil:
		routeutil.Fail(w, r, http.StatusServiceUnavailable, "api_errors.pbx_asterisk_not_running", "asterisk_unavailable")
		return
	}
	_ = h.d.Store.InTx(r.Context(), func(tx *store.Tx) error {
		return audit(r, tx, auditlog.Entry{Action: "call.started", TargetType: "call", TargetID: id, DepartmentID: x.DepartmentID,
			Details: map[string]any{"extension": x.Number, "number": in.Number}})
	})
	kit.Created(w, r, callStarted{ID: id})
}

// hangUp ends a live call: one of the person's own, or any call of a
// department where they hold call.control.
func (h *handlers) hangUp(w http.ResponseWriter, r *http.Request) {
	id := r.PathValue("id")
	notFound := func() { routeutil.Fail(w, r, http.StatusNotFound, "api_errors.call_not_found", "call_not_found") }
	if h.d.PBX == nil {
		notFound()
		return
	}
	calls, err := h.d.PBX.Calls(r.Context())
	if err != nil && !errors.Is(err, engine.ErrStopped) {
		routeutil.Internal(w, r, "live", err)
		return
	}
	var call *engine.CallSnapshot
	for i := range calls {
		if calls[i].ID == id {
			call = &calls[i]
		}
	}
	if call == nil {
		notFound()
		return
	}
	own, isOwn := h.ownExtension(r)
	mine := false
	if isOwn {
		for _, e := range callExtensions(*call) {
			mine = mine || e == idText(own.ID)
		}
	}
	dept, _ := routeutil.ParseID(call.DepartmentID)
	if !mine {
		if !h.mayRead(r, call.DepartmentID) {
			notFound()
			return
		}
		if !authn.Grants(r).HasIn("call.control", dept) {
			routeutil.Forbidden(w, r)
			return
		}
	}
	if err := h.d.PBX.HangUp(r.Context(), id); err != nil {
		if errors.Is(err, engine.ErrCallNotFound) {
			notFound()
			return
		}
		routeutil.Internal(w, r, "hangup", err)
		return
	}
	_ = h.d.Store.InTx(r.Context(), func(tx *store.Tx) error {
		return audit(r, tx, auditlog.Entry{Action: "call.ended", TargetType: "call", TargetID: id, DepartmentID: dept})
	})
	kit.OK(w, r, nil)
}
