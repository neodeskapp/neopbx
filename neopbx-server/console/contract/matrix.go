package contract

import (
	"fmt"
	"hash/fnv"
	"net/http"
	"path/filepath"
	"sort"
	"strings"
	"testing"
	"time"
)

// The matrix sends one placeholder request per route for every role. It
// shows who may call what, what a refusal looks like, what the CSRF check
// and the validation of an empty body answer, and which headers go out.
// What a route does with real input is for the cases.

// MatrixEntry is one request of the matrix.
type MatrixEntry struct {
	// ID names the entry: the route's ID, or the route's ID with HEAD in
	// place of GET for the HEAD sample.
	ID    string
	Route Route
	// Method and Path are what is sent. Path has the placeholders filled in.
	Method string
	Path   string
	// Body is "{}" for writes and empty for reads.
	Body []byte
}

// MatrixPlan is the matrix for a route list: what is sent, in order, and
// what is left out.
type MatrixPlan struct {
	// Reads are the GET and HEAD requests, Writes all others. Per role the
	// reads go first.
	Reads, Writes []MatrixEntry
	// Skipped are the routes on the skip list.
	Skipped []Exclusion
}

// headEvery picks the GET routes that are also sent as HEAD: about one in
// n, by a hash of the route's ID. The pick of a route depends on its ID
// alone, so adding or removing a route changes no other route's HEAD
// golden (#830).
const headEvery = 11

// sentAsHead reports whether the GET route id is in the HEAD sample.
func sentAsHead(id string) bool {
	h := fnv.New32a()
	_, _ = h.Write([]byte(id))
	return h.Sum32()%headEvery == 0
}

// PlanMatrix builds the matrix for a route list. The order is the order of
// the list, so the same list always gives the same requests.
func PlanMatrix(routes []Route) MatrixPlan {
	var plan MatrixPlan
	skips := exclusionIndex(matrixSkips)
	for _, route := range routes {
		if skip, ok := skips[route.ID]; ok {
			plan.Skipped = append(plan.Skipped, skip)
			continue
		}
		entry := MatrixEntry{ID: route.ID, Route: route, Method: route.Method, Path: matrixPath(route)}
		switch route.Method {
		case http.MethodGet:
			plan.Reads = append(plan.Reads, entry)
			if matrixHeadInCases[route.ID] {
				continue
			}
			if sentAsHead(route.ID) {
				head := entry
				head.Method = http.MethodHead
				head.ID = http.MethodHead + strings.TrimPrefix(route.ID, http.MethodGet)
				plan.Reads = append(plan.Reads, head)
			}
		default:
			entry.Body = []byte("{}")
			plan.Writes = append(plan.Writes, entry)
		}
	}
	return plan
}

// Entries lists every request of the plan, reads first.
func (p MatrixPlan) Entries() []MatrixEntry {
	return append(append([]MatrixEntry{}, p.Reads...), p.Writes...)
}

// matrixPath is the path the matrix sends for a route: the route's path
// with a placeholder for each parameter, and the route's query when
// matrixQueries has one.
func matrixPath(route Route) string {
	target := FillPath(route.Path, func(name string) string {
		if value, ok := matrixRouteParams[route.ID][name]; ok {
			return value
		}
		return MissingID
	})
	if query := matrixQueries[route.ID]; query != "" {
		target += "?" + query
	}
	return target
}

// slug is the name of the entry's golden file: the method that is sent
// and the route's path.
func (e MatrixEntry) slug() string {
	return routeSlug(e.Method, e.Route.Path)
}

func (e MatrixEntry) testName() string {
	return e.Route.Group + "." + e.slug()
}

func (e MatrixEntry) request() Request {
	r := Request{Method: e.Method, Path: e.Path}
	if len(e.Body) > 0 {
		r.Body, r.ContentType = e.Body, "application/json"
	}
	return r
}

