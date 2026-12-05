package kit

import (
	"context"
	"net/http"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"

	"github.com/neodeskapp/neopbx/neopbx-server/console/config"
	"github.com/neodeskapp/neopbx/neopbx-server/console/housekeeping"
	"github.com/neodeskapp/neopbx/neopbx-server/console/i18n"
	"github.com/neodeskapp/neopbx/neopbx-server/console/jobs"
	"github.com/neodeskapp/neopbx/neopbx-server/console/limits"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/console/ws"
	"github.com/neodeskapp/neopbx/neopbx-server/events"
	"github.com/neodeskapp/neopbx/neopbx-server/metrics"
	"github.com/neodeskapp/neopbx/neopbx-server/pbx"
)

// Deps is what a route group gets in Register: the route table, the
// server's services, and the guards as methods (guards.go).
//
// A field a test leaves nil is a service the group under test does not
// use; the server fills every field.
type Deps struct {
	// Router is the route table, behind the whole pipeline.
	Router *Router

	Config  *config.Config
	Store   *store.DB
	Bus     *events.Bus
	I18n    *i18n.Bundle
	Limits  *limits.Set
	Sockets *ws.Registry
	Jobs    *jobs.Registry
	// Housekeeping takes the retention rules of the parts' tables.
	Housekeeping *housekeeping.Service
	// Metrics is nil when NEOPBX_METRICS is off.
	Metrics *metrics.Collector

	// PBX is the link to Asterisk, nil when NEOPBX_ASTERISK is off. Its
	// methods answer as "off" on nil.
	PBX *pbx.Service
	// Calling is the store of core calling: extensions, devices, trunks,
	// DIDs, rules and the call journal. Nil without a store.
	Calling *calling.Store

	// Version, Commit and BuildDate describe the running build.
	Version, Commit, BuildDate string

	// Permitted reports whether the request's identity has a permission
	// ("metrics.view", "extension.edit"). The permissions part sets it;
	// until then nil, and every permission guard refuses. err is a failed
	// lookup, answered 503.
	Permitted func(r *http.Request, permission string) (bool, error)

	// Restart asks the process to stop and exit with status 3, which the
	// service manager answers with a start. nil in tests.
	Restart func()
}

// Job adds background work that runs while the server does. run must
// return when its context ends.
func (d *Deps) Job(name string, run func(ctx context.Context)) {
	d.Jobs.Add(name, run)
}
