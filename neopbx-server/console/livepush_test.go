package console

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/coder/websocket"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/events"
	"github.com/neodeskapp/neopbx/neopbx-server/live"
)

// liveServer is the console over a real listener with its jobs running,
// so the events socket and its push work as in the server.
type liveServer struct {
	*server
	url string
}

func newLiveServer(t *testing.T, db *store.DB, env ...map[string]string) *liveServer {
	t.Helper()
	old := livePushCheckEvery
	livePushCheckEvery = 50 * time.Millisecond
	t.Cleanup(func() { livePushCheckEvery = old })
	var settings map[string]string
	if len(env) > 0 {
		settings = env[0]
	}
	s := newServer(t, db, settings)
	ts := httptest.NewServer(s.srv)
	ctx, cancel := context.WithCancel(context.Background())
	s.srv.Deps().Jobs.Start(ctx)
	t.Cleanup(func() {
		cancel()
		s.srv.Sockets().Close(5 * time.Second)
		ts.Close()
		s.srv.Deps().Jobs.Stop()
	})
	return &liveServer{server: s, url: "ws" + strings.TrimPrefix(ts.URL, "http") + "/ws/console-events"}
}

// sock is an open events socket read by its own goroutine: a read
// with a deadline would close the connection.
type sock struct {
	frames chan string
	// reason is the close reason, set before frames is closed.
	reason string
}

// dial opens the events socket with the client's cookies. status is the
// refusal's status when it was refused.
func (ls *liveServer) dial(c *client) (*sock, int) {
	ls.t.Helper()
	h := http.Header{}
	for _, ck := range c.cookies {
		h.Add("Cookie", ck.Name+"="+ck.Value)
	}
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	conn, res, err := websocket.Dial(ctx, ls.url, &websocket.DialOptions{HTTPHeader: h})
	if err != nil {
		if res != nil {
			return nil, res.StatusCode
		}
		ls.t.Fatalf("dial: %v", err)
	}
	ls.t.Cleanup(func() { _ = conn.CloseNow() })
	s := &sock{frames: make(chan string, 1000)}
	go func() {
		defer close(s.frames)
		for {
			_, data, err := conn.Read(context.Background())
			if err != nil {
				var ce websocket.CloseError
				if errors.As(err, &ce) {
					s.reason = ce.Reason
				} else {
					s.reason = err.Error()
				}
				return
			}
			s.frames <- string(data)
		}
	}()
	return s, 0
}

// next returns the next frame, or "" when none comes within wait. closed
// is set when the socket was closed; reason is the close reason.
func next(t *testing.T, s *sock, wait time.Duration) (frame string, closed bool, reason string) {
	t.Helper()
	select {
	case f, ok := <-s.frames:
		if !ok {
			return "", true, s.reason
		}
		return f, false, ""
	case <-time.After(wait):
		return "", false, ""
	}
}

// waitClosed reads until the socket closes, failing after a generous
// deadline.
func waitClosed(t *testing.T, conn *sock, what string) string {
	t.Helper()
	deadline := time.Now().Add(20 * time.Second)
	for time.Now().Before(deadline) {
		if _, closed, reason := next(t, conn, time.Second); closed {
			return reason
		}
	}
	t.Fatalf("%s: the socket is still open", what)
	return ""
}

// publishCall puts a live call of a department on the bus.
func (ls *liveServer) publishCall(id string, department int64, extensions ...string) {
	ls.srv.Deps().Bus.Publish(events.Event{Type: live.BusType, Payload: &live.Message{
		Type: live.TypeCallStarted, Call: &live.Call{ID: id, Ringing: []string{}},
		Audience: live.Audience{Permission: "call.view", Department: department, Extensions: extensions},
	}})
}

// receives publishes a call again and again until a frame names it,
// failing after a generous deadline: the socket joins the push a moment
// after its handshake.
func (ls *liveServer) receives(t *testing.T, conn *sock, id string, department int64) {
	t.Helper()
	deadline := time.Now().Add(20 * time.Second)
	for time.Now().Before(deadline) {
		ls.publishCall(id, department)
		frame, closed, reason := next(t, conn, 300*time.Millisecond)
		if closed {
			t.Fatalf("the socket closed (%s) before the call %s came", reason, id)
		}
		if strings.Contains(frame, `"id":"`+id+`"`) {
			return
		}
	}
	t.Fatalf("the call %s did not come", id)
}

// none checks that no frame naming the call comes within a second.
func none(t *testing.T, conn *sock, id string) {
	t.Helper()
	deadline := time.Now().Add(time.Second)
	for time.Now().Before(deadline) {
		frame, closed, _ := next(t, conn, 200*time.Millisecond)
		if closed {
			return
		}
		if strings.Contains(frame, `"id":"`+id+`"`) {
			t.Fatalf("the call %s came: %s", id, frame)
		}
	}
}

func TestConsoleEventsSocketRefusesWithoutASession(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		ls := newLiveServer(t, db)
		ls.setup()
		if _, status := ls.dial(ls.client("192.0.2.30")); status != http.StatusUnauthorized {
			t.Errorf("without a session: %d, want 401", status)
		}
	})
}

// #85: the socket honours the allow list when it opens and while it is
// open.
func TestConsoleEventsSocketFollowsTheAllowList(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		ls := newLiveServer(t, db)
		owner := ls.setup()
		conn, status := ls.dial(owner)
		if conn == nil {
			t.Fatalf("socket refused with %d", status)
		}
		// The owner's browser is at 192.0.2.10; the socket comes from
		// 127.0.0.1, which the new list leaves out.
		owner.stepUp(ownerPassword)
		owner.do("PATCH", "/api/settings/accounts", map[string]any{"console_allow_from": []string{"192.0.2.0/24"}}).want(t, 200, "allow list")
		if reason := waitClosed(t, conn, "after the allow list changed"); reason != "session ended" {
			t.Errorf("close reason %q", reason)
		}
		if _, status := ls.dial(owner); status != http.StatusForbidden {
			t.Errorf("from outside the allow list: %d, want 403", status)
		}
	})
}

