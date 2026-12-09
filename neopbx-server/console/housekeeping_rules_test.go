package console

import (
	"context"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// Every housekeeping rule the console registers runs on the migrated
// schema: a rule naming a key the table lacks fails at every run and its
// rows stay forever (known browsers had no "id").
func TestEveryHousekeepingRuleRunsOnTheSchema(t *testing.T) {
	eachDB(t, func(t *testing.T, db *store.DB) {
		s := newServer(t, db, nil)
		house := s.srv.Deps().Housekeeping
		if len(house.Rules()) == 0 {
			t.Fatal("no housekeeping rules registered")
		}
		if _, err := house.RunOnce(context.Background()); err != nil {
			t.Fatal(err)
		}
	})
}
