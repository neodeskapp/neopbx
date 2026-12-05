package calling

import (
	"context"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// CheckDestination checks that a destination exists and, in
// multi-company mode, that it lies in the department. Features that point
// at destinations inside records of their own (the keys of an IVR menu)
// use it as DIDs and rules do.
func CheckDestination(ctx context.Context, q store.Querier, d *Destination, departmentID int64) error {
	return checkDestinationIn(ctx, q, d, departmentID)
}
