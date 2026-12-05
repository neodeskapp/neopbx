package reload

import (
	"log"
	"os"
	"os/signal"
	"syscall"
)

// ListenSIGHUP runs the reload callbacks on every SIGHUP until done is
// closed. SIGHUP is caught from the moment it returns, so a SIGHUP right
// after the start does not end the process; the callbacks run on a
// goroutine of their own.
func (h *Handler) ListenSIGHUP(done <-chan struct{}) {
	sigCh := make(chan os.Signal, 1)
	signal.Notify(sigCh, syscall.SIGHUP)
	go func() {
		defer signal.Stop(sigCh)
		for {
			select {
			case <-done:
				return
			case <-sigCh:
				log.Printf("[reload] SIGHUP: reading the settings and language files again")
				if err := h.Execute(); err != nil {
					log.Printf("[reload] WARN: %v", err)
				}
			}
		}
	}()
}
