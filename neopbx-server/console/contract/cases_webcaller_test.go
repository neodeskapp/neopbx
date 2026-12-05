//go:build contract

package contract_test

import (
	"github.com/neodeskapp/neopbx/neopbx-server/console/contract"
)

// The web caller's credentials. A seeded person with an extension gets
// the store's web device (made on the first request) with a new random
// password; one without an extension gets no_extension. The password and
// the user name, which holds the device's id, differ on every run.
func init() {
	contract.Group("webcaller",
		contract.Case{Name: "credentials", Method: "POST", Path: "/api/webcaller/credentials",
			Volatile: []string{"?data.password", "?data.username"}},
	)
}
