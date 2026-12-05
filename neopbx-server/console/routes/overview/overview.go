// Package overview holds the route of the console's start page: the
// state of the phone system as the signed-in person may see it. The link
// to Asterisk, the calls up now, the devices and whether each is
// registered, and the trunks and whether each is up. Every part follows
// the permission of its own page: devices by device.view (and one's own
// extension's devices without it), trunks by trunk.view, calls by
// call.view (and one's own calls without it).
package overview

import (
	"errors"
	"net/http"
	"strconv"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/kit"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/routeutil"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/live"
)

type handlers struct {
	d *kit.Deps
}

// Register adds the route.
func Register(d *kit.Deps) {
	if d.Calling == nil {
		return
	}
	h := &handlers{d: d}
	d.Router.Get("/api/overview", h.get, d.RequireAuth)
}

// The states of the link to Asterisk.
const (
	AsteriskOff          = "off"
	AsteriskConnected    = "connected"
	AsteriskDisconnected = "disconnected"
)

type device struct {
	ID            string `json:"id"`
	Name          string `json:"name"`
	Kind          string `json:"kind"`
	Enabled       bool   `json:"enabled"`
	ExtensionID   string `json:"extension_id"`
	Extension     string `json:"extension"`
	ExtensionName string `json:"extension_name"`
	Registered    bool   `json:"registered"`
}

type devices struct {
	// Registered and Total count the devices that are on; Items lists
	// every device, at most MaxDevices of them.
	Registered int      `json:"registered"`
	Total      int      `json:"total"`
	Items      []device `json:"items"`
}

type trunk struct {
	ID           string `json:"id"`
	Name         string `json:"name"`
	Enabled      bool   `json:"enabled"`
	State        string `json:"state"`
	Registration string `json:"registration"`
	CallsUp      int    `json:"calls_up"`
}

type answer struct {
	Asterisk string `json:"asterisk"`
	// CallsNow counts the calls up now that the person may see.
	CallsNow int `json:"calls_now"`
	// Devices is null when the person may see no device.
	Devices *devices `json:"devices"`
	// Trunks is null without trunk.view.
	Trunks *[]trunk `json:"trunks"`
}

// MaxDevices bounds the devices the overview lists.
const MaxDevices = 500

func idText(id int64) string { return strconv.FormatInt(id, 10) }

func (h *handlers) get(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()
	g := authn.Grants(r)
	out := answer{Asterisk: AsteriskOff}
	if h.d.PBX != nil {
		out.Asterisk = AsteriskDisconnected
		if h.d.PBX.Connected() {
			out.Asterisk = AsteriskConnected
		}
	}
	p := authn.From(r)
	own, hasOwn, err := calling.ExtensionOfAccount(ctx, h.d.Store, p.Account.ID)
	if err != nil {
		routeutil.Internal(w, r, "overview", err)
		return
	}
	ownID := ""
	if hasOwn {
		ownID = idText(own.ID)
	}

	if h.d.PBX != nil {
		calls, err := h.d.PBX.Calls(ctx)
		if err != nil && !errors.Is(err, engine.ErrStopped) {
			routeutil.Internal(w, r, "overview", err)
			return
		}
		for _, c := range calls {
			lc := live.CallOf(c, nil)
			if sees(g, ownID, "call.view", lc.Department(), lc.Extensions()) {
				out.CallsNow++
			}
		}
	}

	registered := h.d.PBX.Registered()
	scope := g.Scope("device.view")
	if !scope.None() || hasOwn {
		list := []calling.Device{}
		if !scope.None() {
			list, _, err = calling.ListDevices(ctx, h.d.Store, scope, 0, MaxDevices, 0)
			if err != nil {
				routeutil.Internal(w, r, "overview", err)
				return
			}
		}
		if hasOwn && !scope.Contains(own.DepartmentID) {
			mine, _, err := calling.ListDevices(ctx, h.d.Store, access.Scope{All: true}, own.ID, MaxDevices, 0)
			if err != nil {
				routeutil.Internal(w, r, "overview", err)
				return
			}
			list = append(mine, list...)
		}
		exts := map[int64]calling.Extension{}
		ds := &devices{Items: []device{}}
		for _, d := range list {
			x, ok := exts[d.ExtensionID]
			if !ok {
				if x, err = calling.GetExtension(ctx, h.d.Store, d.ExtensionID); err == nil {
					exts[d.ExtensionID] = x
				}
			}
			reg := registered[engine.EndpointPrefix+idText(d.ID)]
			if d.Enabled {
				ds.Total++
				if reg {
					ds.Registered++
				}
			}
			ds.Items = append(ds.Items, device{ID: idText(d.ID), Name: d.Name, Kind: d.Kind, Enabled: d.Enabled,
				ExtensionID: idText(d.ExtensionID), Extension: x.Number, ExtensionName: x.Name, Registered: reg && d.Enabled})
		}
		out.Devices = ds
	}

	if g.Has("trunk.view") {
		list, _, err := calling.ListTrunks(ctx, h.d.Store, g.Scope("trunk.view"), MaxDevices, 0)
		if err != nil {
			routeutil.Internal(w, r, "overview", err)
			return
		}
		var states map[string]engine.TrunkState
		if h.d.PBX != nil {
			states, _ = h.d.PBX.TrunkStates(ctx)
		}
		ts := []trunk{}
		for _, t := range list {
			id := idText(t.ID)
			row := trunk{ID: id, Name: t.Name, Enabled: t.Enabled, State: live.TrunkUnknown, CallsUp: states[id].Calls}
			switch {
			case !t.Enabled:
				row.State = "off"
			default:
				if st, ok := h.d.Live.TrunkOf(id); ok {
					row.State, row.Registration = st.State, st.Registration
				}
			}
			ts = append(ts, row)
		}
		out.Trunks = &ts
	}
	kit.OK(w, r, out)
}

// sees is livepush.Sees for a call: call.view in its department, or one's
// own extension takes part.
func sees(g *access.Grants, own, permission string, department int64, extensions []string) bool {
	for _, x := range extensions {
		if own != "" && x == own {
			return true
		}
	}
	return g.HasIn(permission, department)
}
