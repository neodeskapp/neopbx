package contract

import (
	"fmt"
	"net/http"
	"sort"
	"strings"
	"testing"
)

// Exclusion leaves a route out of one layer, with the reason.
type Exclusion struct {
	// ID is the route's ID as openapi.json writes it: "POST /api/auth/logout".
	ID     string
	Reason string
}

func exclusionIndex(list []Exclusion) map[string]Exclusion {
	out := make(map[string]Exclusion, len(list))
	for _, e := range list {
		out[e.ID] = e
	}
	return out
}

// Coverage is which routes the two layers send a request to.
type Coverage struct {
	// Routes counts the routes of openapi.json. The matrix is built from
	// the same list, so each has a matrix line or a reason on the skip list.
	Routes int
	// NoCase are the routes no case covers and caseExclusions does not
	// name.
	NoCase []string
	// Problems are mistakes in the tables: an exclusion of a route that
	// does not exist, without a reason, or of a route that is covered
	// after all.
	Problems []string
}

// CoverageOf works out the coverage of a route list by the matrix and the
// given case groups. A case covers the routes it names in Covers and the
// route its method and path match; when several routes match, the one with
// the most literal path segments, as the server would pick.
func CoverageOf(routes []Route, groups []*CaseGroup) Coverage {
	cov := Coverage{Routes: len(routes)}
	known := map[string]bool{}
	for _, route := range routes {
		known[route.ID] = true
	}
	byCase := map[string]bool{}
	for _, group := range groups {
		for _, c := range group.Cases {
			for _, id := range c.Covers {
				if !known[id] {
					cov.Problems = append(cov.Problems, fmt.Sprintf("case %s/%s covers %q, which openapi.json does not have", group.Name, c.Name, id))
				}
				byCase[id] = true
			}
			if id := matchingRoute(routes, c.Method, c.Path); id != "" {
				byCase[id] = true
			}
		}
	}
	skips, excluded := exclusionIndex(matrixSkips), exclusionIndex(caseExclusions)
	for name, list := range map[string][]Exclusion{"the matrix's skip list": matrixSkips, "caseExclusions": caseExclusions} {
		for _, e := range list {
			if !known[e.ID] {
				cov.Problems = append(cov.Problems, fmt.Sprintf("%s names %q, which openapi.json does not have", name, e.ID))
			}
			if strings.TrimSpace(e.Reason) == "" {
				cov.Problems = append(cov.Problems, fmt.Sprintf("%s leaves out %q without a reason", name, e.ID))
			}
		}
	}
	for _, route := range routes {
		// The matrix is built from the same list: a route it skips has its
		// reason there, and needs a case all the more
		if _, skipped := skips[route.ID]; skipped {
			if _, isExcluded := excluded[route.ID]; isExcluded {
				cov.Problems = append(cov.Problems, fmt.Sprintf("%q is left out of the matrix and of the cases: give it a case", route.ID))
			}
		}
		_, isExcluded := excluded[route.ID]
		switch {
		case byCase[route.ID] && isExcluded:
			cov.Problems = append(cov.Problems, fmt.Sprintf("caseExclusions leaves out %q, but a case covers it: drop the exclusion", route.ID))
		case !byCase[route.ID] && !isExcluded:
			cov.NoCase = append(cov.NoCase, route.ID)
		}
	}
	sort.Strings(cov.Problems)
	return cov
}

// matchingRoute finds the route a request goes to, or "".
func matchingRoute(routes []Route, method, requestPath string) string {
	if method == http.MethodHead {
		method = http.MethodGet
	}
	best, bestLiterals := "", -1
	for _, route := range routes {
		if route.Method != method {
			continue
		}
		if literals, ok := matchRoute(route.Path, requestPath); ok && literals > bestLiterals {
			best, bestLiterals = route.ID, literals
		}
	}
	return best
}

// CheckCoverage is the coverage test: every route of openapi.json has a
// matrix line or a reason on the matrix's skip list, and a case or a
// reason in caseExclusions. It needs no server.
func CheckCoverage(t *testing.T) {
	routes, err := LoadRoutes(nil)
	if err != nil {
		t.Fatalf("%v", err)
	}
	cov := CoverageOf(routes, Groups())
	for _, problem := range cov.Problems {
		t.Errorf("%s", problem)
	}
	plan := PlanMatrix(routes)
	t.Logf("%d routes: %d in the matrix, %d skipped by it; %d without a case",
		cov.Routes, cov.Routes-len(plan.Skipped), len(plan.Skipped), len(cov.NoCase))
	if len(cov.NoCase) > 0 {
		t.Errorf("%d routes have no case and no reason in caseExclusions:\n    %s", len(cov.NoCase), strings.Join(cov.NoCase, "\n    "))
	}
}
