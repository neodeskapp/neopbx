// Package livepush sends the live state (package live) to the browsers
// over the console's events socket, /ws/console-events. It reads the
// event bus in this process and sends each message only to the sockets
// whose account may see it: a call to whoever holds call.view in its
// department and to the people whose extension takes part, a device's
// registration by device.view, a trunk's state by trunk.view, an
// extension's presence by presence.view (docs/live-events.md).
//
// The socket keeps checking who holds it: every CheckEvery, and at once
// after a change of the saved settings, it runs the checks of the
// upgrade again (allow list, session, account status) and reloads the
// account's permissions and extension. A refusal closes it with 1008 and
// the reason; a changed permission changes what it gets from then on.
//
// Messages are coalesced: each socket gets at most one frame per
// FlushEvery, holding the newest message about each thing that changed
// (a call, a device, a trunk, an extension). Above MaxBatch things in one
// frame, or when the bus dropped messages, the socket gets "resync"
// instead and the page loads the state again. So the stream stays
// bounded by the number of things on screen, not by the number of
// events.
package livepush

import (
	"context"
	"encoding/json"
	"net/http"
	"slices"
	"strconv"
	"sync"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/ws"
	"github.com/neodeskapp/neopbx/neopbx-server/events"
	"github.com/neodeskapp/neopbx/neopbx-server/live"
	"github.com/neodeskapp/neopbx/neopbx-server/logging"
)

// Path is the console's events socket.
const Path = "/ws/console-events"

// Defaults of Options.
const (
	FlushEvery = 250 * time.Millisecond
	CheckEvery = 10 * time.Second
	MaxBatch   = 200
)

// CloseRefused is the close code of a socket whose holder no longer
// passes the checks (policy violation).
const CloseRefused = 1008

// The frames that are not a live.Message.
const (
	TypeBatch  = "batch"
	TypeResync = "resync"
)

// Auth runs the checks of a console socket; *authn.Service is one.
type Auth interface {
	OpenConsoleSocket(r *http.Request) (authn.ConsoleSocket, string, bool)
	CheckConsoleSocket(ctx context.Context, cs authn.ConsoleSocket) (authn.ConsoleSocket, string, bool)
	ConsoleSocketGrants(ctx context.Context, cs authn.ConsoleSocket) (*access.Grants, error)
}

var _ Auth = (*authn.Service)(nil)

// Options configure the service.
type Options struct {
	Bus  *events.Bus
	Auth Auth
	// Extension is the id of an account's extension, "" for none.
	Extension func(ctx context.Context, accountID int64) (string, error)
	// OnOnline runs when an account's count of active non-restricted
	// sockets moves between zero and one.
	OnOnline func(accountID int64, online bool)
	// Dropped counts the live messages lost on the way (the bus's and
	// the hub's); when it grows every socket gets resync. Nil counts the
	// bus's.
	Dropped func() int64
	// FlushEvery, CheckEvery and MaxBatch override the defaults (tests).
	FlushEvery time.Duration
	CheckEvery time.Duration
	MaxBatch   int
}

// Service holds the open sockets.
type Service struct {
	o Options

	mu      sync.Mutex
	clients map[*client]struct{}
	// recheck asks every socket's watch to check now.
	recheck chan struct{}

	onlineMu   sync.Mutex
	lastOnline map[int64]bool

	sent, frames int64
}

// New returns the service. Register adds the socket, Run reads the bus.
func New(o Options) *Service {
	if o.FlushEvery <= 0 {
		o.FlushEvery = FlushEvery
	}
	if o.CheckEvery <= 0 {
		o.CheckEvery = CheckEvery
	}
	if o.MaxBatch <= 0 {
		o.MaxBatch = MaxBatch
	}
	if o.Dropped == nil && o.Bus != nil {
		o.Dropped = o.Bus.Dropped
	}
	if o.Dropped == nil {
		o.Dropped = func() int64 { return 0 }
	}
	if o.Extension == nil {
		o.Extension = func(context.Context, int64) (string, error) { return "", nil }
	}
	return &Service{o: o, clients: map[*client]struct{}{}, recheck: make(chan struct{})}
}

// Sees reports whether an account with these grants and this extension
// may get a message for the audience.
func Sees(a live.Audience, g *access.Grants, extension string) bool {
	if g != nil && slices.Contains(a.Accounts, g.AccountID) {
		return true
	}
	if g != nil && extension != "" && slices.Contains(a.Extensions, extension) {
		return true
	}
	if a.Permission == "" && len(a.Permissions) == 0 && len(a.MemberDepartments) == 0 && !a.PublishedDepartment {
		return len(a.Accounts) == 0 && len(a.Extensions) == 0
	}
	if g == nil {
		return false
	}
	if !g.Restricted {
		if a.PublishedDepartment {
			return true
		}
		for _, d := range a.MemberDepartments {
			if g.Member(d) {
				return true
			}
		}
	}
	if a.Permission == "" && len(a.Permissions) == 0 {
		return false
	}
	has := func(dept int64) bool {
		if a.Permission != "" && g.HasIn(a.Permission, dept) {
			return true
		}
		for _, p := range a.Permissions {
			if p != "" && g.HasIn(p, dept) {
				return true
			}
		}
		return false
	}
	if len(a.Departments) > 0 {
		for _, d := range a.Departments {
			if has(d) {
				return true
			}
		}
		return false
	}
	return has(a.Department)
}

