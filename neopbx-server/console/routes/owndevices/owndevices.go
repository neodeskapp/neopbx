// Package owndevices holds the routes of a person's own devices and of
// their live calls on them (docs/own-devices.md): the devices list
// (Your devices), renaming and removing a device a client of the person
// made, the person's live calls with the device each is on, and moving a
// live call to another device of theirs or to their mobile ("Move this
// call", "Take it here").
//
// Every route acts on the signed-in person's own extension and needs no
// permission. Nobody acts for someone else here: an admin sees a person's
// devices on the extension's page and cannot move their calls (P43), and
// the writes are refused while an admin is signed in as someone else.
package owndevices

import (
	"context"
	"errors"
	"net/http"
	"strings"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/auditlog"
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/kit"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/routeutil"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/forwarding"
	"github.com/neodeskapp/neopbx/neopbx-server/live"
	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
)

// Sockets closes the web caller socket of a device that was removed
// (sipws.Proxy.Drop).
type Sockets interface {
	Drop(deviceID string)
}

type handlers struct {
	d       *kit.Deps
	sockets Sockets
}

// Register adds the routes. sockets may be nil.
func Register(d *kit.Deps, sockets Sockets) {
	if d.Store == nil || d.Calling == nil {
		return
	}
	h := &handlers{d: d, sockets: sockets}
	d.Router.Get("/api/me/devices", h.list, d.RequireAuth)
	d.Router.Patch("/api/me/devices/{id}", h.rename, d.RequireAuth, ownOnly)
	d.Router.Delete("/api/me/devices/{id}", h.remove, d.RequireAuth, ownOnly)
	d.Router.Get("/api/me/calls", h.calls, d.RequireAuth)
	d.Router.Post("/api/me/calls/{id}/move", h.move, d.RequireAuth, ownOnly)
	d.Router.Post("/api/me/calls/{id}/take", h.take, d.RequireAuth, ownOnly)
	d.Router.Post("/api/me/calls/{id}/answer", h.answerPending, d.RequireAuth, ownOnly)
}

// ownOnly refuses a request while an admin is signed in as someone else:
// these are the person's own devices and calls.
func ownOnly(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if p := authn.From(r); p != nil && p.Impersonator != nil {
			routeutil.Fail(w, r, http.StatusForbidden, "api_errors.not_while_impersonating", "not_while_impersonating")
			return
		}
		next.ServeHTTP(w, r)
	})
}

func accountOf(r *http.Request) int64 {
	if p := authn.From(r); p != nil {
		return p.Account.ID
	}
	return 0
}

// ownDevice is a device as Your devices lists it.
type ownDevice struct {
	ID   string `json:"id"`
	Name string `json:"name"`
	// Kind is the device's kind (desk_phone, web, app, ...), ClientKind
	// the kind of client that made it ("" for a device an admin made).
	Kind       string `json:"kind"`
	ClientKind string `json:"client_kind"`
	// Own: one of the person's clients made it; the person renames and
	// removes it. Devices an admin made are the admin's.
	Own        bool        `json:"own"`
	Enabled    bool        `json:"enabled"`
	Registered *bool       `json:"registered"`
	LastSeenAt *httpx.Time `json:"last_seen_at"`
	CreatedAt  httpx.Time  `json:"created_at"`
}

func (h *handlers) view(d calling.Device) ownDevice {
	v := ownDevice{ID: routeutil.IDText(d.ID), Name: d.Name, Kind: d.Kind, ClientKind: d.ClientKind, Own: d.IsOwn(),
		Enabled: d.Enabled, LastSeenAt: d.LastSeenAt, CreatedAt: d.CreatedAt}
	if h.d.Live != nil && h.d.PBX != nil {
		on := h.d.Live.Registered(v.ID)
		v.Registered = &on
	}
	return v
}

func noExtension(w http.ResponseWriter, r *http.Request) {
	routeutil.Fail(w, r, http.StatusConflict, "api_errors.webcaller_no_extension", "no_extension")
}