func TestConsoleEventsSocketEndsWithTheSession(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		ls := newLiveServer(t, db)
		owner := ls.setup()
		id := ls.addUser(owner, "mira", "", "user")
		mira := ls.login("mira", "mira-password", "192.0.2.21")
		conn, _ := ls.dial(mira)
		mira.do("POST", "/api/auth/logout", nil).want(t, 200, "logout")
		waitClosed(t, conn, "after the sign-out")

		mira = ls.login("mira", "mira-password", "192.0.2.21")
		conn, _ = ls.dial(mira)
		owner.do("POST", "/api/users/"+id+"/disable", nil).want(t, 200, "disable")
		waitClosed(t, conn, "after the account was disabled")
		if _, status := ls.dial(mira); status != http.StatusUnauthorized {
			t.Errorf("a disabled account: %d, want 401", status)
		}
	})
}

// The account's status is checked on its own: an account that is no longer
// active closes its socket even when its sessions were left in place.
func TestConsoleEventsSocketEndsWhenTheAccountIsNoLongerActive(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		ls := newLiveServer(t, db)
		owner := ls.setup()
		ls.addUser(owner, "mira", "", "user")
		mira := ls.login("mira", "mira-password", "192.0.2.21")
		conn, status := ls.dial(mira)
		if conn == nil {
			t.Fatalf("socket refused with %d", status)
		}
		if _, err := db.Exec(context.Background(), `UPDATE accounts SET status = 'disabled' WHERE username = ?`, "mira"); err != nil {
			t.Fatal(err)
		}
		waitClosed(t, conn, "after the account was set to disabled")
		if _, status := ls.dial(mira); status != http.StatusUnauthorized {
			t.Errorf("an account that is not active: %d, want 401", status)
		}
	})
}

func TestConsoleEventsSocketFollowsThePermissions(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		ls := newLiveServer(t, db)
		owner := ls.setup()
		support := ls.department(owner, "Support")
		sales := ls.department(owner, "Sales")
		userID := ls.addUser(owner, "mira", support, "manager")
		mira := ls.login("mira", "mira-password", "192.0.2.21")
		conn, _ := ls.dial(mira)
		dept := func(id string) int64 {
			var n int64
			_ = json.Unmarshal([]byte(id), &n)
			return n
		}
		ls.receives(t, conn, "c-support", dept(support))
		ls.publishCall("c-sales", dept(sales))
		none(t, conn, "c-sales")

		// Mira is a user in Support from now on: no call.view there.
		owner.do("PUT", "/api/departments/"+support+"/members/"+userID, map[string]any{"role": "user"}).want(t, 200, "role")
		deadline := time.Now().Add(20 * time.Second)
		for time.Now().Before(deadline) {
			ls.publishCall("c-probe", dept(support))
			frame, closed, _ := next(t, conn, 300*time.Millisecond)
			if closed {
				t.Fatal("the socket closed")
			}
			if frame == "" {
				break
			}
		}
		ls.publishCall("c-after", dept(support))
		none(t, conn, "c-after")
	})
}

// An idle session closes its socket, and the browser's next request still
// learns that the session ended for being idle: the socket's checks do
// not use up the reason.
func TestConsoleEventsSocketLeavesTheIdleReasonToTheBrowser(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		ls := newLiveServer(t, db, map[string]string{"NEOPBX_SESSION_IDLE_SECONDS": "600"})
		ls.setup()
		owner := ls.login("olivia", ownerPassword, "192.0.2.41")
		conn, status := ls.dial(owner)
		if conn == nil {
			t.Fatalf("socket refused with %d", status)
		}
		// The socket counts once its handshake is through and it is tracked
		deadline := time.Now().Add(20 * time.Second)
		for ls.srv.Sockets().Count() == 0 && time.Now().Before(deadline) {
			time.Sleep(20 * time.Millisecond)
		}
		ls.clock.Add(11 * time.Minute)
		waitClosed(t, conn, "after the session went idle")
		if a := owner.do("GET", "/api/auth/verify", nil); a.status != 401 || a.code() != "session_idle" {
			t.Errorf("the next request: %d %s", a.status, a.raw)
		}
	})
}

// A session that must enrol a second factor first opens the socket, as the
// console's shell does, but gets nothing that needs a permission.
func TestConsoleEventsSocketOfAnEnrollingSessionGetsNoCalls(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		ls := newLiveServer(t, db)
		owner := ls.setup()
		support := ls.department(owner, "Support")
		ls.addUser(owner, "mira", support, "manager")
		owner.stepUp(ownerPassword)
		owner.do("PATCH", "/api/settings/accounts", map[string]any{"require_second_factor": true}).want(t, 200, "require")
		mira := ls.client("192.0.2.22")
		if a := mira.do("POST", "/api/auth/login", map[string]any{"username": "mira", "password": "mira-password"}).want(t, 200, "login"); a.data()["must_enrol"] != true {
			t.Fatalf("no enrolment asked: %s", a.raw)
		}
		conn, status := ls.dial(mira)
		if conn == nil {
			t.Fatalf("socket refused with %d", status)
		}
		var dept int64
		_ = json.Unmarshal([]byte(support), &dept)
		for range 5 {
			ls.publishCall("c-enrolling", dept)
			none(t, conn, "c-enrolling")
		}
	})
}
