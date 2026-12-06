package queues

import (
	"slices"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/fake"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
)

// In multi-company mode a queue offers its calls only to agents of its
// own company: an agent who moved to another company is not rung.
func TestAQueueOffersNoCallToAnAgentOfAnotherCompany(t *testing.T) {
	r := &engine.Routing{MultiCompany: true,
		Departments: map[engine.Ref]string{
			{Kind: Kind, ID: "q1"}:                        "d1",
			{Kind: engine.DestinationExtension, ID: "a1"}: "d1",
			{Kind: engine.DestinationExtension, ID: "a2"}: "d2",
			{Kind: engine.DestinationExtension, ID: "k1"}: "d1",
		},
		DepartmentKinds: map[engine.DestinationKind]bool{Kind: true, engine.DestinationExtension: true}}
	h := newHarness(t, func(c *engine.Config) { c.Routing = engine.StaticRouting{R: r} })
	h.agents(2, fake.Behaviour{})
	k := h.callers(1)
	h.dir.AddExtension(engine.Extension{ID: "k1", Number: "3001", Name: "Ext 3001", DepartmentID: "d1"})
	h.load(h.queue("q1", "801", RingAll, 2))
	k[0].Dial("801")
	h.advance(time.Second)
	if got := h.ringing(); !slices.Equal(got, []string{"a1"}) {
		t.Fatalf("ringing %v, want only a1", got)
	}
	k[0].HangUp()
	h.assertClean()
}
