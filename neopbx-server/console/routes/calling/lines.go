package calling

import (
	"context"
	"net"
	"net/http"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/astconf"
	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/auditlog"
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/kit"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/routeutil"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/eventlog"
	"github.com/neodeskapp/neopbx/neopbx-server/lines"
	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
)

// The routes of the Lines pages (docs/lines.md): the state of every line
// a person sees in one answer, a line's connection test and what
// happened to it lately. The states come from package lines, as a
// trunk's status and the admin home read them.
func (h *handlers) registerLines() {
	d := h.d
	d.Router.Get("/api/trunks/states", h.trunkStates, d.RequirePermission("trunk.view"))
	d.Router.Post("/api/trunks/{id}/test", h.testTrunk, d.RequirePermission("trunk.edit"))
	d.Router.Get("/api/trunks/{id}/history", h.trunkHistory, d.RequirePermission("trunk.view"))
}

func (h *handlers) lineReader() lines.Reader { return lines.Reader{PBX: h.d.PBX, Live: h.d.Live} }

// trunkStates answers the state of each trunk the person sees, as GET
// /api/trunks lists them.
func (h *handlers) trunkStates(w http.ResponseWriter, r *http.Request) {
	limit, offset, ok := kit.PageParams(w, r, 500, 500)
	if !ok {
		return
	}
	items, total, err := calling.ListTrunks(r.Context(), h.d.Store, authn.Grants(r).Scope("trunk.view"), limit, offset)
	if err != nil {
		routeutil.Internal(w, r, "list", err)
		return
	}
	kit.OK(w, r, page(h.lineReader().All(items), total, limit, offset))
}

// trunkTest is what a connection test found, with the line's address and
// its state afterwards.
type trunkTest struct {
	lines.Result
	Host      string      `json:"host"`
	Port      int         `json:"port"`
	Transport string      `json:"transport"`
	State     lines.State `json:"state"`
}

// testTrunk tries a line's connection: the phone engine, the line being
// on, its provider's address, then the sign-in (sent again now) or
// whether the provider answers. It waits for the provider up to
// lines.TestWait and names the first thing that failed.
func (h *handlers) testTrunk(w http.ResponseWriter, r *http.Request) {
	t, ok := h.trunk(w, r, "trunk.edit")
	if !ok {
		return
	}
	at, err := lineAddress(t)
	if err != nil {
		fail(w, r, "config", err)
		return
	}
	rd := h.lineReader()
	name := "trk-" + idText(t.ID)
	probe := lines.Probe{
		Engine: rd.Engine(), Enabled: t.Enabled, Registers: at.Mode != astconf.TrunkAddress, Host: at.Host,
		Resolve: func(ctx context.Context, host string) error {
			_, err := net.DefaultResolver.LookupHost(ctx, host)
			return err
		},
		Register: func(ctx context.Context) error { return h.d.PBX.RefreshRegistration(ctx, name) },
		Read: func(ctx context.Context) (pbx.Registration, error) {
			regs, err := h.d.PBX.TrunkRegistrations(ctx, []string{name})
			return regs[name], err
		},
	}
	ctx, cancel := context.WithTimeout(r.Context(), lines.TestWait+10*time.Second)
	defer cancel()
	res, err := lines.Test(ctx, probe)
	if err != nil {
		routeutil.Internal(w, r, "test", err)
		return
	}
	if err := h.d.Store.InTx(r.Context(), func(tx *store.Tx) error {
		return audit(r, tx, auditlog.Entry{Action: "trunk.connection_tested", TargetType: "trunk", TargetID: idText(t.ID),
			Details: map[string]any{"name": t.Name, "result": res.Result}})
	}); err != nil {
		routeutil.Internal(w, r, "audit", err)
		return
	}
	kit.OK(w, r, trunkTest{Result: res, Host: at.Host, Port: at.Port, Transport: string(at.Transport), State: rd.Of(t)})
}

// addressPassword stands in for a line's password where only its address
// is wanted: a provider's template refuses to build a line without one, and
// the address does not depend on it.
const addressPassword = "address-only"

// lineAddress is the line as Asterisk gets it, for its address, mode and
// transport; the password in it is not the line's.
func lineAddress(t calling.Trunk) (astconf.Trunk, error) {
	at, _, err := calling.TrunkConfig(t, addressPassword, nil)
	return at, err
}

// trunkEvent is one change of a line's state the event log holds.
type trunkEvent struct {
	At httpx.Time `json:"at"`
	// State is up or down.
	State string `json:"state"`
	// Registration is Asterisk's word for the sign-in then.
	Registration string `json:"registration"`
}

// trunkHistory answers the line's changes of state, newest first.
func (h *handlers) trunkHistory(w http.ResponseWriter, r *http.Request) {
	t, ok := h.trunk(w, r, "trunk.view")
	if !ok {
		return
	}
	limit, offset, ok := kit.PageParams(w, r, 10, 100)
	if !ok {
		return
	}
	f := eventlog.Filter{Codes: []string{eventlog.CodeTrunkUp, eventlog.CodeTrunkDown}, DetailKey: "trunk_id", DetailValue: idText(t.ID)}
	list, total, err := eventlog.List(r.Context(), h.d.Store, f, limit, offset)
	if err != nil {
		routeutil.Internal(w, r, "history", err)
		return
	}
	items := make([]trunkEvent, 0, len(list))
	for _, e := range list {
		state := lines.StateDown
		if e.Code == eventlog.CodeTrunkUp {
			state = lines.StateUp
		}
		items = append(items, trunkEvent{At: e.At, State: state, Registration: e.Details["registration"]})
	}
	kit.OK(w, r, page(items, total, limit, offset))
}
