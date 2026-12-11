package fax

import (
	"net/http"

	"github.com/neodeskapp/neopbx/neopbx-server/engine"
)

// ErrNoOwnBox refuses "take as fax" for a person who has no fax box of
// their own (a box of the kind user for their extension).
var ErrNoOwnBox = problem(http.StatusConflict, "fax_own_box_missing")

// OwnBox is the fax box a call taken as a fax goes into: the box of the
// kind user for the extension, the one with the lowest id when there are
// several. It reads the service's cache, like the engine's resolver.
func (s *Service) OwnBox(extensionID int64) (engine.Ref, error) {
	var best int64
	for id, b := range s.cache.Load().boxes {
		if b.Kind != KindUser || b.ExtensionID == nil || *b.ExtensionID != extensionID {
			continue
		}
		if best == 0 || id < best {
			best = id
		}
	}
	if best == 0 {
		return engine.Ref{}, ErrNoOwnBox
	}
	return engine.Ref{Kind: engine.DestinationFax, ID: idText(best)}, nil
}
