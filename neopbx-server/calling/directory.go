package calling

import (
	"context"
	"strings"
	"sync"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/astconf"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/logging"
	"github.com/neodeskapp/neopbx/neopbx-server/numbering"
	"github.com/neodeskapp/neopbx/neopbx-server/schedules"
)

// Directory is the engine's directory and routing data, read from the
// store. It keeps everything in memory and reads the tables again after
// a write (Store.Changed), so the engine's loop never waits for the
// database except right after a change.
type Directory struct {
	s *Store

	mu    sync.Mutex
	snap  *snapshot
	dirty bool
}

var (
	_ engine.Directory     = (*Directory)(nil)
	_ engine.RoutingSource = (*Directory)(nil)
)

// snapshot is one reading of the tables.
type snapshot struct {
	// others are the internal numbers of kinds other than extensions
	// (IVR menus, feature codes, and later ring groups and queues).
	others     map[string]engine.Ref
	extensions map[string]engine.Extension
	devices    map[string]engine.Device
	byNumber   map[string]string
	routing    *engine.Routing
	// For the configuration part.
	model partModel
}

// partModel is what the pbx.Part writes into Asterisk's configuration.
type partModel struct {
	devices    []astconf.Device
	trunks     []astconf.Trunk
	hints      []astconf.Hint
	emergency  astconf.Emergency
	fallback   astconf.InboundFallback
	extensions []engine.Extension
	engDevs    []engine.Device
}

// Directory returns the store's directory. Writes through Changed empty
// its cache.
func (s *Store) Directory() *Directory {
	s.dirOnce.Do(func() {
		s.dir = &Directory{s: s, dirty: true}
		s.OnChange(s.dir.Invalidate)
	})
	return s.dir
}

// Invalidate makes the next question read the tables again.
func (d *Directory) Invalidate() {
	d.mu.Lock()
	d.dirty = true
	d.mu.Unlock()
}

func (d *Directory) current(ctx context.Context) (*snapshot, error) {
	d.mu.Lock()
	defer d.mu.Unlock()
	if d.snap != nil && !d.dirty {
		return d.snap, nil
	}
	snap, err := d.s.load(ctx)
	if err != nil {
		if d.snap != nil {
			// Keep calling with what was known; the next question tries
			// again.
			logging.Logf("calling", "WARN: the directory could not be read again: %v", err)
			return d.snap, nil
		}
		return nil, err
	}
	d.snap, d.dirty = snap, false
	return snap, nil
}

// ResolveNumber finds the extension with a number.
func (d *Directory) ResolveNumber(ctx context.Context, number string) (engine.Destination, error) {
	snap, err := d.current(ctx)
	if err != nil {
		return engine.Destination{}, err
	}
	id, ok := snap.byNumber[number]
	if !ok {
		if ref, ok := snap.others[number]; ok {
			return engine.Destination{Kind: ref.Kind, ID: ref.ID, Number: number}, nil
		}
		return engine.Destination{}, engine.ErrUnknown
	}
	u := snap.extensions[id]
	return engine.Destination{Kind: engine.DestinationExtension, ID: u.ID, Number: number, Extension: u}, nil
}

// DeviceByResource finds a device by its endpoint name.
func (d *Directory) DeviceByResource(ctx context.Context, resource string) (engine.Device, error) {
	snap, err := d.current(ctx)
	if err != nil {
		return engine.Device{}, err
	}
	id, ok := strings.CutPrefix(resource, engine.EndpointPrefix)
	dev, found := snap.devices[id]
	if !ok || !found {
		return engine.Device{}, engine.ErrUnknown
	}
	return dev, nil
}

// Extension returns an extension.
func (d *Directory) Extension(ctx context.Context, id string) (engine.Extension, error) {
	snap, err := d.current(ctx)
	if err != nil {
		return engine.Extension{}, err
	}
	u, ok := snap.extensions[id]
	if !ok {
		return engine.Extension{}, engine.ErrUnknown
	}
	return u, nil
}

// Devices lists an extension's devices by id.
func (d *Directory) Devices(ctx context.Context, extensionID string) ([]engine.Device, error) {
	snap, err := d.current(ctx)
	if err != nil {
		return nil, err
	}
	var out []engine.Device
	for _, id := range sortedIDs(snap.devices) {
		if dev := snap.devices[id]; dev.ExtensionID == extensionID {
			out = append(out, dev)
		}
	}
	return out, nil
}

