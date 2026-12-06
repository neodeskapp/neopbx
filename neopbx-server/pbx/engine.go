package pbx

import "github.com/neodeskapp/neopbx/neopbx-server/engine"

// Engine returns the call engine, for parts that run inside it (queues).
func (s *Service) Engine() *engine.Engine { return s.eng }
