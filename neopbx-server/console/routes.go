package console

import (
	"github.com/neodeskapp/neopbx/neopbx-server/console/kit"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/languages"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/pbx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/system"
)

// registerRoutes switches the route groups on. A new group is one line
// here; its routes go into openapi/openapi.json in the same change.
func registerRoutes(d *kit.Deps) {
	system.Register(d)
	languages.Register(d)
	pbx.Register(d)
}
