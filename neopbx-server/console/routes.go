package console

import (
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/kit"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/certificates"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/departments"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/languages"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/me"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/pbx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/roles"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/shell"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/signin"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/system"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/tokens"
	"github.com/neodeskapp/neopbx/neopbx-server/console/routes/users"
)

// registerRoutes switches the route groups on. A new group is one line
// here; its routes go into openapi/openapi.json in the same change. The
// account groups need the sign-in service, which exists when the server
// has a store.
func registerRoutes(d *kit.Deps, a *authn.Service) {
	system.Register(d)
	languages.Register(d)
	pbx.Register(d)
	if a == nil {
		return
	}
	signin.Register(d, a)
	certificates.Register(d, a)
	shell.Register(d, a)
	users.Register(d, a)
	departments.Register(d, a)
	roles.Register(d, a)
	tokens.Register(d, a)
	me.Register(d, a)
}
