package system

import (
	"net/http"

	"github.com/neodeskapp/neopbx/neopbx-server/console/kit"
)

type healthAlpha struct {
	Name string `json:"name"`
}

// alpha answers GET /api/health/alpha, a scratch route of the
// generated-files proof.
func (h *handlers) alpha(w http.ResponseWriter, r *http.Request) {
	kit.OK(w, r, healthAlpha{Name: "alpha"})
}