func (h *handlers) list(w http.ResponseWriter, r *http.Request) {
	limit, offset, ok := kit.PageParams(w, r, 50, 500)
	if !ok {
		return
	}
	devices, _, found, err := calling.OwnDevices(r.Context(), h.d.Store, accountOf(r))
	if err != nil {
		routeutil.Internal(w, r, "own devices", err)
		return
	}
	if !found {
		noExtension(w, r)
		return
	}
	items := []ownDevice{}
	for i, d := range devices {
		if i >= offset && len(items) < limit {
			items = append(items, h.view(d))
		}
	}
	kit.OK(w, r, kit.Page[ownDevice]{Items: items, Total: len(devices), Limit: limit, Offset: offset})
}

type renameIn struct {
	Name *string `json:"name"`
}

func problem(w http.ResponseWriter, r *http.Request, where string, err error) {
	if p, ok := calling.AsProblem(err); ok {
		routeutil.Fail(w, r, p.Status, "api_errors."+p.Code, p.Code)
		return
	}
	routeutil.Internal(w, r, where, err)
}

func (h *handlers) rename(w http.ResponseWriter, r *http.Request) {
	id, ok := routeutil.ID(w, r, "id", "api_errors.device_not_found", "device_not_found")
	if !ok {
		return
	}
	var in renameIn
	if !kit.BindOptional(w, r, &in) {
		return
	}
	if in.Name == nil {
		routeutil.Fail(w, r, http.StatusBadRequest, "api_errors.name_invalid", "name_invalid")
		return
	}
	name := strings.TrimSpace(*in.Name)
	var d calling.Device
	err := h.d.Store.InTx(r.Context(), func(tx *store.Tx) error {
		before, err := calling.OwnDevice(r.Context(), tx, accountOf(r), id)
		if err != nil {
			return err
		}
		if d, err = h.d.Calling.RenameOwnDevice(r.Context(), tx, accountOf(r), id, name); err != nil {
			return err
		}
		return auditlog.Write(r.Context(), tx, authn.Actor(r), auditlog.Entry{Action: "device.renamed", TargetType: "device",
			TargetID: routeutil.IDText(id), DepartmentID: d.DepartmentID, Details: map[string]any{"from": before.Name, "to": d.Name}})
	})
	if err != nil {
		problem(w, r, "rename", err)
		return
	}
	h.d.Calling.Changed()
	kit.OK(w, r, h.view(d))
}

func (h *handlers) remove(w http.ResponseWriter, r *http.Request) {
	id, ok := routeutil.ID(w, r, "id", "api_errors.device_not_found", "device_not_found")
	if !ok {
		return
	}
	err := h.d.Store.InTx(r.Context(), func(tx *store.Tx) error {
		d, err := h.d.Calling.DeleteOwnDevice(r.Context(), tx, accountOf(r), id)
		if err != nil {
			return err
		}
		if d.AppSessionID() != "" {
			if err := auditlog.Write(r.Context(), tx, authn.Actor(r), auditlog.Entry{Action: "app_session.removed",
				TargetType: "app_session", TargetID: d.AppSessionID(), DepartmentID: d.DepartmentID,
				Details: map[string]any{"reason": "device_removed"}}); err != nil {
				return err
			}
		}
		return auditlog.Write(r.Context(), tx, authn.Actor(r), auditlog.Entry{Action: "device.removed", TargetType: "device",
			TargetID: routeutil.IDText(id), DepartmentID: d.DepartmentID, Details: map[string]any{"name": d.Name, "client_kind": d.ClientKind}})
	})
	if err != nil {
		problem(w, r, "remove", err)
		return
	}
	// The registration ends at once: the socket closes, and the endpoint
	// leaves Asterisk's configuration.
	if h.sockets != nil {
		h.sockets.Drop(routeutil.IDText(id))
	}
	h.d.Calling.Changed()
	kit.OK(w, r, nil)
}

