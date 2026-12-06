package meetings

import (
	"io"
	"net/http"
)

// EventsHandler takes LiveKit's webhooks: POST /sfu-events, signed with
// the SFU's key over the SHA-256 of the body. The server serves it on a
// listener of its own on the loopback address (NEOPBX_MEETINGS_EVENTS_PORT),
// outside the console, so nothing outside the machine reaches it.
func (s *Service) EventsHandler() http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("POST /sfu-events", func(w http.ResponseWriter, r *http.Request) {
		body, err := io.ReadAll(io.LimitReader(r.Body, 1<<20))
		if err != nil {
			http.Error(w, "unreadable body", http.StatusBadRequest)
			return
		}
		if s.sfu == nil {
			http.Error(w, "meetings are off", http.StatusServiceUnavailable)
			return
		}
		ev, err := s.sfu.ReadEvent(body, r.Header.Get("Authorization"))
		if err != nil {
			http.Error(w, "not signed by the SFU", http.StatusUnauthorized)
			return
		}
		if err := s.HandleEvent(r.Context(), ev); err != nil {
			s.log.Warn("an SFU event was not applied", "event", ev.Event, "err", err)
			http.Error(w, "not applied", http.StatusInternalServerError)
			return
		}
		w.WriteHeader(http.StatusNoContent)
	})
	return mux
}
