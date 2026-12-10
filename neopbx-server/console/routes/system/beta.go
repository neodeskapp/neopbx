package system

import (
	"net/http"

	"github.com/neodeskapp/neopbx/neopbx-server/console/kit"
)

type healthBeta struct {
	Name string `json:"name"`
}

// beta answers GET /api/health/beta, a scratch route of the
// generated-files proof.
func (h *handlers) beta(w http.ResponseWriter, r *http.Request) {
	kit.OK(w, r, healthBeta{Name: "beta"})
}