// ownCall is a live call of the person as the apps show it.
type ownCall struct {
	ID        string `json:"id"`
	State     string `json:"state"`
	Direction string `json:"direction"`
	// DeviceID is the person's device the call is on, "" while it rings
	// at their devices; DeviceName its name.
	DeviceID         string     `json:"device_id"`
	DeviceName       string     `json:"device_name"`
	RingingDeviceIDs []string   `json:"ringing_device_ids"`
	Remote           live.Party `json:"remote"`
	OnHold           bool       `json:"on_hold"`
	Emergency        bool       `json:"emergency"`
	// Movable: the person may move it now.
	Movable    bool        `json:"movable"`
	Move       *live.Move  `json:"move"`
	StartedAt  httpx.Time  `json:"started_at"`
	AnsweredAt *httpx.Time `json:"answered_at"`
}

// remoteOf is the other side of a call for the person's extension.
func remoteOf(c engine.CallSnapshot, ext string) live.Party {
	lc := live.CallOf(c, nil)
	for _, p := range lc.Parties {
		if p.ExtensionID != ext {
			return p
		}
	}
	if lc.From.ExtensionID == ext {
		return lc.To
	}
	return lc.From
}

func (h *handlers) calls(w http.ResponseWriter, r *http.Request) {
	limit, offset, ok := kit.PageParams(w, r, 50, 500)
	if !ok {
		return
	}
	devices, x, found, err := calling.OwnDevices(r.Context(), h.d.Store, accountOf(r))
	if err != nil {
		routeutil.Internal(w, r, "own calls", err)
		return
	}
	if !found {
		noExtension(w, r)
		return
	}
	names := map[string]string{}
	for _, d := range devices {
		names[routeutil.IDText(d.ID)] = d.Name
	}
	ext := routeutil.IDText(x.ID)
	var list []engine.OwnCall
	if h.d.Moves != nil {
		list, err = h.d.Moves.OwnCalls(r.Context(), ext)
		if err != nil && !errors.Is(err, engine.ErrStopped) {
			routeutil.Internal(w, r, "own calls", err)
			return
		}
	}
	items := []ownCall{}
	for i, oc := range list {
		if i < offset || len(items) >= limit {
			continue
		}
		c := oc.Call
		v := ownCall{ID: c.ID, State: string(c.State), Direction: string(c.Direction), DeviceID: oc.DeviceID,
			DeviceName: names[oc.DeviceID], RingingDeviceIDs: oc.RingingDeviceIDs, Remote: remoteOf(c, ext), OnHold: c.Held,
			Emergency: c.Emergency, Movable: oc.Movable, StartedAt: httpx.TimeOf(c.StartedAt), AnsweredAt: routeutil.TimeOrNil(c.AnsweredAt)}
		if v.RingingDeviceIDs == nil {
			v.RingingDeviceIDs = []string{}
		}
		if oc.Move != nil {
			m := live.MoveOf(*oc.Move)
			v.Move = &m
		}
		items = append(items, v)
	}
	kit.OK(w, r, kit.Page[ownCall]{Items: items, Total: len(list), Limit: limit, Offset: offset})
}

type moveIn struct {
	// DeviceID is the device the call goes to; To "mobile" sends it to
	// the mobile number of the person's forwarding settings instead.
	DeviceID string `json:"device_id"`
	To       string `json:"to"`
}

func (h *handlers) move(w http.ResponseWriter, r *http.Request) { h.start(w, r, false) }
func (h *handlers) take(w http.ResponseWriter, r *http.Request) { h.start(w, r, true) }

type answerPendingIn struct {
	DeviceID string `json:"device_id"`
}

type answerPendingView struct {
	CallID    string     `json:"call_id"`
	DeviceID  string     `json:"device_id"`
	State     string     `json:"state"`
	StartedAt httpx.Time `json:"started_at"`
}

