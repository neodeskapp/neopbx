//go:build browsercalls

package browsercalls

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"net"
	"net/http"
	"sync"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calls"
	"github.com/neodeskapp/neopbx/neopbx-server/calls/sandbox"
	"github.com/neodeskapp/neopbx/neopbx-server/console/sipws"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/phonefarm"
)

// control is the small HTTP API the specs use for what happens outside
// the browser: the phones of the farm, their audio checks, the engine's
// state, and breaking the browser's socket. Every step waits for its
// condition up to stepTimeout and answers 409 with what went wrong.
type control struct {
	pbx   *calls.PBX
	proxy *sipws.Proxy

	mu    sync.Mutex
	calls map[string]*phonefarm.Call
	n     int
	// joined holds the offline devices a spec registered; idle registers
	// only these of them again.
	joined map[string]bool
}

const stepTimeout = 20 * time.Second

func startControl(t *testing.T, sb *sandbox.Sandbox, pbx *calls.PBX, proxy *sipws.Proxy) string {
	t.Helper()
	c := &control{pbx: pbx, proxy: proxy, calls: map[string]*phonefarm.Call{}, joined: map[string]bool{}}
	mux := http.NewServeMux()
	mux.HandleFunc("GET /phones/{dev}/tone", c.tone)
	mux.HandleFunc("POST /phones/{dev}/dial", c.dial)
	mux.HandleFunc("POST /phones/{dev}/wait-call", c.waitCall)
	mux.HandleFunc("POST /calls/{call}/{action}", c.act)
	mux.HandleFunc("POST /sockets/drop", c.drop)
	mux.HandleFunc("GET /devices/{dev}/state", c.deviceState)
	mux.HandleFunc("POST /idle", c.idle)
	mux.HandleFunc("POST /asterisk", c.cli)
	mux.HandleFunc("POST /phones/{dev}/register", c.register)
	mux.HandleFunc("POST /phones/{dev}/unregister", c.unregister)
	mux.HandleFunc("GET /own-calls/{ext}", c.ownCalls)
	mux.HandleFunc("POST /own-calls/{ext}/move", c.move)
	ln, err := net.Listen("tcp", net.JoinHostPort(sb.IP, "0"))
	if err != nil {
		t.Fatal(err)
	}
	hs := &http.Server{Handler: mux, ReadHeaderTimeout: 10 * time.Second}
	go func() { _ = hs.Serve(ln) }()
	t.Cleanup(func() { _ = hs.Close() })
	return "http://" + ln.Addr().String()
}

type stepBody struct {
	Target string  `json:"target"`
	Keys   string  `json:"keys"`
	Hz     float64 `json:"hz"`
	Held   bool    `json:"held"`
	Take   bool    `json:"take"`
}

func answer(w http.ResponseWriter, v any) {
	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(v)
}

func fail(w http.ResponseWriter, err error) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusConflict)
	_ = json.NewEncoder(w).Encode(map[string]string{"error": err.Error()})
}

func body(r *http.Request) stepBody {
	var b stepBody
	_ = json.NewDecoder(r.Body).Decode(&b)
	return b
}

func (c *control) phone(dev string) (*phonefarm.Phone, error) {
	for _, d := range c.pbx.Devices() {
		// The browsers' devices have no phone of the farm
		if d == dev && d != browserDevice && d != secondDevice {
			return c.pbx.Phone(dev), nil
		}
	}
	return nil, fmt.Errorf("no phone %q", dev)
}

// register registers an offline phone of the farm, unregister takes it
// away again, so it rings only in the spec that wants it.
func (c *control) register(w http.ResponseWriter, r *http.Request) {
	dev := r.PathValue("dev")
	ph, err := c.phone(dev)
	if err != nil {
		fail(w, err)
		return
	}
	ctx, cancel := context.WithTimeout(r.Context(), stepTimeout)
	defer cancel()
	if err := ph.Register(ctx); err != nil {
		fail(w, err)
		return
	}
	if err := c.pbx.WaitOnline(ctx, dev); err != nil {
		fail(w, err)
		return
	}
	c.mu.Lock()
	c.joined[dev] = true
	c.mu.Unlock()
	answer(w, map[string]bool{"ok": true})
}

