package supervision

import (
	"context"
	"errors"
	"net/http"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/auditlog"
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/kit"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/routeutil"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/monitor"
	"github.com/neodeskapp/neopbx/neopbx-server/supervisor"
)

type monitorIn struct {
	Mode string `json:"mode"`
	// ExtensionID is the party listened to; empty for the one that
	// answered. DeviceID is the supervisor's device that rings; empty for
	// every device of their extension.
	ExtensionID string `json:"extension_id"`
	DeviceID    string `json:"device_id"`
}

type monitorStarted struct {
	CallID string `json:"call_id"`
}

// visible reports whether the person may see a live call: call.view in
// its department, or their own extension takes part.
func visible(g interface{ HasIn(string, int64) bool }, dept string, own string, c engine.Target) bool {
	if id, ok := routeutil.ParseID(dept); ok && g.HasIn("call.view", id) {
		return true
	}
	for _, p := range c.Parties {
		if own != "" && p.ExtensionID == own {
			return true
		}
	}
	return false
}

// startMonitor rings the person's device; once it answers it listens,
// whispers or barges into the call.
func (h *handlers) startMonitor(w http.ResponseWriter, r *http.Request) {
	var in monitorIn
	if !kit.Bind(w, r, &in) {
		return
	}
	mode := monitor.Mode(in.Mode)
	if !mode.Valid() {
		routeutil.Fail(w, r, http.StatusBadRequest, "api_errors.monitor_mode_invalid", "monitor_mode_invalid")
		return
	}
	x, found, err := h.own(r)
	if err != nil {
		routeutil.Internal(w, r, "extension", err)
		return
	}
	if !found {
		fail(w, r, "", supervisor.ErrNoExtension)
		return
	}
	own := idText(x.ID)
	t, err := h.s.Monitor.Target(r.Context(), r.PathValue("id"), in.ExtensionID, own)
	g := authn.Grants(r)
	switch {
	case errors.Is(err, engine.ErrMonitorRefused) && t.Emergency:
		err = supervisor.ErrEmergency
	case err == nil:
		err = supervisor.MayListen(r.Context(), h.d.Store, g, x.ID, t)
	}
	if err != nil {
		if (errors.Is(err, supervisor.ErrNotAllowed) || errors.Is(err, engine.ErrMonitorRefused)) && !visible(g, t.DepartmentID, own, t) {
			callNotFound(w, r)
			return
		}
		engineFailed(w, r, err)
		return
	}
	id, err := h.s.Monitor.Start(r.Context(), monitor.StartRequest{SupervisorExtensionID: own, DeviceID: in.DeviceID, Mode: mode,
		CallID: t.CallID, ExtensionID: t.Party.ExtensionID})
	if err != nil {
		engineFailed(w, r, err)
		return
	}
	dept, _ := routeutil.ParseID(t.DepartmentID)
	if err := h.d.Store.InTx(r.Context(), func(tx *store.Tx) error {
		return audit(r, tx, auditlog.Entry{Action: "call.monitor_requested", TargetType: "call", TargetID: t.CallID, DepartmentID: dept,
			Details: map[string]any{"mode": in.Mode, "extension_id": t.Party.ExtensionID, "supervisor_extension_id": own, "monitor_call_id": id}})
	}); err != nil {
		routeutil.Internal(w, r, "audit", err)
		return
	}
	kit.OK(w, r, monitorStarted{CallID: id})
}

// sessionParty names an extension of a session.
type sessionParty struct {
	ExtensionID string `json:"extension_id"`
	Number      string `json:"number"`
	Name        string `json:"name"`
}

type sessionOut struct {
	CallID       string       `json:"call_id"`
	Mode         string       `json:"mode"`
	Supervisor   sessionParty `json:"supervisor"`
	TargetCallID string       `json:"target_call_id"`
	Party        sessionParty `json:"party"`
	DepartmentID string       `json:"department_id"`
	StartedAt    httpx.Time   `json:"started_at"`
}

func (h *handlers) party(ctx context.Context, id string) sessionParty {
	p := sessionParty{ExtensionID: id}
	if h.d.Calling == nil || id == "" {
		return p
	}
	if x, err := h.d.Calling.Directory().Extension(ctx, id); err == nil {
		p.Number, p.Name = x.Number, x.Name
	}
	return p
}

// mayManage reports whether the person may change or end a session: their
// own, or call.listen in the department of the call listened to.
func mayManage(r *http.Request, s monitor.Session, own string) bool {
	if own != "" && s.SupervisorExtensionID == own {
		return true
	}
	dept, ok := routeutil.ParseID(s.DepartmentID)
	return ok && authn.Grants(r).HasIn("call.listen", dept)
}

