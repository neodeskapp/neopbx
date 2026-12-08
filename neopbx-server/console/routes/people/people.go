// Package people holds the routes of the People page: each account with its
// extension, its devices and whether calls reach it right now
// (GET /api/people), and one person (GET /api/people/{id}).
//
// The answer joins what the separate routes answer, each part under the
// permission of its own route, so the page shows nobody more than the old
// pages did: the account under account.view (as GET /api/users), the
// extension under extension.view in its department (GET /api/extensions),
// the devices and their registration under device.view there
// (GET /api/devices, GET /api/devices/registrations), the direct numbers
// under number.view (GET /api/dids), the status under the presence
// directory (GET /api/presence) and the voicemail box under voicemail.view
// (GET /api/voicemail/boxes). A part the caller may not see is left out,
// and the reach is "unknown" when it would need such a part.
// docs/people.md describes the page.
package people

import (
	"context"
	"database/sql"
	"errors"
	"net/http"
	"sort"
	"strings"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/kit"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/routeutil"
	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
	"github.com/neodeskapp/neopbx/neopbx-server/presence"
)

// The reach of a person: whether a call to them rings somewhere now.
const (
	// ReachReachable: at least one device of the extension is registered.
	ReachReachable = "reachable"
	// ReachUnreachable: the extension has devices and none is registered.
	ReachUnreachable = "unreachable"
	// ReachNoDevice: the extension has no device that is on.
	ReachNoDevice = "no_device"
	// ReachNoExtension: the caller sees no extension of the person.
	ReachNoExtension = "no_extension"
	// ReachExtensionOff: the extension is switched off.
	ReachExtensionOff = "extension_off"
	// ReachDisabled: the account is disabled.
	ReachDisabled = "disabled"
	// ReachUnknown: the caller may not see the devices, or the server has
	// no connection to the phone engine.
	ReachUnknown = "unknown"
)

type handlers struct {
	d *kit.Deps
}

// Register adds the group's routes.
func Register(d *kit.Deps) {
	h := &handlers{d: d}
	d.Router.Get("/api/people", h.list, d.RequirePermission("account.view"))
	d.Router.Get("/api/people/{id}", h.get, d.RequirePermission("account.view"))
}

// Extension is the part of a person's extension the page shows.
type Extension struct {
	ID               string `json:"id"`
	Number           string `json:"number"`
	Name             string `json:"name"`
	DepartmentID     string `json:"department_id"`
	DepartmentName   string `json:"department_name"`
	Enabled          bool   `json:"enabled"`
	OutboundCallerID string `json:"outbound_caller_id"`
}

// Device is one device of the extension with its registration.
type Device struct {
	ID         string `json:"id"`
	Name       string `json:"name"`
	Kind       string `json:"kind"`
	ClientKind string `json:"client_kind"`
	Enabled    bool   `json:"enabled"`
	// State is online, offline or unknown (no connection to the engine).
	State      string      `json:"state"`
	LastSeenAt *httpx.Time `json:"last_seen_at"`
}

// Presence is the status and the line of the extension.
type Presence struct {
	Status        string `json:"status"`
	StatusMessage string `json:"status_message"`
	Line          string `json:"line"`
}

// Person is one row of the People page.
type Person struct {
	User routeutil.User `json:"user"`
	// Extension is nil when the person has none the caller may see.
	Extension *Extension `json:"extension"`
	// Devices is nil when the caller may not see the extension's devices.
	Devices []Device `json:"devices"`
	// DirectNumbers are the numbers (DIDs) that lead to the extension,
	// nil when the caller may not see numbers.
	DirectNumbers []string `json:"direct_numbers"`
	// Presence is nil outside the caller's presence directory.
	Presence *Presence `json:"presence"`
	// VoicemailBoxID is the extension's box, "" when it has none or the
	// caller may not see it.
	VoicemailBoxID string `json:"voicemail_box_id"`
	Reach          string `json:"reach"`
}

// Counts are the people of a list per reach, before the reach filter.
type Counts struct {
	Everyone    int `json:"everyone"`
	Reachable   int `json:"reachable"`
	Unreachable int `json:"unreachable"`
	NoDevice    int `json:"no_device"`
}