func (c *control) unregister(w http.ResponseWriter, r *http.Request) {
	dev := r.PathValue("dev")
	ph, err := c.phone(dev)
	if err != nil {
		fail(w, err)
		return
	}
	ctx, cancel := context.WithTimeout(r.Context(), stepTimeout)
	defer cancel()
	if err := ph.Unregister(ctx); err != nil {
		fail(w, err)
		return
	}
	c.mu.Lock()
	delete(c.joined, dev)
	c.mu.Unlock()
	answer(w, map[string]bool{"ok": true})
}

// ownCalls answers the engine's live calls of an extension with the
// device each is on, as GET /api/me/calls has them (docs/own-devices.md).
func (c *control) ownCalls(w http.ResponseWriter, r *http.Request) {
	list, err := c.pbx.Engine().OwnCalls(r.Context(), r.PathValue("ext"))
	if err != nil {
		fail(w, err)
		return
	}
	type row struct {
		ID       string `json:"id"`
		State    string `json:"state"`
		DeviceID string `json:"device_id"`
	}
	out := []row{}
	for _, oc := range list {
		out = append(out, row{ID: oc.Call.ID, State: string(oc.Call.State), DeviceID: oc.DeviceID})
	}
	answer(w, map[string]any{"calls": out})
}

// move moves the extension's answered call to a device, as POST
// /api/me/calls/{id}/move does.
func (c *control) move(w http.ResponseWriter, r *http.Request) {
	ext := r.PathValue("ext")
	list, err := c.pbx.Engine().OwnCalls(r.Context(), ext)
	if err != nil {
		fail(w, err)
		return
	}
	for _, oc := range list {
		if !oc.Movable {
			continue
		}
		b := body(r)
		st, err := c.pbx.Engine().MoveCall(r.Context(), engine.MoveRequest{CallID: oc.Call.ID, ExtensionID: ext, DeviceID: b.Target, Take: b.Take})
		if err != nil {
			fail(w, err)
			return
		}
		answer(w, map[string]any{"call_id": st.CallID, "from_device_id": st.FromDeviceID, "to_device_id": st.ToDeviceID, "state": st.State, "take": st.Take})
		return
	}
	fail(w, errors.New("no call of the extension may move"))
}

func (c *control) keep(call *phonefarm.Call) string {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.n++
	id := fmt.Sprintf("p%d", c.n)
	c.calls[id] = call
	return id
}

func (c *control) tone(w http.ResponseWriter, r *http.Request) {
	ph, err := c.phone(r.PathValue("dev"))
	if err != nil {
		fail(w, err)
		return
	}
	answer(w, map[string]float64{"hz": ph.Tone()})
}

func (c *control) dial(w http.ResponseWriter, r *http.Request) {
	ph, err := c.phone(r.PathValue("dev"))
	if err != nil {
		fail(w, err)
		return
	}
	ctx, cancel := context.WithTimeout(r.Context(), stepTimeout)
	defer cancel()
	call, err := ph.Dial(ctx, body(r).Target)
	if err != nil {
		fail(w, err)
		return
	}
	answer(w, map[string]string{"call": c.keep(call)})
}

func (c *control) waitCall(w http.ResponseWriter, r *http.Request) {
	ph, err := c.phone(r.PathValue("dev"))
	if err != nil {
		fail(w, err)
		return
	}
	ctx, cancel := context.WithTimeout(r.Context(), stepTimeout)
	defer cancel()
	call, err := ph.WaitCall(ctx)
	if err != nil {
		fail(w, err)
		return
	}
	rem := call.Remote()
	answer(w, map[string]string{"call": c.keep(call), "from": rem.User, "name": rem.DisplayName})
}