// visibleSessions lists the sessions the person may see.
func (h *handlers) visibleSessions(r *http.Request) ([]monitor.Session, error) {
	list, err := h.s.Monitor.Sessions(r.Context())
	if err != nil {
		return nil, err
	}
	own := ""
	if x, found, err := h.own(r); err == nil && found {
		own = idText(x.ID)
	}
	var out []monitor.Session
	for _, s := range list {
		if mayManage(r, s, own) {
			out = append(out, s)
		}
	}
	return out, nil
}

func (h *handlers) sessionOut(ctx context.Context, s monitor.Session) sessionOut {
	return sessionOut{CallID: s.CallID, Mode: string(s.Mode), Supervisor: h.party(ctx, s.SupervisorExtensionID),
		TargetCallID: s.TargetCallID, Party: h.party(ctx, s.TargetExtensionID), DepartmentID: s.DepartmentID,
		StartedAt: httpx.TimeOf(s.StartedAt)}
}

func (h *handlers) sessions(w http.ResponseWriter, r *http.Request) {
	out := kit.Page[sessionOut]{Items: []sessionOut{}}
	list, err := h.visibleSessions(r)
	if errors.Is(err, monitor.ErrNotRunning) || errors.Is(err, engine.ErrStopped) {
		kit.OK(w, r, out)
		return
	}
	if err != nil {
		routeutil.Internal(w, r, "sessions", err)
		return
	}
	for _, s := range list {
		out.Items = append(out.Items, h.sessionOut(r.Context(), s))
	}
	out.Total, out.Limit = len(out.Items), len(out.Items)
	kit.OK(w, r, out)
}

// session finds a session the person may change.
func (h *handlers) session(w http.ResponseWriter, r *http.Request) (monitor.Session, bool) {
	list, err := h.visibleSessions(r)
	if errors.Is(err, monitor.ErrNotRunning) || errors.Is(err, engine.ErrStopped) {
		off(w, r)
		return monitor.Session{}, false
	}
	if err != nil {
		routeutil.Internal(w, r, "sessions", err)
		return monitor.Session{}, false
	}
	for _, s := range list {
		if s.CallID == r.PathValue("id") {
			return s, true
		}
	}
	callNotFound(w, r)
	return monitor.Session{}, false
}

type modeIn struct {
	Mode string `json:"mode"`
}

func (h *handlers) setSessionMode(w http.ResponseWriter, r *http.Request) {
	var in modeIn
	if !kit.Bind(w, r, &in) {
		return
	}
	mode := monitor.Mode(in.Mode)
	if !mode.Valid() {
		routeutil.Fail(w, r, http.StatusBadRequest, "api_errors.monitor_mode_invalid", "monitor_mode_invalid")
		return
	}
	s, ok := h.session(w, r)
	if !ok {
		return
	}
	if err := h.s.Monitor.SetMode(r.Context(), s.CallID, mode); err != nil {
		engineFailed(w, r, err)
		return
	}
	dept, _ := routeutil.ParseID(s.DepartmentID)
	if err := h.d.Store.InTx(r.Context(), func(tx *store.Tx) error {
		return audit(r, tx, auditlog.Entry{Action: "call.monitor_mode_set", TargetType: "call", TargetID: s.TargetCallID, DepartmentID: dept,
			Details: map[string]any{"mode": in.Mode, "from": string(s.Mode), "monitor_call_id": s.CallID, "supervisor_extension_id": s.SupervisorExtensionID}})
	}); err != nil {
		routeutil.Internal(w, r, "audit", err)
		return
	}
	s.Mode = mode
	kit.OK(w, r, h.sessionOut(r.Context(), s))
}

func (h *handlers) endSession(w http.ResponseWriter, r *http.Request) {
	s, ok := h.session(w, r)
	if !ok {
		return
	}
	if err := h.d.PBX.HangUp(r.Context(), s.CallID); err != nil {
		engineFailed(w, r, err)
		return
	}
	dept, _ := routeutil.ParseID(s.DepartmentID)
	if err := h.d.Store.InTx(r.Context(), func(tx *store.Tx) error {
		return audit(r, tx, auditlog.Entry{Action: "call.monitor_stopped", TargetType: "call", TargetID: s.TargetCallID, DepartmentID: dept,
			Details: map[string]any{"monitor_call_id": s.CallID, "supervisor_extension_id": s.SupervisorExtensionID}})
	}); err != nil {
		routeutil.Internal(w, r, "audit", err)
		return
	}
	kit.OK(w, r, nil)
}

// Settings.

func (h *handlers) getSettings(w http.ResponseWriter, r *http.Request) {
	s, err := supervisor.LoadSettings(r.Context(), h.d.Store)
	if err != nil {
		routeutil.Internal(w, r, "settings", err)
		return
	}
	kit.OK(w, r, s)
}