// Page is the answer of GET /api/people.
type Page struct {
	Items  []Person `json:"items"`
	Total  int      `json:"total"`
	Limit  int      `json:"limit"`
	Offset int      `json:"offset"`
	Counts Counts   `json:"counts"`
	// Engine is off, connected or disconnected: whether the registrations
	// are known.
	Engine string `json:"engine"`
}

// world is what one answer needs of the whole server, read once.
type world struct {
	g        *access.Grants
	engine   string
	online   map[string]bool
	presence map[int64]presence.Entry
	numbers  map[int64][]string
	depts    map[int64]string
}

func (h *handlers) world(ctx context.Context, r *http.Request) (*world, error) {
	g := authn.Grants(r)
	w := &world{g: g, numbers: map[int64][]string{}, depts: map[int64]string{}}
	var err error
	if w.engine, w.online, err = EngineState(h.d.PBX); err != nil {
		return nil, err
	}
	if h.d.Presence != nil {
		items, _, err := h.d.Presence.List(ctx, g, presence.Filter{}, 1<<30, 0)
		if err != nil {
			return nil, err
		}
		w.presence = make(map[int64]presence.Entry, len(items))
		for _, e := range items {
			w.presence[e.ExtensionID] = e
		}
	}
	if scope := g.Scope("number.view"); !scope.None() {
		dids, _, err := calling.ListDIDsBy(ctx, h.d.Store, scope, calling.DIDFilter{}, 1<<30, 0)
		if err != nil {
			return nil, err
		}
		for _, d := range dids {
			if d.Destination != nil && d.Destination.Kind == calling.KindExtension {
				if id, ok := routeutil.ParseID(d.Destination.ID); ok {
					w.numbers[id] = append(w.numbers[id], d.Number)
				}
			}
		}
	}
	rows, err := h.d.Store.Query(ctx, `SELECT id, name FROM departments`)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	for rows.Next() {
		var id int64
		var name string
		if err := rows.Scan(&id, &name); err != nil {
			return nil, err
		}
		w.depts[id] = name
	}
	return w, rows.Err()
}

// person builds the row of one account the caller may see.
func (h *handlers) person(ctx context.Context, r *http.Request, w *world, a authn.Account) (Person, error) {
	u, err := routeutil.UserOf(ctx, r, h.d.Store, a)
	if err != nil {
		return Person{}, err
	}
	p := Person{User: u, Reach: ReachUnknown}
	if a.Status == "disabled" {
		p.Reach = ReachDisabled
	}
	if w.g.Scope("extension.view").None() {
		return p, nil
	}
	x, found, err := calling.ExtensionOfAccount(ctx, h.d.Store, a.ID)
	if err != nil {
		return p, err
	}
	if !found || !w.g.HasIn("extension.view", x.DepartmentID) {
		// As GET /api/extensions?account_id= answers: an extension
		// outside the scope is not there
		if p.Reach != ReachDisabled {
			p.Reach = ReachNoExtension
		}
		return p, nil
	}
	p.Extension = &Extension{ID: routeutil.IDText(x.ID), Number: x.Number, Name: x.Name,
		DepartmentID: routeutil.IDText(x.DepartmentID), DepartmentName: w.depts[x.DepartmentID],
		Enabled: x.Enabled, OutboundCallerID: x.OutboundCallerID}
	if w.g.HasIn("number.view", x.DepartmentID) {
		p.DirectNumbers = append([]string{}, w.numbers[x.ID]...)
		sort.Strings(p.DirectNumbers)
	}
	if e, ok := w.presence[x.ID]; ok {
		p.Presence = &Presence{Status: e.Status, StatusMessage: e.StatusMessage, Line: e.Line}
	}
	if w.g.HasIn("voicemail.view", x.DepartmentID) {
		var id int64
		err := h.d.Store.QueryRow(ctx, `SELECT id FROM voicemail_boxes WHERE extension_id = ?`, x.ID).Scan(&id)
		if err != nil && !errors.Is(err, sql.ErrNoRows) {
			return p, err
		}
		if id != 0 {
			p.VoicemailBoxID = routeutil.IDText(id)
		}
	}
	if !w.g.HasIn("device.view", x.DepartmentID) {
		return p, nil
	}
	devices, _, err := calling.ListDevices(ctx, h.d.Store, access.Scope{All: true}, x.ID, 1000, 0)
	if err != nil {
		return p, err
	}
	p.Devices = make([]Device, 0, len(devices))
	on, any := 0, 0
	for _, d := range devices {
		state := "unknown"
		if w.engine == "connected" {
			state = "offline"
			if w.online[d.Username] {
				state = "online"
			}
		}
		p.Devices = append(p.Devices, Device{ID: routeutil.IDText(d.ID), Name: d.Name, Kind: d.Kind,
			ClientKind: d.ClientKind, Enabled: d.Enabled, State: state, LastSeenAt: d.LastSeenAt})
		if d.Enabled {
			any++
			if state == "online" {
				on++
			}
		}
	}
	p.Reach = ReachOf(p.Reach == ReachDisabled, x.Enabled, any, on, w.engine)
	return p, nil
}

