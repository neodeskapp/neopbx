package console

import (
	"context"
	"fmt"
	"maps"
	"os"
	"slices"
	"sort"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/fake"
	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	iclock "github.com/neodeskapp/neopbx/neopbx-server/internal/clock"
	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
	"github.com/neodeskapp/neopbx/neopbx-server/presence"
)

// bigSystem is how much seedBigSystem writes.
type bigSystem struct {
	// Start is the number of the first person, so a second seed adds
	// people instead of repeating the first's.
	Start int
	// People are accounts, each with an extension in one of the two
	// departments (every second one in the second).
	People int
	// DevicesEach are the devices of every extension.
	DevicesEach int
	// Sessions are spread over the accounts, one after the other.
	Sessions int
	// Queues each get AgentsEach agents, the first extensions in turn.
	Queues, AgentsEach int
	// Breaks are the first agents on a break.
	Breaks int
}

// seedBigSystem writes the people, extensions, devices, voicemail boxes
// (every third extension), sessions and queues of a big system straight
// into the store, in the two departments it returns. The numbers start at
// 10001, the queues at 9001.
func seedBigSystem(t testing.TB, db *store.DB, deptA, deptB int64, now time.Time, n bigSystem) {
	t.Helper()
	ctx := context.Background()
	at := store.TimeValue(now)
	expires := store.TimeValue(now.Add(24 * time.Hour))
	err := db.InTx(ctx, func(tx *store.Tx) error {
		exts := make([]int64, 0, n.People)
		accts := make([]int64, 0, n.People)
		for i := n.Start + 1; i <= n.Start+n.People; i++ {
			dept := deptA
			if i%2 == 0 {
				dept = deptB
			}
			acct, err := tx.Insert(ctx, `INSERT INTO accounts (username, password_hash, first_name, last_name, status, created_at, updated_at)
				VALUES (?, 'x', 'Person', ?, 'active', ?, ?)`, fmt.Sprintf("big_%05d", i), fmt.Sprintf("%05d", i), at, at)
			if err != nil {
				return err
			}
			if _, err := tx.Exec(ctx, `INSERT INTO memberships (account_id, department_id, role, created_at) VALUES (?, ?, 'user', ?)`, acct, dept, at); err != nil {
				return err
			}
			number := fmt.Sprintf("%d", 10000+i)
			ext, err := tx.Insert(ctx, `INSERT INTO extensions (number, name, department_id, account_id, enabled, created_at, updated_at)
				VALUES (?, ?, ?, ?, 1, ?, ?)`, number, "Person "+number, dept, acct, at, at)
			if err != nil {
				return err
			}
			for d := 0; d < n.DevicesEach; d++ {
				if _, err := tx.Exec(ctx, `INSERT INTO devices (extension_id, name, kind, sip_password, enabled, created_at, updated_at)
					VALUES (?, ?, 'desk_phone', 'x', 1, ?, ?)`, ext, fmt.Sprintf("Phone %d-%d", i, d), at, at); err != nil {
					return err
				}
			}
			if i%3 == 0 {
				if _, err := tx.Exec(ctx, `INSERT INTO voicemail_boxes (kind, department_id, extension_id, name, enabled, max_messages, created_at, updated_at)
					VALUES ('extension', ?, ?, ?, 1, 50, ?, ?)`, dept, ext, "Box "+number, at, at); err != nil {
					return err
				}
			}
			exts = append(exts, ext)
			accts = append(accts, acct)
		}
		for i := 0; i < n.Sessions && len(accts) > 0; i++ {
			if _, err := tx.Exec(ctx, `INSERT INTO sessions (token_hash, account_id, created_at, last_seen_at, expires_at, ip, user_agent)
				VALUES (?, ?, ?, ?, ?, '192.0.2.50', 'Firefox')`, fmt.Sprintf("big-session-%d-%06d", n.Start, i), accts[i%len(accts)], at,
				store.TimeValue(now.Add(-time.Duration(i)*time.Second)), expires); err != nil {
				return err
			}
		}
		next := 0
		for q := 1; q <= n.Queues; q++ {
			dept := deptA
			if q%2 == 0 {
				dept = deptB
			}
			queue, err := tx.Insert(ctx, `INSERT INTO queues (number, department_id, name, strategy, created_at, updated_at)
				VALUES (?, ?, ?, 'ring_all', ?, ?)`, fmt.Sprintf("%d", 9000+n.Start+q), dept, fmt.Sprintf("Queue %d", n.Start+q), at, at)
			if err != nil {
				return err
			}
			for a := 0; a < n.AgentsEach && len(exts) > 0; a++ {
				if _, err := tx.Exec(ctx, `INSERT INTO queue_agents (queue_id, extension_id, position, logged_in) VALUES (?, ?, ?, 1)`,
					queue, exts[next%len(exts)], a); err != nil {
					return err
				}
				next++
			}
		}
		for i := 0; i < n.Breaks && i < len(exts); i++ {
			if _, err := tx.Exec(ctx, `INSERT INTO queue_breaks (extension_id, started_at) VALUES (?, ?)`, exts[i], at); err != nil {
				return err
			}
		}
		return nil
	})
	if err != nil {
		t.Fatal(err)
	}
}