type settingsIn struct {
	Tone *bool `json:"tone"`
}

func (h *handlers) setSettings(w http.ResponseWriter, r *http.Request) {
	var in settingsIn
	if !kit.Bind(w, r, &in) {
		return
	}
	if in.Tone == nil {
		routeutil.Fail(w, r, http.StatusBadRequest, "api_errors.invalid_body", "invalid_body")
		return
	}
	before, err := supervisor.LoadSettings(r.Context(), h.d.Store)
	if err != nil {
		routeutil.Internal(w, r, "settings", err)
		return
	}
	if before.Tone != *in.Tone {
		v := "off"
		if *in.Tone {
			v = "on"
		}
		if err := h.d.Store.InTx(r.Context(), func(tx *store.Tx) error {
			if _, err := tx.Exec(r.Context(), `INSERT INTO server_config (key, value, updated_at) VALUES (?, ?, ?)
				ON CONFLICT (key) DO UPDATE SET value = excluded.value, updated_at = excluded.updated_at`,
				supervisor.SettingTone, v, store.TimeValue(h.now())); err != nil {
				return err
			}
			return audit(r, tx, auditlog.Entry{Action: "settings.monitor_updated", TargetType: "settings", TargetID: "monitor",
				Details: map[string]any{"tone": *in.Tone}})
		}); err != nil {
			routeutil.Internal(w, r, "settings", err)
			return
		}
		h.s.SetTone(*in.Tone)
	}
	kit.OK(w, r, supervisor.Settings{Tone: *in.Tone})
}

// Divert.

type divertIn struct {
	Number string `json:"number"`
	// ExtensionID is the extension whose rights the number is resolved
	// with: the person's own when left out.
	ExtensionID string `json:"extension_id"`
}

// divert sends a call that waits to be answered to a number. A person
// may divert a call that rings at their own extension; any other needs
// call.control in the call's department. A divert to the person's own
// number picks the call up.
func (h *handlers) divert(w http.ResponseWriter, r *http.Request) {
	var in divertIn
	if !kit.Bind(w, r, &in) {
		return
	}
	if in.Number == "" || len(in.Number) > 40 {
		routeutil.Fail(w, r, http.StatusBadRequest, "api_errors.invalid_body", "invalid_body")
		return
	}
	if h.d.PBX == nil {
		callNotFound(w, r)
		return
	}
	calls, err := h.d.PBX.Calls(r.Context())
	if err != nil && !errors.Is(err, engine.ErrStopped) {
		routeutil.Internal(w, r, "live", err)
		return
	}
	own, hasOwn, err := h.own(r)
	if err != nil {
		routeutil.Internal(w, r, "extension", err)
		return
	}
	ownID := ""
	if hasOwn {
		ownID = idText(own.ID)
	}
	g := authn.Grants(r)
	var call *engine.CallSnapshot
	for i := range calls {
		if calls[i].ID == r.PathValue("id") && calls[i].Monitor == nil {
			call = &calls[i]
		}
	}
	if call == nil {
		callNotFound(w, r)
		return
	}
	dept, _ := routeutil.ParseID(call.DepartmentID)
	mine := ownID != "" && call.To.ExtensionID == ownID
	if !g.HasIn("call.view", dept) && !mine {
		callNotFound(w, r)
		return
	}
	if !mine && !g.HasIn("call.control", dept) {
		routeutil.Forbidden(w, r)
		return
	}
	by := ownID
	if in.ExtensionID != "" && in.ExtensionID != ownID {
		id, ok := routeutil.ParseID(in.ExtensionID)
		if !ok {
			fail(w, r, "", calling.ErrExtensionNotFound)
			return
		}
		var xdept int64
		if err := h.d.Store.QueryRow(r.Context(), `SELECT department_id FROM extensions WHERE id = ?`, id).Scan(&xdept); err != nil || !g.HasIn("call.control", xdept) {
			fail(w, r, "", calling.ErrExtensionNotFound)
			return
		}
		by = in.ExtensionID
	}
	if by == "" {
		fail(w, r, "", calling.ErrExtensionNotFound)
		return
	}
	if err := h.d.PBX.Engine().Divert(r.Context(), call.ID, in.Number, by); err != nil {
		engineFailed(w, r, err)
		return
	}
	if err := h.d.Store.InTx(r.Context(), func(tx *store.Tx) error {
		return audit(r, tx, auditlog.Entry{Action: "call.diverted", TargetType: "call", TargetID: call.ID, DepartmentID: dept,
			Details: map[string]any{"number": in.Number, "extension_id": by}})
	}); err != nil {
		routeutil.Internal(w, r, "audit", err)
		return
	}
	kit.OK(w, r, nil)
}