// EngineState says whether the devices' registrations are known: "off"
// without a link to Asterisk, "disconnected" while the link is down and
// "connected" with the endpoints that are registered now.
func EngineState(p *pbx.Service) (string, map[string]bool, error) {
	_, connected, err := p.Registered(nil)
	switch {
	case errors.Is(err, pbx.ErrOff):
		return "off", nil, nil
	case err != nil:
		return "", nil, err
	case connected:
		return "connected", p.RegisteredEndpoints(), nil
	default:
		return "disconnected", nil, nil
	}
}

// ReachOf is the rule of a person's reach, from the account, the
// extension, the number of its devices that are on and of those that are
// registered, and the engine's state (EngineState). The People page and
// Admin Home both use it.
func ReachOf(disabled, extensionEnabled bool, devicesOn, devicesOnline int, engine string) string {
	switch {
	case disabled:
		return ReachDisabled
	case !extensionEnabled:
		return ReachExtensionOff
	case devicesOn == 0:
		return ReachNoDevice
	case engine != "connected":
		return ReachUnknown
	case devicesOnline > 0:
		return ReachReachable
	default:
		return ReachUnreachable
	}
}

func (h *handlers) list(w http.ResponseWriter, r *http.Request) {
	limit, offset, ok := kit.PageParams(w, r, 50, 500)
	if !ok {
		return
	}
	q := r.URL.Query()
	reach := q.Get("reach")
	switch reach {
	case "", ReachReachable, ReachUnreachable, ReachNoDevice:
	default:
		routeutil.Fail(w, r, http.StatusBadRequest, "api_errors.filter_invalid", "filter_invalid")
		return
	}
	ctx := r.Context()
	g := authn.Grants(r)
	scope := g.Scope("account.view")
	out := Page{Items: []Person{}, Limit: limit, Offset: offset, Engine: "off"}
	conds, args := []string{}, []any{}
	if !scope.All {
		cond, a := scope.SQL("m.department_id")
		conds = append(conds, `a.id IN (SELECT m.account_id FROM memberships m WHERE `+cond+`)`)
		args = append(args, a...)
	}
	if dept := q.Get("department_id"); dept != "" {
		id, ok := routeutil.ParseID(dept)
		if !ok || !scope.Contains(id) {
			kit.OK(w, r, out)
			return
		}
		conds = append(conds, `a.id IN (SELECT account_id FROM memberships WHERE department_id = ?)`)
		args = append(args, id)
	}
	if s := q.Get("status"); s != "" {
		conds = append(conds, `a.status = ?`)
		args = append(args, s)
	}
	text := strings.ToLower(strings.TrimSpace(q.Get("q")))
	where := "1=1"
	if len(conds) > 0 {
		where = strings.Join(conds, " AND ")
	}
	rows, err := h.d.Store.Query(ctx, `SELECT a.id FROM accounts a WHERE `+where+
		` ORDER BY lower(a.first_name || ' ' || a.last_name), a.username`, args...)
	if err != nil {
		routeutil.Internal(w, r, "list", err)
		return
	}
	var ids []int64
	for rows.Next() {
		var id int64
		if err := rows.Scan(&id); err != nil {
			rows.Close()
			routeutil.Internal(w, r, "list", err)
			return
		}
		ids = append(ids, id)
	}
	rows.Close()
	wd, err := h.world(ctx, r)
	if err != nil {
		routeutil.Internal(w, r, "people", err)
		return
	}
	out.Engine = wd.engine
	matched := []Person{}
	for _, id := range ids {
		a, found, err := authn.GetAccount(ctx, h.d.Store, id)
		if err != nil {
			routeutil.Internal(w, r, "read", err)
			return
		}
		if !found {
			continue
		}
		p, err := h.person(ctx, r, wd, a)
		if err != nil {
			routeutil.Internal(w, r, "person", err)
			return
		}
		if text != "" && !matches(p, text) {
			continue
		}
		out.Counts.Everyone++
		switch p.Reach {
		case ReachReachable:
			out.Counts.Reachable++
		case ReachUnreachable:
			out.Counts.Unreachable++
		case ReachNoDevice:
			out.Counts.NoDevice++
		}
		if reach != "" && p.Reach != reach {
			continue
		}
		matched = append(matched, p)
	}
	out.Total = len(matched)
	if offset < len(matched) {
		end := min(offset+limit, len(matched))
		out.Items = matched[offset:end]
	}
	kit.OK(w, r, out)
}