func (c *control) act(w http.ResponseWriter, r *http.Request) {
	c.mu.Lock()
	call := c.calls[r.PathValue("call")]
	c.mu.Unlock()
	if call == nil {
		fail(w, errors.New("no such call"))
		return
	}
	b := body(r)
	ctx, cancel := context.WithTimeout(r.Context(), stepTimeout)
	defer cancel()
	var err error
	switch r.PathValue("action") {
	case "ring":
		err = call.Ring(ctx)
	case "answer":
		err = call.Answer(ctx)
	case "hangup":
		err = call.Hangup(ctx)
	case "hold":
		err = call.Hold(ctx)
	case "resume":
		err = call.Resume(ctx)
	case "mute":
		call.Mute(true)
	case "unmute":
		call.Mute(false)
	case "dtmf":
		err = call.SendDTMF(ctx, b.Keys)
	case "dtmf-inband":
		err = call.SendDTMFInband(ctx, b.Keys)
	case "transfer":
		err = call.Transfer(ctx, b.Target)
	case "wait-ringing":
		err = call.WaitRinging(ctx)
	case "wait-answered":
		err = call.WaitAnswered(ctx)
	case "wait-ended":
		err = call.WaitEnded(ctx)
	case "wait-failed":
		var code int
		code, err = call.WaitFailed(ctx)
		if err == nil {
			answer(w, map[string]int{"status": code})
			return
		}
	case "wait-dtmf":
		err = call.WaitDTMF(ctx, b.Keys)
	case "wait-remote-hold":
		err = call.WaitRemoteHold(ctx, b.Held)
	case "hears":
		err = call.Hears(ctx, b.Hz)
	case "hears-only":
		err = call.HearsOnly(ctx, b.Hz)
	case "hears-silence":
		err = call.HearsSilence(ctx)
	case "hears-other":
		err = call.HearsOtherAudio(ctx)
	default:
		fail(w, fmt.Errorf("no action %q", r.PathValue("action")))
		return
	}
	if err != nil {
		fail(w, err)
		return
	}
	answer(w, map[string]bool{"ok": true})
}

func (c *control) drop(w http.ResponseWriter, r *http.Request) {
	n := c.proxy.Open()
	c.proxy.DropAll()
	answer(w, map[string]int{"dropped": n})
}

func (c *control) deviceState(w http.ResponseWriter, r *http.Request) {
	state, err := c.pbx.EndpointState(r.Context(), r.PathValue("dev"))
	if err != nil {
		fail(w, err)
		return
	}
	answer(w, map[string]string{"state": state})
}

// idle hangs up every call a phone still has and waits until the engine
// and Asterisk hold nothing, so the next spec starts clean.
func (c *control) idle(w http.ResponseWriter, r *http.Request) {
	ctx, cancel := context.WithTimeout(r.Context(), stepTimeout)
	defer cancel()
	c.mu.Lock()
	open := make([]*phonefarm.Call, 0, len(c.calls))
	for id, call := range c.calls {
		open = append(open, call)
		delete(c.calls, id)
	}
	c.mu.Unlock()
	for _, call := range open {
		if call.State() != phonefarm.Ended {
			_ = call.Hangup(ctx)
		}
	}
	// The phones of the farm do not refresh their registrations (#8), and
	// a long run outlives the 300 seconds they ask for: register again.
	c.mu.Lock()
	joined := map[string]bool{}
	for d := range c.joined {
		joined[d] = true
	}
	c.mu.Unlock()
	for _, dev := range c.pbx.Devices() {
		if dev == browserDevice || dev == secondDevice || (dev == deskDevice && !joined[dev]) {
			continue
		}
		ph, err := c.phone(dev)
		if err != nil {
			fail(w, err)
			return
		}
		if err := ph.Register(ctx); err != nil {
			fail(w, fmt.Errorf("register %s again: %w", dev, err))
			return
		}
		if err := c.pbx.WaitOnline(ctx, dev); err != nil {
			fail(w, err)
			return
		}
	}
	var last string
	for {
		if last = c.pbx.Leftovers(ctx); last == "" {
			answer(w, map[string]bool{"ok": true})
			return
		}
		select {
		case <-ctx.Done():
			fail(w, fmt.Errorf("left over: %s", last))
			return
		case <-time.After(100 * time.Millisecond):
		}
	}
}

// cli runs an Asterisk console command, for a spec that has to show
// Asterisk's view when it fails.
func (c *control) cli(w http.ResponseWriter, r *http.Request) {
	out, err := c.pbx.Asterisk.CLI(r.Context(), body(r).Target)
	if err != nil {
		fail(w, err)
		return
	}
	answer(w, map[string]string{"output": out})
}