func (e MatrixEntry) slot() *slot {
	info := RequestInfo{Method: e.Method, Path: e.Path}
	if len(e.Body) > 0 {
		info.Body = map[string]any{}
	}
	sl := newSlot("matrix", e.Route.Group, e.slug(), e.ID, info)
	sl.rec.Volatile = matrixVolatile[e.Route.ID]
	sl.rec.VolatileHeaders = matrixVolatileHeaders[e.Route.ID]
	return sl
}

// RunMatrix is the matrix test. For each role in AllRoles it signs in and
// sends every read, then every write, one after the other. The sign-in
// answers are part of the matrix (golden matrix/_session/sign-in.json).
func RunMatrix(t *testing.T) {
	s := suiteFor(t)
	routes, err := LoadRoutes(nil)
	if err != nil {
		t.Fatalf("%v", err)
	}
	plan := PlanMatrix(routes)
	if problems := planProblems(routes, plan); len(problems) > 0 {
		t.Fatalf("the matrix cannot be built:\n    %s", strings.Join(problems, "\n    "))
	}

	signIn := newSlot("matrix", "_session", "sign-in", "sign-in",
		RequestInfo{Method: http.MethodPost, Path: "/api/auth/login", Notes: []string{"the account e2e_<role> with its password"}})
	slots := map[string]*slot{}
	ordered := []*slot{signIn}
	for _, entry := range plan.Entries() {
		sl := entry.slot()
		slots[entry.ID] = sl
		ordered = append(ordered, sl)
	}

	for _, role := range AllRoles {
		t.Run(string(role), func(t *testing.T) {
			sess, answer := s.freshSession(t, role)
			if answer != nil {
				t.Run("_session.sign-in", func(t *testing.T) {
					s.checkSchema(t, http.MethodPost, "/api/auth/login", *answer)
					s.judge(t, signIn, role, placeheld(*answer, nil))
				})
			}
			for _, entry := range plan.Entries() {
				t.Run(entry.testName(), func(t *testing.T) {
					s.note(role, entry.ID)
					start := time.Now()
					got := sess.Do(entry.request())
					s.Report.took(fmt.Sprintf("%s as %s", entry.ID, role), time.Since(start))
					s.checkSchema(t, entry.Method, strings.SplitN(entry.Path, "?", 2)[0], got)
					s.judge(t, slots[entry.ID], role, placeheld(got, nil))
					s.watch(t, sess, entry.ID, got, !isSafeMethod(entry.Method))
				})
			}
		})
	}
	s.flush(t, ordered)
	keep := map[string]bool{}
	for _, sl := range ordered {
		keep[filepath.Clean(sl.file(s.Settings.GoldenDir))] = true
	}
	s.prune(t, filepath.Join(s.Settings.GoldenDir, "matrix"), keep)
}

// planProblems checks a plan and its tables before anything is sent: two
// entries must not share a golden file, and every table names routes that
// exist.
func planProblems(routes []Route, plan MatrixPlan) []string {
	var problems []string
	files := map[string]string{}
	for _, entry := range plan.Entries() {
		name := entry.testName()
		if other, taken := files[name]; taken {
			problems = append(problems, fmt.Sprintf("%s and %s would share the golden %s", other, entry.ID, name))
		}
		files[name] = entry.ID
	}
	known := map[string]bool{}
	for _, route := range routes {
		known[route.ID] = true
	}
	tables := map[string][]string{}
	for id := range matrixRouteParams {
		tables["matrixRouteParams"] = append(tables["matrixRouteParams"], id)
	}
	for id := range matrixQueries {
		tables["matrixQueries"] = append(tables["matrixQueries"], id)
	}
	for id := range matrixVolatile {
		tables["matrixVolatile"] = append(tables["matrixVolatile"], id)
	}
	for id := range matrixVolatileHeaders {
		tables["matrixVolatileHeaders"] = append(tables["matrixVolatileHeaders"], id)
	}
	for table, ids := range tables {
		for _, id := range ids {
			if !known[id] {
				problems = append(problems, fmt.Sprintf("%s names %q, which openapi.json does not have", table, id))
			}
		}
	}
	sort.Strings(problems)
	return problems
}