// bigServer is a server whose phone engine is connected (as
// newConnectedHomeServer's), with its presence service in reach, so a test
// can tell it about what seedBigSystem wrote behind its back.
func bigServer(t *testing.T, db *store.DB) (*server, *presence.Service) {
	t.Helper()
	dir := t.TempDir()
	link := &pbxLink{Fake: fake.New(iclock.Real(), fake.Options{}), out: make(chan asterisk.Event, 16)}
	svc, err := pbx.New(pbx.Options{ConfigDir: dir, Source: emptyPBXSource{}, Control: &pbxControl{}, Link: link})
	if err != nil {
		t.Fatal(err)
	}
	svc.Start(context.Background())
	t.Cleanup(svc.Stop)
	deadline := time.Now().Add(10 * time.Second)
	for !svc.Connected() {
		if time.Now().After(deadline) {
			t.Fatal("the phone engine never connected")
		}
		time.Sleep(5 * time.Millisecond)
	}
	var pres *presence.Service
	s := newServerWith(t, db, nil, func(o *Options) {
		o.PBX = svc
		c, err := calling.New(o.Store, o.Secret)
		if err != nil {
			t.Fatal(err)
		}
		o.Calling = c
		pres = presence.New(presence.Options{DB: o.Store, Bus: o.Bus})
		o.Presence = pres
		c.OnChange(pres.Invalidate)
		ctx, cancel := context.WithCancel(context.Background())
		t.Cleanup(cancel)
		go c.Directory().Run(ctx)
	})
	return s, pres
}

// queryCounter counts the statements requests of signed-in people send,
// so background work of the server does not count.
type queryCounter struct {
	mu sync.Mutex
	n  int
}

func countQueries(t *testing.T, db *store.DB) *queryCounter {
	t.Helper()
	c := &queryCounter{}
	dump := os.Getenv("NEOPBX_QUERY_DUMP") == "1"
	restore := db.SetQueryHook(func(ctx context.Context, q string) {
		if authn.FromContext(ctx) == nil {
			return
		}
		if dump {
			t.Logf("statement: %s", strings.Join(strings.Fields(q), " "))
		}
		c.mu.Lock()
		c.n++
		c.mu.Unlock()
	})
	t.Cleanup(restore)
	return c
}

// during counts the statements of one call of fn.
func (c *queryCounter) during(fn func()) int {
	c.mu.Lock()
	c.n = 0
	c.mu.Unlock()
	fn()
	c.mu.Lock()
	defer c.mu.Unlock()
	return c.n
}