// answerPending dials one registered device of the signed-in person so it can
// take the exact pending ringing call shown on a waking phone app.
func (h *handlers) answerPending(w http.ResponseWriter, r *http.Request) {
	var in answerPendingIn
	if !kit.BindOptional(w, r, &in) {
		return
	}
	if in.DeviceID == "" {
		routeutil.Fail(w, r, http.StatusBadRequest, "api_errors.move_target_missing", "move_target_missing")
		return
	}
	x, found, err := calling.ExtensionOfAccount(r.Context(), h.d.Store, accountOf(r))
	if err != nil {
		routeutil.Internal(w, r, "answer", err)
		return
	}
	if !found {
		noExtension(w, r)
		return
	}
	id, ok := routeutil.ParseID(in.DeviceID)
	if !ok {
		routeutil.Fail(w, r, http.StatusNotFound, "api_errors.device_not_found", "device_not_found")
		return
	}
	d, err := calling.OwnDevice(r.Context(), h.d.Store, accountOf(r), id)
	if err != nil {
		problem(w, r, "answer", err)
		return
	}
	if !d.Enabled {
		routeutil.Fail(w, r, http.StatusConflict, "api_errors.move_device_offline", "device_offline")
		return
	}
	if h.d.Moves == nil {
		moveFailed(w, r, pbx.ErrOff)
		return
	}
	ctx, cancel := context.WithTimeout(r.Context(), 10*time.Second)
	defer cancel()
	st, err := h.d.Moves.AnswerPending(ctx, engine.AnswerPendingRequest{
		CallID:      r.PathValue("id"),
		ExtensionID: routeutil.IDText(x.ID),
		DeviceID:    routeutil.IDText(d.ID),
	})
	if err != nil {
		moveFailed(w, r, err)
		return
	}
	dept, _ := routeutil.ParseID(st.DepartmentID)
	if err := h.d.Store.InTx(r.Context(), func(tx *store.Tx) error {
		return auditlog.Write(r.Context(), tx, authn.Actor(r), auditlog.Entry{
			Action: "call.answer_started", TargetType: "call", TargetID: st.CallID, DepartmentID: dept,
			Details: map[string]any{"device_id": st.DeviceID},
		})
	}); err != nil {
		routeutil.Internal(w, r, "answer", err)
		return
	}
	kit.OK(w, r, answerPendingView{
		CallID:    st.CallID,
		DeviceID:  st.DeviceID,
		State:     st.State,
		StartedAt: httpx.TimeOf(st.StartedAt),
	})
}

// start runs a move or a take of the person's own call.
func (h *handlers) start(w http.ResponseWriter, r *http.Request, take bool) {
	var in moveIn
	if !kit.BindOptional(w, r, &in) {
		return
	}
	mobile := in.To == "mobile"
	switch {
	case in.To != "" && !mobile, mobile && (in.DeviceID != "" || take), !mobile && in.DeviceID == "":
		routeutil.Fail(w, r, http.StatusBadRequest, "api_errors.move_target_missing", "move_target_missing")
		return
	}
	x, found, err := calling.ExtensionOfAccount(r.Context(), h.d.Store, accountOf(r))
	if err != nil {
		routeutil.Internal(w, r, "move", err)
		return
	}
	if !found {
		noExtension(w, r)
		return
	}
	req := engine.MoveRequest{CallID: r.PathValue("id"), ExtensionID: routeutil.IDText(x.ID), Take: take}
	if mobile {
		f, err := forwarding.GetForwarding(r.Context(), h.d.Store, x.ID)
		if err != nil {
			routeutil.Internal(w, r, "move", err)
			return
		}
		if f.MobileNumber == "" {
			routeutil.Fail(w, r, http.StatusConflict, "api_errors.move_no_mobile", "no_mobile")
			return
		}
		req.Number, req.Confirm = f.MobileNumber, f.MobileConfirm
	} else {
		id, ok := routeutil.ParseID(in.DeviceID)
		if !ok {
			routeutil.Fail(w, r, http.StatusNotFound, "api_errors.device_not_found", "device_not_found")
			return
		}
		d, err := calling.OwnDevice(r.Context(), h.d.Store, accountOf(r), id)
		if err != nil {
			problem(w, r, "move", err)
			return
		}
		if !d.Enabled {
			routeutil.Fail(w, r, http.StatusConflict, "api_errors.move_device_offline", "device_offline")
			return
		}
		req.DeviceID = routeutil.IDText(d.ID)
	}
	if h.d.Moves == nil {
		moveFailed(w, r, pbx.ErrOff)
		return
	}
	ctx, cancel := context.WithTimeout(r.Context(), 10*time.Second)
	defer cancel()
	st, err := h.d.Moves.MoveCall(ctx, req)
	if err != nil {
		moveFailed(w, r, err)
		return
	}
	action := "call.move_started"
	if take {
		action = "call.take_started"
	}
	details := map[string]any{"from_device_id": st.FromDeviceID, "to_device_id": st.ToDeviceID, "to_mobile": mobile}
	dept, _ := routeutil.ParseID(st.DepartmentID)
	if err := h.d.Store.InTx(r.Context(), func(tx *store.Tx) error {
		switch action {
		case "call.take_started":
			return auditlog.Write(r.Context(), tx, authn.Actor(r), auditlog.Entry{Action: "call.take_started", TargetType: "call",
				TargetID: st.CallID, DepartmentID: dept, Details: details})
		default:
			return auditlog.Write(r.Context(), tx, authn.Actor(r), auditlog.Entry{Action: "call.move_started", TargetType: "call",
				TargetID: st.CallID, DepartmentID: dept, Details: details})
		}
	}); err != nil {
		routeutil.Internal(w, r, "move", err)
		return
	}
	m := live.MoveOf(st)
	kit.OK(w, r, m)
}

