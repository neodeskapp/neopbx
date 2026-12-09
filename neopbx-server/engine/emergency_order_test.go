package engine

import (
	"context"
	"fmt"
	"math/rand"
	"slices"
	"testing"
)

// singleCompanyEmergencyOrder is the order every emergency call had
// before multi-company mode sorted the trunks by company (decision P71):
// the department's emergency trunk, the server's, then every trunk that
// is on, those that can carry the caller ID first, each part by id.
func singleCompanyEmergencyOrder(r *Routing, department string) []string {
	var out []string
	seen := map[string]bool{}
	add := func(id string) {
		t, ok := r.Trunks[id]
		if id == "" || seen[id] || !ok || !t.Enabled || t.Bridge != nil {
			return
		}
		seen[id] = true
		out = append(out, id)
	}
	add(r.emergencyRoute(department).TrunkID)
	add(r.Emergency.TrunkID)
	ids := sortedKeys(r.Trunks)
	for _, id := range ids {
		if !r.Trunks[id].HidesCallerID {
			add(id)
		}
	}
	for _, id := range ids {
		add(id)
	}
	return out
}

// randomRouting is a server with up to 12 trunks (some off, some bridges,
// some that hide the caller ID, each assigned to none, one or several of
// four departments) and emergency routes that may name a trunk that is
// off, a bridge or none at all.
func randomRouting(rng *rand.Rand) *Routing {
	depts := []string{"d1", "d2", "d3", "d4"}
	r := &Routing{Trunks: map[string]Trunk{}, DepartmentEmergency: map[string]EmergencyRoute{}}
	n := rng.Intn(13)
	pick := func() string {
		if n == 0 || rng.Intn(4) == 0 {
			return []string{"", "missing"}[rng.Intn(2)]
		}
		return fmt.Sprint(1 + rng.Intn(n))
	}
	for i := 1; i <= n; i++ {
		t := Trunk{ID: fmt.Sprint(i), Enabled: rng.Intn(4) != 0, Outbound: true, MainNumber: "+493023125000",
			HidesCallerID: rng.Intn(3) == 0, Departments: map[string]int{}}
		if rng.Intn(8) == 0 {
			t.Bridge = &BridgeLink{Prefix: "95"}
		}
		for _, d := range depts {
			if rng.Intn(3) == 0 {
				t.Departments[d] = 0
			}
		}
		r.Trunks[t.ID] = t
	}
	r.Emergency.TrunkID = pick()
	for _, d := range depts {
		if rng.Intn(2) == 0 {
			r.DepartmentEmergency[d] = EmergencyRoute{TrunkID: pick()}
		}
	}
	return r
}

// The order of an emergency call over random servers: single-company mode
// keeps the order it had, and multi-company mode tries exactly the same
// trunks, the chosen ones first as before, then the company's own, then
// those of no company, then other companies', each group with the trunks
// that hide the caller ID at its end. Only other companies' trunks nobody
// chose are a last resort.
func TestEmergencyOrderKeepsEveryTrunkOverRandomServers(t *testing.T) {
	rng := rand.New(rand.NewSource(911))
	plan := germany(t)
	for i := 0; i < 5000; i++ {
		r := randomRouting(rng)
		r.Plan = plan
		for _, dept := range []string{"", "d1", "d2", "d3", "d4", "d5"} {
			want := singleCompanyEmergencyOrder(r, dept)
			r.MultiCompany = false
			if got := r.EmergencyOrder(dept); !slices.Equal(got, want) {
				t.Fatalf("server %d, %q, single-company: order %v, want %v (%+v)", i, dept, got, want, r)
			}
			r.MultiCompany = true
			got := r.EmergencyOrder(dept)
			if len(got) != len(want) || !sameSet(got, want) {
				t.Fatalf("server %d, %q: multi-company tries %v, single-company %v (%+v)", i, dept, got, want, r)
			}
			chosen := r.EmergencyChosen(dept)
			k := 0
			for k < len(want) && chosen[want[k]] {
				k++
			}
			if !slices.Equal(got[:k], want[:k]) {
				t.Fatalf("server %d, %q: chosen trunks %v, want %v first", i, dept, got[:k], want[:k])
			}
			rank := func(id string) int {
				tr := r.Trunks[id]
				g := 2
				switch {
				case r.usable(tr, dept):
					g = 0
				case len(tr.Departments) == 0:
					g = 1
				}
				h := 0
				if tr.HidesCallerID {
					h = 1
				}
				return g*2 + h
			}
			for j := k + 1; j < len(got); j++ {
				a, b := got[j-1], got[j]
				if rank(a) > rank(b) || rank(a) == rank(b) && a > b {
					t.Fatalf("server %d, %q: %s before %s in %v", i, dept, a, b, got)
				}
			}
			u := Extension{ID: "x", Number: "201", DepartmentID: dept}
			d, err := Decide(context.Background(), NewMemoryDirectory(), r, u, Device{}, "112", false)
			if err != nil || d.Kind != DecideEmergency {
				t.Fatalf("decide %+v %v", d, err)
			}
			var ids []string
			for _, c := range d.Trunks {
				ids = append(ids, c.TrunkID)
				tr := r.Trunks[c.TrunkID]
				last := len(tr.Departments) > 0 && !r.usable(tr, dept) && !chosen[c.TrunkID]
				if c.LastResort != last {
					t.Fatalf("server %d, %q: trunk %s last resort %v, want %v", i, dept, c.TrunkID, c.LastResort, last)
				}
			}
			if !slices.Equal(ids, got) {
				t.Fatalf("server %d, %q: Decide tries %v, EmergencyOrder %v", i, dept, ids, got)
			}
		}
	}
}