// The list routes read a page with the same number of statements whatever
// the number of accounts, extensions, devices, agents and sessions behind
// it: a route that reads row by row again (an N+1) fails here. Each route
// is asked as the owner and as a manager of one department, so the
// department rules run too, and the system grows fourfold in between.
func TestListRoutesReadAPageWithTheSameQueriesForAnyNumberOfAccounts(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s, pres := bigServer(t, db)
		owner := s.setup()
		deptA := defaultDepartment(t, owner)
		deptB := s.department(owner, "Sales")
		s.addUser(owner, "mira_sales", deptB, "manager")
		mira := s.login("mira_sales", "mira_sales-password", "192.0.2.61")
		ownerID := owner.do("GET", "/api/users?q=olivia", nil).want(t, 200, "owner").items()[0].(map[string]any)["id"]
		owner.do("POST", "/api/extensions", map[string]any{"number": "100", "name": "Olivia", "department_id": deptA,
			"account_id": ownerID}).want(t, 201, "owner extension")
		someone := ""
		count := countQueries(t, db)
		routes := []string{
			"/api/people?limit=10",
			"/api/people?limit=10&offset=10&reach=no_device",
			"/api/people?limit=10&q=person",
			"/api/people/{someone}",
			"/api/sessions?limit=10",
			"/api/supervisor/live",
			"/api/supervisor/live/people?limit=10",
			"/api/switchboard",
		}
		measure := func() map[string]int {
			out := map[string]int{}
			for _, who := range []struct {
				name string
				c    *client
			}{{"owner", owner}, {"manager", mira}} {
				for _, route := range routes {
					path := strings.ReplaceAll(route, "{someone}", someone)
					pres.Invalidate()
					n := count.during(func() { who.c.do("GET", path, nil).want(t, 200, who.name+" "+path) })
					out[who.name+" "+route] = n
				}
			}
			return out
		}
		seed := func(start, people, agents int) {
			seedBigSystem(t, db, parseInt64(t, deptA), parseInt64(t, deptB), s.clock.Now(), bigSystem{
				Start: start, People: people, DevicesEach: 2, Sessions: 2 * people, Queues: 3, AgentsEach: agents, Breaks: agents,
			})
			pres.Invalidate()
		}
		seed(0, 30, 4)
		someone = mira.do("GET", "/api/people?limit=1&q=big_00002", nil).want(t, 200, "someone").items()[0].(map[string]any)["user"].(map[string]any)["id"].(string)
		small := measure()
		seed(1000, 90, 12)
		big := measure()
		for _, key := range slices.Sorted(maps.Keys(small)) {
			if big[key] > small[key] {
				t.Errorf("%s: %d statements with 30 people, %d with 120", key, small[key], big[key])
			} else {
				t.Logf("%s: %d statements", key, big[key])
			}
		}
	})
}

// TestBigSystemRouteSpeed measures the list routes on a big system: 3,000
// people with 3,000 extensions and 6,000 devices, 50 queues of 20 agents
// and 5,000 sessions. It takes a while on PostgreSQL, so it runs only
// with NEOPBX_BIG_SYSTEM=1; the pull requests that change these routes
// quote what it logs.
func TestBigSystemRouteSpeed(t *testing.T) {
	if os.Getenv("NEOPBX_BIG_SYSTEM") != "1" {
		t.Skip("set NEOPBX_BIG_SYSTEM=1 to measure the routes on a big system")
	}
	eachDB(t, func(t *testing.T, db *store.DB) {
		s, pres := bigServer(t, db)
		owner := s.setup()
		deptA := parseInt64(t, defaultDepartment(t, owner))
		deptB := parseInt64(t, s.department(owner, "Sales"))
		seedBigSystem(t, db, deptA, deptB, s.clock.Now(), bigSystem{
			People: 3000, DevicesEach: 2, Sessions: 5000, Queues: 50, AgentsEach: 20, Breaks: 100,
		})
		pres.Invalidate()
		routes := []string{
			"/api/people?limit=50",
			"/api/people?limit=500",
			"/api/people?limit=50&offset=2000",
			"/api/people?limit=50&reach=no_device",
			"/api/people?limit=50&q=person%2012",
			"/api/sessions?limit=50",
			"/api/sessions?limit=50&offset=4000",
			"/api/supervisor/live",
			"/api/switchboard",
		}
		routes = append(routes, bigSystemExtraRoutes...)
		for _, path := range routes {
			owner.do("GET", path, nil).want(t, 200, "warm up "+path)
			var times []time.Duration
			size := 0
			for range 5 {
				start := time.Now()
				a := owner.do("GET", path, nil).want(t, 200, path)
				times = append(times, time.Since(start))
				size = len(a.raw)
			}
			sort.Slice(times, func(i, j int) bool { return times[i] < times[j] })
			t.Logf("%-40s best %8s  median %8s  %8.1f KB", path, times[0].Round(100*time.Microsecond),
				times[2].Round(100*time.Microsecond), float64(size)/1024)
		}
	})
}

// bigSystemExtraRoutes are routes the measurement adds when they exist.
var bigSystemExtraRoutes []string
