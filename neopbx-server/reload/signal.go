package reload

import (
	"log"
	"os"
	"os/signal"
	"syscall"
)

// ListenSIGHUP runs the reload callbacks on every SIGHUP until done is
// closed. It blocks; call it in a goroutine.
func (h *Handler) ListenSIGHUP(done <-chan struct{}) {
	sigCh := make(chan os.Signal, 1)
	signal.Notify(sigCh, syscall.SIGHUP)
	defer signal.Stop(sigCh)

	log.Printf("[reload] Listening for SIGHUP (config reload)")
	for {
		select {
		case <-done:
			return
		case <-sigCh:
			log.Printf("[reload] Received SIGHUP, reloading configuration...")
			h.Execute()
		}
	}
}