// Extensions lists the extensions that are on, by number.
func (d *Directory) Extensions(ctx context.Context) ([]engine.Extension, error) {
	snap, err := d.current(ctx)
	if err != nil {
		return nil, err
	}
	out := make([]engine.Extension, 0, len(snap.extensions))
	for _, id := range sortedIDs(snap.extensions) {
		out = append(out, snap.extensions[id])
	}
	return out, nil
}

// Routing returns the routing data.
func (d *Directory) Routing(ctx context.Context) (*engine.Routing, error) {
	snap, err := d.current(ctx)
	if err != nil {
		return nil, err
	}
	return snap.routing, nil
}

// load reads every table the engine and Asterisk need.
func (s *Store) load(ctx context.Context) (*snapshot, error) {
	ctx, cancel := context.WithTimeout(ctx, 10*time.Second)
	defer cancel()
	var snap *snapshot
	err := s.db.InSnapshot(ctx, func(tx *store.Tx) error {
		var err error
		snap, err = s.read(ctx, tx)
		return err
	})
	return snap, err
}

func (s *Store) read(ctx context.Context, q store.Querier) (*snapshot, error) {
	all := access.Scope{All: true}
	plan, err := Plan(ctx, q)
	if err != nil {
		return nil, err
	}
	areaCode, err := config(ctx, q, KeyAreaCode)
	if err != nil {
		return nil, err
	}
	multi, err := access.MultiCompany(ctx, q)
	if err != nil {
		return nil, err
	}
	snap := &snapshot{extensions: map[string]engine.Extension{}, devices: map[string]engine.Device{}, byNumber: map[string]string{},
		others: map[string]engine.Ref{}}
	r := &engine.Routing{Plan: plan, AreaCode: areaCode, MultiCompany: multi, Trunks: map[string]engine.Trunk{},
		DIDs: map[string]engine.DID{}, DepartmentEmergency: map[string]engine.EmergencyRoute{}, Hours: s.schedules}
	snap.routing = r

	// The numbers of other kinds resolve to their destination; the
	// engine's registry finds the application.
	rows, err := q.Query(ctx, `SELECT number, kind, owner_id FROM numbers WHERE kind <> ?`, KindExtension)
	if err != nil {
		return nil, err
	}
	for rows.Next() {
		var number, kind string
		var owner int64
		if err := rows.Scan(&number, &kind, &owner); err != nil {
			rows.Close()
			return nil, err
		}
		snap.others[number] = engine.Ref{Kind: engine.DestinationKind(kind), ID: idText(owner)}
	}
	rows.Close()
	if err := rows.Err(); err != nil {
		return nil, err
	}
	// The feature codes of office hours (*31*<code> and the rest).
	scheds, _, err := schedules.List(ctx, q, all, 0, 1000000, 0)
	if err != nil {
		return nil, err
	}
	for number, ref := range schedules.CodeNumbers(scheds) {
		snap.others[number] = ref
	}

	exts, _, err := ListExtensions(ctx, q, all, ExtensionFilter{}, 1000000, 0)
	if err != nil {
		return nil, err
	}
	extByID := map[int64]Extension{}
	for _, x := range exts {
		extByID[x.ID] = x
		if !x.Enabled {
			continue
		}
		u := engine.Extension{ID: idText(x.ID), Number: x.Number, Name: x.Name, DepartmentID: idText(x.DepartmentID),
			OutboundCallerID: x.OutboundCallerID, EmergencyCallerID: x.EmergencyCallerID, OutboundCalls: x.OutboundCalls,
			RingTimeout: time.Duration(x.RingSeconds) * time.Second}
		snap.extensions[u.ID] = u
		snap.byNumber[x.Number] = u.ID
		snap.model.extensions = append(snap.model.extensions, u)
	}

	emergency, err := GetEmergency(ctx, q)
	if err != nil {
		return nil, err
	}
	r.Emergency = engine.EmergencyRoute{TrunkID: emergency.TrunkID, CallerID: emergency.CallerID}
	for _, d := range emergency.Departments {
		r.DepartmentEmergency[idText(d.DepartmentID)] = engine.EmergencyRoute{TrunkID: d.TrunkID, CallerID: d.CallerID}
	}

	// Trunks with their DIDs.
	trunks, _, err := ListTrunks(ctx, q, all, 100000, 0)
	if err != nil {
		return nil, err
	}
	dids, _, err := ListDIDs(ctx, q, all, 0, 1000000, 0)
	if err != nil {
		return nil, err
	}
	didsOf := map[int64][]string{}
	for _, d := range dids {
		didsOf[d.TrunkID] = append(didsOf[d.TrunkID], d.Number)
		ed := engine.DID{Number: d.Number, TrunkID: idText(d.TrunkID), DepartmentID: idText(d.DepartmentID), Hours: d.OfficeHours.Engine()}
		if d.Destination != nil {
			ed.Destination = engine.Ref{Kind: engine.DestinationKind(d.Destination.Kind), ID: d.Destination.ID}
		}
		r.DIDs[d.Number] = ed
	}
	formats := map[string]numbering.Format{}
	for _, t := range trunks {
		password, err := s.TrunkPassword(t)
		if err != nil {
			logging.Logf("calling", "WARN: trunk %d is left out: its password does not open with this server's secret", t.ID)
			continue
		}
		at, profile, err := TrunkConfig(t, password, didsOf[t.ID])
		if err != nil {
			logging.Logf("calling", "WARN: trunk %d is left out: %v", t.ID, err)
			continue
		}
		et := engine.Trunk{
			ID: idText(t.ID), Name: t.Name, Enabled: t.Enabled, Inbound: t.Inbound, Outbound: t.Outbound,
			CallLimit: t.CallLimit, Departments: map[string]int{}, MainNumber: t.MainNumber, Numbers: didsOf[t.ID],
			Domain: orDefault(at.FromDomain, at.Host), NetworkHeader: profile.NetworkHeader,
			CallerIDFormat: profile.CallerIDFormat, DialFormat: profile.DialFormat, InboundFormat: profile.InboundFormat,
			InboundSource: profile.InboundSource, InboundHeader: profile.InboundHeader,
		}
		if et.CallLimit == 0 {
			et.CallLimit = profile.CallLimit
		}
		if et.MainNumber == "" && len(et.Numbers) > 0 {
			et.MainNumber = et.Numbers[0]
		}
		if t.DefaultDestination != nil {
			et.Default = engine.Ref{Kind: engine.DestinationKind(t.DefaultDestination.Kind), ID: t.DefaultDestination.ID}
		}
		for _, d := range t.Departments {
			et.Departments[idText(d.DepartmentID)] = d.CallLimit
		}
		r.Trunks[et.ID] = et
		formats[et.ID] = profile.CallerIDFormat
		if t.Enabled {
			snap.model.trunks = append(snap.model.trunks, at)
		}
	}
	format := func(trunkID, e164 string) string {
		if e164 == "" {
			return ""
		}
		return plan.Format(e164, formats[trunkID])
	}
	enabledTrunk := func(id string) string {
		if t, ok := r.Trunks[id]; ok && t.Enabled {
			return id
		}
		return ""
	}

	// Devices, with the emergency route the failsafe takes for each.
	devs, _, err := ListDevices(ctx, q, all, 0, 1000000, 0)
	if err != nil {
		return nil, err
	}
	hints := map[int64]*astconf.Hint{}
	serverTrunk := enabledTrunk(emergency.TrunkID)
	for _, d := range devs {
		x, ok := extByID[d.ExtensionID]
		if !ok || !x.Enabled || !d.Enabled {
			continue
		}
		id := idText(d.ID)
		ed := engine.Device{ID: id, ExtensionID: idText(x.ID), Name: d.Name, EmergencyCallerID: d.EmergencyCallerID}
		snap.devices[id] = ed
		snap.model.engDevs = append(snap.model.engDevs, ed)
		password, err := s.RevealPassword(d)
		if err != nil {
			logging.Logf("calling", "WARN: device %d is left out: its password does not open with this server's secret", d.ID)
			continue
		}
		route := r.Emergency
		if dr, ok := r.DepartmentEmergency[idText(x.DepartmentID)]; ok {
			if dr.TrunkID != "" {
				route.TrunkID = dr.TrunkID
			}
			if dr.CallerID != "" {
				route.CallerID = dr.CallerID
			}
		}
		ad := astconf.Device{
			ID: id, Extension: x.Number, DisplayName: x.Name, Password: password, Transport: astconf.Transport(d.Transport),
			Codecs: []string{"g722", "alaw", "ulaw"},
		}
		if d.Transport == string(astconf.TransportWS) {
			ad.WebRTC = true
			ad.Codecs = []string{"opus", "g722", "alaw", "ulaw"}
		}
		if serverTrunk != "" {
			trunk := serverTrunk
			if t := enabledTrunk(route.TrunkID); t != "" && t != serverTrunk {
				ad.EmergencyTrunkID, trunk = t, t
			}
			cid := d.EmergencyCallerID
			if cid == "" {
				cid = x.EmergencyCallerID
			}
			if cid == "" {
				cid = route.CallerID
			}
			ad.EmergencyCallerID = format(trunk, cid)
		}
		snap.model.devices = append(snap.model.devices, ad)
		h := hints[x.ID]
		if h == nil {
			h = &astconf.Hint{Extension: x.Number}
			hints[x.ID] = h
		}
		if len(h.DeviceIDs) < astconf.MaxRingDevices {
			h.DeviceIDs = append(h.DeviceIDs, id)
		}
	}
	for _, x := range exts {
		if h := hints[x.ID]; h != nil {
			snap.model.hints = append(snap.model.hints, *h)
		}
	}
	snap.model.emergency = astconf.Emergency{Countries: []string{plan.Country}, Aliases: plan.EmergencyAliases()}
	if serverTrunk != "" && emergency.CallerID != "" {
		snap.model.emergency.TrunkID = serverTrunk
		snap.model.emergency.CallerID = format(serverTrunk, emergency.CallerID)
	}
	if fb, err := config(ctx, q, KeyFallbackExtension); err != nil {
		return nil, err
	} else if id, ok := parseID(fb); ok {
		if h := hints[id]; h != nil {
			snap.model.fallback = astconf.InboundFallback{DeviceIDs: append([]string(nil), h.DeviceIDs...)}
		}
	}

	// Rules, blocks and refused ranges.
	inbound, _, err := ListInboundRules(ctx, q, all, 0, 1000000, 0)
	if err != nil {
		return nil, err
	}
	didNumber := map[int64]string{}
	for _, d := range dids {
		didNumber[d.ID] = d.Number
	}
	for _, rule := range inbound {
		r.Inbound = append(r.Inbound, engine.InboundRule{ID: idText(rule.ID), DID: didNumber[rule.DIDID], Pattern: rule.CallerPattern,
			Hours: rule.OfficeHours.Engine(), Destination: engine.Ref{Kind: engine.DestinationKind(rule.Destination.Kind), ID: rule.Destination.ID}})
	}
	outbound, _, err := ListOutboundRules(ctx, q, all, 100000, 0)
	if err != nil {
		return nil, err
	}
	for _, rule := range outbound {
		er := engine.OutboundRule{ID: idText(rule.ID), Prefix: rule.Prefix, MinLength: rule.MinLength, MaxLength: rule.MaxLength,
			Extensions: rule.Extensions, StripDigits: rule.StripDigits, Prepend: rule.Prepend, TrunkIDs: rule.TrunkIDs}
		if rule.DepartmentID != nil {
			er.DepartmentID = idText(*rule.DepartmentID)
		}
		r.Outbound = append(r.Outbound, er)
	}
	blocks, _, err := ListBlockedNumbers(ctx, q, all, 1000000, 0)
	if err != nil {
		return nil, err
	}
	for _, b := range blocks {
		eb := engine.Block{Pattern: b.Pattern, Direction: b.Direction}
		if b.DepartmentID != nil {
			eb.DepartmentID = idText(*b.DepartmentID)
		}
		r.Blocked = append(r.Blocked, eb)
	}
	ranges, _, err := ListRefusedRanges(ctx, q, 100000, 0)
	if err != nil {
		return nil, err
	}
	for _, rr := range ranges {
		r.Refused = append(r.Refused, rr.Prefix)
	}
	return snap, nil
}

func sortedIDs[V any](m map[string]V) []string {
	out := make([]string, 0, len(m))
	for k := range m {
		out = append(out, k)
	}
	// Ids are digits: shorter first, then by text, which is numeric order.
	for i := 1; i < len(out); i++ {
		for j := i; j > 0 && (len(out[j]) < len(out[j-1]) || len(out[j]) == len(out[j-1]) && out[j] < out[j-1]); j-- {
			out[j], out[j-1] = out[j-1], out[j]
		}
	}
	return out
}