// client is one open socket.
type client struct {
	send          func(text []byte)
	impersonating bool

	mu        sync.Mutex
	grants    *access.Grants
	extension string
	pending   map[string]*live.Message
	order     []string
	resync    bool
}

func (c *client) who() (*access.Grants, string) {
	c.mu.Lock()
	defer c.mu.Unlock()
	return c.grants, c.extension
}

func (c *client) set(g *access.Grants, extension string) {
	c.mu.Lock()
	c.grants, c.extension = g, extension
	c.mu.Unlock()
}

// queue keeps the newest message per key until the next flush.
func (c *client) queue(m *live.Message) {
	if m.Audience.OwnOnly && c.impersonating {
		return
	}
	g, ext := c.who()
	full := Sees(m.Audience, g, ext)
	if m.For != nil {
		if g == nil {
			return
		}
		m = m.For(full, ext)
		if m == nil {
			return
		}
	} else if !full {
		return
	}
	key := m.Key()
	c.mu.Lock()
	defer c.mu.Unlock()
	if c.pending == nil {
		c.pending = map[string]*live.Message{}
	}
	if _, ok := c.pending[key]; !ok {
		c.order = append(c.order, key)
	}
	c.pending[key] = m
}

// frame takes what waits: nil when nothing does.
func (c *client) frame(max int) []byte {
	c.mu.Lock()
	order, pending, resync := c.order, c.pending, c.resync
	c.order, c.pending, c.resync = nil, nil, false
	c.mu.Unlock()
	switch {
	case resync || len(order) > max:
		return marshal(map[string]string{"type": TypeResync})
	case len(order) == 0:
		return nil
	case len(order) == 1:
		return marshal(pending[order[0]])
	}
	list := make([]*live.Message, 0, len(order))
	for _, k := range order {
		list = append(list, pending[k])
	}
	return marshal(struct {
		Type   string          `json:"type"`
		Events []*live.Message `json:"events"`
	}{TypeBatch, list})
}

func marshal(v any) []byte {
	b, err := json.Marshal(v)
	if err != nil {
		logging.Logf("livepush", "ERROR: write a message: %v", err)
		return nil
	}
	return b
}

// Register adds the socket. It checks the Origin (403), then the session
// (401 for none or an ended one, 403 outside the allow list, 503 when the
// store does not answer). Messages the browser sends are read and dropped.
func (s *Service) Register(reg *ws.Registry) {
	reg.Handle(Path, s.serve)
}

func (s *Service) serve(u *ws.Upgrade) {
	if !u.CheckOrigin() {
		return
	}
	cs, reason, ok := s.o.Auth.OpenConsoleSocket(u.R)
	if !ok {
		u.Refuse(refusal(reason))
		return
	}
	ctx := u.R.Context()
	g, err := s.o.Auth.ConsoleSocketGrants(ctx, cs)
	if err != nil {
		u.Refuse(http.StatusServiceUnavailable)
		return
	}
	ext, err := s.o.Extension(ctx, cs.AccountID)
	if err != nil {
		u.Refuse(http.StatusServiceUnavailable)
		return
	}
	conn, ok := u.Accept(ws.AcceptOptions{Kind: "console-events", Subject: "account:" + strconv.FormatInt(cs.AccountID, 10)})
	if !ok {
		return
	}
	defer conn.Wait()
	c := &client{send: func(b []byte) { conn.SendText(string(b)) }, impersonating: cs.Impersonating(), grants: g, extension: ext}
	s.add(c)
	defer func() {
		s.remove(c)
		s.notifyOnline(cs.AccountID)
	}()
	s.notifyOnline(cs.AccountID)
	stop := s.watch(conn, c, cs)
	defer stop()
	if err := conn.Discard(); err != nil {
		logging.Logf("livepush", "console events: %v", err)
	}
}

func refusal(reason string) int {
	switch reason {
	case authn.SocketRefusedAddress:
		return http.StatusForbidden
	case authn.SocketRefusedNoAnswer:
		return http.StatusServiceUnavailable
	}
	return http.StatusUnauthorized
}

func (s *Service) add(c *client) {
	s.mu.Lock()
	s.clients[c] = struct{}{}
	s.mu.Unlock()
}

func (s *Service) remove(c *client) {
	s.mu.Lock()
	delete(s.clients, c)
	s.mu.Unlock()
}

// Connected reports whether the account holds an active non-restricted
// socket: a tab of the console or the web caller that gets its live
// messages (the chat pushes to browsers only when none is open).
func (s *Service) Connected(accountID int64) bool {
	for _, c := range s.list() {
		if g, _ := c.who(); g != nil && !g.Restricted && g.AccountID == accountID {
			return true
		}
	}
	return false
}

