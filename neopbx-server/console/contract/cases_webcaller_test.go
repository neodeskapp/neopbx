//go:build contract

package contract_test

import (
	"github.com/neodeskapp/neopbx/neopbx-server/console/contract"
)

// The web caller's credentials. The test stack has no extensions yet, so
// a signed-in person gets no_extension and nobody gets a password.
func init() {
	contract.Group("webcaller",
		contract.Case{Name: "credentials", Method: "POST", Path: "/api/webcaller/credentials"},
	)
}