// matches says whether a person matches the search: the name, the
// username, the address, the extension's number or a direct number. A
// direct number matches by its digits when the search is written as a
// number ("+49 30 23125-201", "(030) 23125201"); digits inside a word, such
// as a username's, do not.
func matches(p Person, text string) bool {
	u := p.User
	for _, s := range []string{u.DisplayName, u.FirstName + " " + u.LastName, u.Username, u.Email} {
		if strings.Contains(strings.ToLower(s), text) {
			return true
		}
	}
	if p.Extension != nil && strings.Contains(p.Extension.Number, text) {
		return true
	}
	digits, ok := numberDigits(text)
	if !ok {
		return false
	}
	for _, n := range p.DirectNumbers {
		if d, _ := numberDigits(n); strings.Contains(d, digits) {
			return true
		}
	}
	return false
}

// numberDigits gives the digits of text when text is written as a phone
// number: digits with spaces, dashes, dots, slashes, brackets and a leading
// plus, and at least one digit.
func numberDigits(text string) (string, bool) {
	var b strings.Builder
	for i, r := range text {
		switch {
		case r >= '0' && r <= '9':
			b.WriteRune(r)
		case r == '+' && i == 0, r == ' ', r == '-', r == '.', r == '/', r == '(', r == ')':
		default:
			return "", false
		}
	}
	return b.String(), b.Len() > 0
}

func (h *handlers) get(w http.ResponseWriter, r *http.Request) {
	id, ok := routeutil.ID(w, r, "id", "api_errors.account_not_found", "account_not_found")
	if !ok {
		return
	}
	ctx := r.Context()
	a, found, err := authn.GetAccount(ctx, h.d.Store, id)
	if err != nil {
		routeutil.Internal(w, r, "read", err)
		return
	}
	g := authn.Grants(r)
	see := false
	if found {
		if see, err = routeutil.Reaches(ctx, h.d.Store, g, "account.view", id); err != nil {
			routeutil.Internal(w, r, "scope", err)
			return
		}
	}
	if !found || !see && id != g.AccountID {
		routeutil.Fail(w, r, http.StatusNotFound, "api_errors.account_not_found", "account_not_found")
		return
	}
	wd, err := h.world(ctx, r)
	if err != nil {
		routeutil.Internal(w, r, "people", err)
		return
	}
	p, err := h.person(ctx, r, wd, a)
	if err != nil {
		routeutil.Internal(w, r, "person", err)
		return
	}
	kit.OK(w, r, p)
}
