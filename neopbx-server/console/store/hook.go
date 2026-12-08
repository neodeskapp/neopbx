package store

import (
	"context"
	"sync/atomic"
)

// QueryHook sees every statement a DB and its transactions run, with the
// context it runs under. Tests count with it how many statements a route
// sends for one answer, so a list that reads row by row shows.
type QueryHook func(ctx context.Context, query string)

type hookHolder struct {
	fn atomic.Pointer[QueryHook]
}

func (h *hookHolder) see(ctx context.Context, query string) {
	if h == nil {
		return
	}
	if fn := h.fn.Load(); fn != nil {
		(*fn)(ctx, query)
	}
}

// SetQueryHook makes fn see every statement from now on, until the
// returned function takes it away again. nil takes the hook away.
func (d *DB) SetQueryHook(fn QueryHook) (restore func()) {
	var p *QueryHook
	if fn != nil {
		p = &fn
	}
	old := d.hook.fn.Swap(p)
	return func() { d.hook.fn.Store(old) }
}
