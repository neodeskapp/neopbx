//go:build contract

package contract_test

import (
	"github.com/neodeskapp/neopbx/neopbx-server/console/contract"
)

// The scratch route of the generated-files proof.
func init() {
	contract.Group("health-alpha",
		contract.Case{Name: "get", Path: "/api/health/alpha"},
	)
}