// moveFailed answers an engine refusal of a move.
func moveFailed(w http.ResponseWriter, r *http.Request, err error) {
	var refused *engine.MoveRefused
	switch {
	case errors.Is(err, pbx.ErrOff), errors.Is(err, engine.ErrStopped):
		routeutil.Fail(w, r, http.StatusServiceUnavailable, "api_errors.pbx_asterisk_not_running", "asterisk_unavailable")
	case errors.Is(err, engine.ErrCallNotFound):
		routeutil.Fail(w, r, http.StatusNotFound, "api_errors.call_not_found", "call_not_found")
	case errors.Is(err, engine.ErrNotParty):
		routeutil.Fail(w, r, http.StatusNotFound, "api_errors.call_not_found", "call_not_found")
	case errors.Is(err, engine.ErrNotOnDevice):
		routeutil.Fail(w, r, http.StatusConflict, "api_errors.move_not_on_device", "call_not_on_device")
	case errors.Is(err, engine.ErrNotAnswered):
		routeutil.Fail(w, r, http.StatusConflict, "api_errors.move_not_answered", "call_not_answered")
	case errors.Is(err, engine.ErrCallNotRinging):
		routeutil.Fail(w, r, http.StatusConflict, "api_errors.call_not_ringing", "call_not_ringing")
	case errors.Is(err, engine.ErrAnswerInProgress):
		routeutil.Fail(w, r, http.StatusConflict, "api_errors.answer_in_progress", "answer_in_progress")
	case errors.Is(err, engine.ErrNotMovable):
		routeutil.Fail(w, r, http.StatusConflict, "api_errors.move_not_movable", "call_not_movable")
	case errors.Is(err, engine.ErrMoveHeld):
		routeutil.Fail(w, r, http.StatusConflict, "api_errors.move_on_hold", "call_on_hold")
	case errors.Is(err, engine.ErrMoveInProgress):
		routeutil.Fail(w, r, http.StatusConflict, "api_errors.move_in_progress", "move_in_progress")
	case errors.Is(err, engine.ErrMoveSameDevice):
		routeutil.Fail(w, r, http.StatusConflict, "api_errors.move_same_device", "same_device")
	case errors.Is(err, engine.ErrDeviceNotMine):
		routeutil.Fail(w, r, http.StatusNotFound, "api_errors.device_not_found", "device_not_found")
	case errors.Is(err, engine.ErrDeviceOffline):
		routeutil.Fail(w, r, http.StatusConflict, "api_errors.move_device_offline", "device_offline")
	case errors.As(err, &refused):
		routeutil.Fail(w, r, http.StatusConflict, "api_errors.move_number_refused", "number_refused")
	case errors.Is(err, context.DeadlineExceeded):
		routeutil.Fail(w, r, http.StatusServiceUnavailable, "api_errors.pbx_asterisk_not_running", "asterisk_unavailable")
	default:
		routeutil.Internal(w, r, "move", err)
	}
}