// notifyOnline reports a 0 <-> 1 online transition to Options.OnOnline.
// Serialising on onlineMu guarantees concurrent connects and disconnects
// never publish out of order.
func (s *Service) notifyOnline(accountID int64) {
	if s.o.OnOnline == nil || accountID == 0 {
		return
	}
	s.onlineMu.Lock()
	defer s.onlineMu.Unlock()
	now := s.Connected(accountID)
	if s.lastOnline == nil {
		s.lastOnline = map[int64]bool{}
	}
	if s.lastOnline[accountID] == now {
		return
	}
	if now {
		s.lastOnline[accountID] = true
	} else {
		delete(s.lastOnline, accountID)
	}
	s.o.OnOnline(accountID, now)
}

// Clients counts the open sockets.
func (s *Service) Clients() int {
	s.mu.Lock()
	defer s.mu.Unlock()
	return len(s.clients)
}

// watch checks the socket's holder every CheckEvery and on a settings
// change, closes the socket when a check refuses, and otherwise takes
// the account's current permissions and extension.
func (s *Service) watch(conn *ws.Conn, c *client, cs authn.ConsoleSocket) (stop func()) {
	done, stopped := make(chan struct{}), make(chan struct{})
	go func() {
		defer close(stopped)
		tick := time.NewTicker(s.o.CheckEvery)
		defer tick.Stop()
		for {
			select {
			case <-done:
				return
			case <-conn.Context().Done():
				return
			case <-tick.C:
			case <-s.recheck:
			}
			if !s.check(conn.Context(), c, cs) {
				conn.Close(CloseRefused, "session ended")
				return
			}
		}
	}()
	return func() {
		close(done)
		<-stopped
	}
}

// check runs the socket's checks once. A store that does not answer
// keeps the socket and its permissions until the next check.
func (s *Service) check(parent context.Context, c *client, cs authn.ConsoleSocket) bool {
	ctx, cancel := context.WithTimeout(parent, 5*time.Second)
	defer cancel()
	now, reason, ok := s.o.Auth.CheckConsoleSocket(ctx, cs)
	if !ok {
		return reason == authn.SocketRefusedNoAnswer
	}
	cs = now
	g, err := s.o.Auth.ConsoleSocketGrants(ctx, cs)
	if err != nil {
		return true
	}
	ext, err := s.o.Extension(ctx, cs.AccountID)
	if err != nil {
		return true
	}
	c.set(g, ext)
	s.notifyOnline(cs.AccountID)
	return true
}

// Run reads the bus and flushes the sockets until ctx ends.
func (s *Service) Run(ctx context.Context) {
	if s.o.Bus == nil {
		return
	}
	sub := s.o.Bus.SubscribeBuffered(live.BusType, 4096)
	defer s.o.Bus.Unsubscribe(sub)
	settings := s.o.Bus.Subscribe(events.TypeSettingsChanged)
	defer s.o.Bus.Unsubscribe(settings)
	tick := time.NewTicker(s.o.FlushEvery)
	defer tick.Stop()
	dropped := s.o.Dropped()
	for {
		select {
		case <-ctx.Done():
			return
		case ev, ok := <-sub.Ch:
			if !ok {
				return
			}
			if m, ok := ev.Payload.(*live.Message); ok {
				s.Handle(m)
			}
		case <-settings.Ch:
			s.recheckAll(ctx)
		case <-tick.C:
			if now := s.o.Dropped(); now != dropped {
				dropped = now
				s.resyncAll()
			}
			s.Flush()
		}
	}
}

// recheckAll wakes every socket's watch, without waiting for one that is
// busy checking.
func (s *Service) recheckAll(ctx context.Context) {
	s.mu.Lock()
	n := len(s.clients)
	s.mu.Unlock()
	for range n {
		select {
		case s.recheck <- struct{}{}:
		case <-ctx.Done():
			return
		case <-time.After(100 * time.Millisecond):
			return
		}
	}
}

func (s *Service) list() []*client {
	s.mu.Lock()
	defer s.mu.Unlock()
	out := make([]*client, 0, len(s.clients))
	for c := range s.clients {
		out = append(out, c)
	}
	return out
}

// Handle queues a message for every socket that may see it.
func (s *Service) Handle(m *live.Message) {
	for _, c := range s.list() {
		c.queue(m)
	}
}

func (s *Service) resyncAll() {
	for _, c := range s.list() {
		c.mu.Lock()
		c.resync = true
		c.mu.Unlock()
	}
}

// Flush sends each socket what waits for it, one frame at most.
func (s *Service) Flush() {
	for _, c := range s.list() {
		if b := c.frame(s.o.MaxBatch); b != nil {
			c.send(b)
			s.mu.Lock()
			s.frames++
			s.sent += int64(len(b))
			s.mu.Unlock()
		}
	}
}

// Stats are what the service sent: frames and their bytes.
type Stats struct {
	Frames, Bytes int64
}

// Stats returns what the service sent so far.
func (s *Service) Stats() Stats {
	s.mu.Lock()
	defer s.mu.Unlock()
	return Stats{Frames: s.frames, Bytes: s.sent}
}
