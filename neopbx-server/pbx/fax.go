package pbx

import (
	"context"

	"github.com/neodeskapp/neopbx/neopbx-server/engine"
)

// SendFax starts a fax call for an extension (engine.SendFax).
func (s *Service) SendFax(ctx context.Context, req engine.FaxSendRequest) (string, error) {
	if s == nil {
		return "", ErrOff
	}
	return s.eng.SendFax(ctx, req)
}
