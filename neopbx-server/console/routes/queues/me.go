package queues

import (
	"net/http"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/auditlog"
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/kit"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/routeutil"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/queues/queuestore"
)

// An agent's own queues need no permission: a person sees the queues their
// extension is an agent of, logs in and out of them and takes a break.

// own is the signed-in account's extension; without one the request is
// refused with queue_no_extension.
func (h *handlers) own(w http.ResponseWriter, r *http.Request) (calling.Extension, bool) {
	p := authn.From(r)
	if p != nil {
		x, found, err := calling.ExtensionOfAccount(r.Context(), h.d.Store, p.Account.ID)
		if err != nil {
			routeutil.Internal(w, r, "extension", err)
			return x, false
		}
		if found {
			return x, true
		}
	}
	fail(w, r, "", queuestore.ErrNoExtension)
	return calling.Extension{}, false
}

// myQueue is one queue of the signed-in agent. state and waiting are null
// while the call engine does not run.
type myQueue struct {
	QueueID  string  `json:"queue_id"`
	Number   string  `json:"number"`
	Name     string  `json:"name"`
	Skill    int     `json:"skill"`
	LoggedIn bool    `json:"logged_in"`
	State    *string `json:"state"`
	Waiting  *int    `json:"waiting"`
}

func (h *handlers) myList(r *http.Request, ext int64, limit, offset int) ([]myQueue, int, error) {
	list, total, err := queuestore.List(r.Context(), h.d.Store, access.Scope{All: true},
		queuestore.Filter{ExtensionID: ext}, limit, offset)
	if err != nil {
		return nil, 0, err
	}
	live, _ := h.s.Manager.AgentQueues(r.Context(), idText(ext))
	out := []myQueue{}
	for _, x := range list {
		q := myQueue{QueueID: idText(x.ID), Number: x.Number, Name: x.Name}
		for _, a := range x.Agents {
			if a.ExtensionID == ext {
				q.Skill, q.LoggedIn = a.Skill, a.LoggedIn
			}
		}
		if l, ok := live[q.QueueID]; ok {
			st, n := string(l.State), l.Waiting
			q.State, q.Waiting = &st, &n
		}
		out = append(out, q)
	}
	return out, total, nil
}

func (h *handlers) myQueues(w http.ResponseWriter, r *http.Request) {
	limit, offset, ok := kit.PageParams(w, r, 50, 500)
	if !ok {
		return
	}
	x, ok := h.own(w, r)
	if !ok {
		return
	}
	items, total, err := h.myList(r, x.ID, limit, offset)
	if err != nil {
		routeutil.Internal(w, r, "list", err)
		return
	}
	kit.OK(w, r, kit.Page[myQueue]{Items: items, Total: total, Limit: limit, Offset: offset})
}

func (h *handlers) setMyQueue(w http.ResponseWriter, r *http.Request) {
	x, ok := h.own(w, r)
	if !ok {
		return
	}
	id, ok := pathID(w, r, "id", queuestore.ErrNotAnAgent)
	if !ok {
		return
	}
	var in loginIn
	if !kit.Bind(w, r, &in) {
		return
	}
	if in.LoggedIn == nil {
		routeutil.Fail(w, r, http.StatusBadRequest, "api_errors.invalid_body", "invalid_body")
		return
	}
	if !h.login(w, r, id, x.ID, *in.LoggedIn, "self") {
		return
	}
	items, _, err := h.myList(r, x.ID, 1000, 0)
	if err != nil {
		routeutil.Internal(w, r, "list", err)
		return
	}
	for _, q := range items {
		if q.QueueID == idText(id) {
			kit.OK(w, r, q)
			return
		}
	}
	fail(w, r, "", queuestore.ErrNotAnAgent)
}

// agent is the signed-in agent's state across their queues.
type agent struct {
	ExtensionID    string      `json:"extension_id"`
	Queues         int         `json:"queues"`
	LoggedInQueues int         `json:"logged_in_queues"`
	OnBreak        bool        `json:"on_break"`
	BreakStartedAt *httpx.Time `json:"break_started_at"`
}

func (h *handlers) agentOf(r *http.Request, ext int64) (agent, error) {
	out := agent{ExtensionID: idText(ext)}
	items, total, err := h.myList(r, ext, 1000, 0)
	if err != nil {
		return out, err
	}
	out.Queues = total
	for _, q := range items {
		if q.LoggedIn {
			out.LoggedInQueues++
		}
	}
	out.BreakStartedAt, err = queuestore.Break(r.Context(), h.d.Store, ext)
	out.OnBreak = out.BreakStartedAt != nil
	return out, err
}

func (h *handlers) myAgent(w http.ResponseWriter, r *http.Request) {
	x, ok := h.own(w, r)
	if !ok {
		return
	}
	a, err := h.agentOf(r, x.ID)
	if err != nil {
		routeutil.Internal(w, r, "agent", err)
		return
	}
	kit.OK(w, r, a)
}

type agentChange struct {
	OnBreak  *bool `json:"on_break"`
	LoggedIn *bool `json:"logged_in"`
}

// setMyAgent starts or ends a break, and logs into or out of every queue.
func (h *handlers) setMyAgent(w http.ResponseWriter, r *http.Request) {
	x, ok := h.own(w, r)
	if !ok {
		return
	}
	var in agentChange
	if !kit.Bind(w, r, &in) {
		return
	}
	if in.OnBreak == nil && in.LoggedIn == nil {
		routeutil.Fail(w, r, http.StatusBadRequest, "api_errors.invalid_body", "invalid_body")
		return
	}
	if in.LoggedIn != nil && !h.login(w, r, 0, x.ID, *in.LoggedIn, "self") {
		return
	}
	if in.OnBreak != nil && !h.write(w, r, "break", func(tx *store.Tx) error {
		changed, err := h.s.Store.SetBreak(r.Context(), tx, x.ID, *in.OnBreak)
		if err != nil || !changed {
			return err
		}
		e := auditlog.Entry{TargetType: "extension", TargetID: idText(x.ID), DepartmentID: x.DepartmentID}
		if *in.OnBreak {
			e.Action = "queue.break_started"
		} else {
			e.Action = "queue.break_ended"
		}
		return audit(r, tx, e)
	}) {
		return
	}
	a, err := h.agentOf(r, x.ID)
	if err != nil {
		routeutil.Internal(w, r, "agent", err)
		return
	}
	kit.OK(w, r, a)
}
