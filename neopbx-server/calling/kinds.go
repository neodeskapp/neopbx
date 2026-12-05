package calling

import (
	"context"
	"slices"
	"sync"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// KindCheck finds the record a destination of a kind points at and
// answers its department. A record that does not exist answers
// ErrDestinationInvalid.
type KindCheck func(ctx context.Context, q store.Querier, id int64) (departmentID int64, err error)

var (
	kindsMu    sync.RWMutex
	kindChecks = map[string]KindCheck{}
)

// RegisterKind adds a destination kind of a later feature (an IVR menu, a
// ring group, a queue) with the check the store runs on every DID, rule
// and option that points at it. The feature's package calls it in an
// init function; the engine's resolver for the kind is registered where
// the server builds the engine.
func RegisterKind(kind string, check KindCheck) {
	kindsMu.Lock()
	defer kindsMu.Unlock()
	if !slices.Contains(Kinds, kind) {
		Kinds = append(Kinds, kind)
	}
	kindChecks[kind] = check
}

func kindCheck(kind string) (KindCheck, bool) {
	kindsMu.RLock()
	defer kindsMu.RUnlock()
	c, ok := kindChecks[kind]
	return c, ok
}

func knownKind(kind string) bool {
	kindsMu.RLock()
	defer kindsMu.RUnlock()
	return slices.Contains(Kinds, kind)
}

// CheckDestination checks that a destination exists and, in
// multi-company mode, that it lies in the department. Features that
// point at destinations (IVR options) use it like DIDs and rules do.
func CheckDestination(ctx context.Context, q store.Querier, d *Destination, departmentID int64) error {
	return checkDestinationIn(ctx, q, d, departmentID)
}
