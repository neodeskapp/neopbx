package timesync

import (
	"context"
	"log"
	"sync"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
)

// Status is the last known clock synchronization state.
type Status struct {
	Synced        bool       `json:"synced"`
	OffsetMS      int64      `json:"offset_ms"`
	LastCheckAt   httpx.Time `json:"last_check_at"`
	NTPServer     string     `json:"ntp_server,omitempty"`
	Stratum       uint8      `json:"stratum,omitempty"`
	MaxSkewMS     int64      `json:"max_skew_ms"`
	LastError     string     `json:"last_error,omitempty"`
	OSClockSynced *bool      `json:"os_clock_synced,omitempty"`
}

// Config controls periodic NTP checks.
type Config struct {
	Servers      []string
	Interval     time.Duration
	QueryTimeout time.Duration
	MaxSkew      time.Duration
	// TrustOSNTP counts the clock as synced when no NTP server answers
	// but the operating system says its own NTP client has synced it.
	TrustOSNTP bool
	// OnStatus, when set, gets every status a check ends with, for the
	// store or the event bus.
	OnStatus func(Status)
}

// DefaultServers are the NTP servers asked when the configuration names
// none.
var DefaultServers = []string{"pool.ntp.org", "time.google.com", "time.cloudflare.com"}

// Service queries NTP at an interval and keeps the clock's health: the
// call journal, recordings and certificates all depend on a right clock.
type Service struct {
	cfg Config

	mu     sync.RWMutex
	status Status

	cancel context.CancelFunc
	wg     sync.WaitGroup
}

// NewService creates a time sync monitor.
func NewService(cfg Config) *Service {
	if len(cfg.Servers) == 0 {
		cfg.Servers = DefaultServers
	}
	if cfg.Interval <= 0 {
		cfg.Interval = 60 * time.Second
	}
	if cfg.QueryTimeout <= 0 {
		cfg.QueryTimeout = 5 * time.Second
	}
	if cfg.MaxSkew <= 0 {
		cfg.MaxSkew = 2 * time.Second
	}
	return &Service{
		cfg:    cfg,
		status: Status{MaxSkewMS: cfg.MaxSkew.Milliseconds()},
	}
}

// Start begins periodic NTP checks.
func (s *Service) Start(ctx context.Context) {
	if s.cancel != nil {
		return
	}
	runCtx, cancel := context.WithCancel(ctx)
	s.cancel = cancel
	s.wg.Add(1)
	go s.loop(runCtx)
	s.CheckNow()
}

// Stop stops background checks.
func (s *Service) Stop() {
	if s.cancel != nil {
		s.cancel()
		s.wg.Wait()
		s.cancel = nil
	}
}

func (s *Service) loop(ctx context.Context) {
	defer s.wg.Done()
	ticker := time.NewTicker(s.cfg.Interval)
	defer ticker.Stop()
	for {
		select {
		case <-ctx.Done():
			return
		case <-ticker.C:
			s.CheckNow()
		}
	}
}

// ApplyConfig takes new settings while the service runs (after SIGHUP).
// OnStatus stays what NewService was given.
func (s *Service) ApplyConfig(cfg Config) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if len(cfg.Servers) > 0 {
		s.cfg.Servers = append([]string(nil), cfg.Servers...)
	} else {
		s.cfg.Servers = DefaultServers
	}
	if cfg.Interval > 0 {
		s.cfg.Interval = cfg.Interval
	}
	if cfg.QueryTimeout > 0 {
		s.cfg.QueryTimeout = cfg.QueryTimeout
	}
	if cfg.MaxSkew > 0 {
		s.cfg.MaxSkew = cfg.MaxSkew
	}
	s.cfg.TrustOSNTP = cfg.TrustOSNTP
	s.status.MaxSkewMS = s.cfg.MaxSkew.Milliseconds()
}

// GetConfig returns the active NTP configuration.
func (s *Service) GetConfig() Config {
	s.mu.RLock()
	defer s.mu.RUnlock()
	return s.cfg
}

// CheckNow runs an immediate NTP check against configured servers.
func (s *Service) CheckNow() Status {
	var (
		bestOffset  time.Duration
		bestServer  string
		bestStratum uint8
		lastErr     error
		found       bool
	)

	s.mu.RLock()
	servers := append([]string(nil), s.cfg.Servers...)
	queryTimeout := s.cfg.QueryTimeout
	maxSkew := s.cfg.MaxSkew
	trustOSNTP := s.cfg.TrustOSNTP
	s.mu.RUnlock()

	for _, server := range servers {
		offset, stratum, err := QueryNTP(server, queryTimeout)
		if err != nil {
			lastErr = err
			log.Printf("[timesync] NTP query %s failed: %v", server, err)
			continue
		}
		if !found || absDuration(offset) < absDuration(bestOffset) {
			bestOffset = offset
			bestServer = server
			bestStratum = stratum
			found = true
		}
	}

	st := Status{
		LastCheckAt: httpx.TimeOf(time.Now().UTC()),
		MaxSkewMS:   maxSkew.Milliseconds(),
	}
	if osSync := osClockSyncedReader(); osSync != nil {
		st.OSClockSynced = osSync
	}

	if !found {
		if trustOSNTP && st.OSClockSynced != nil && *st.OSClockSynced {
			st.Synced = true
			st.NTPServer = "os:systemd-timesyncd"
			st.LastError = ""
			s.setStatus(st)
			s.persistStatus(st)
			return st
		}
		st.Synced = false
		if lastErr != nil {
			st.LastError = lastErr.Error()
		} else {
			st.LastError = "no NTP servers responded"
		}
		s.setStatus(st)
		s.persistStatus(st)
		return st
	}

	offsetMS := bestOffset.Milliseconds()
	st.OffsetMS = offsetMS
	st.NTPServer = bestServer
	st.Stratum = bestStratum
	st.Synced = absDuration(bestOffset) <= maxSkew
	if !st.Synced {
		st.LastError = "clock skew exceeds threshold"
	}

	s.setStatus(st)
	s.persistStatus(st)
	if !st.Synced {
		log.Printf("[timesync] WARNING: clock skew %dms (max %dms) via %s",
			offsetMS, maxSkew.Milliseconds(), bestServer)
	}
	return st
}

func (s *Service) setStatus(st Status) {
	s.mu.Lock()
	s.status = st
	s.mu.Unlock()
}

func (s *Service) persistStatus(st Status) {
	if s.cfg.OnStatus != nil {
		s.cfg.OnStatus(st)
	}
}

// GetStatus returns the cached synchronization state.
func (s *Service) GetStatus() Status {
	s.mu.RLock()
	defer s.mu.RUnlock()
	return s.status
}

// IsSynced reports whether the server clock is within configured skew.
func (s *Service) IsSynced() bool {
	s.mu.RLock()
	defer s.mu.RUnlock()
	return s.status.Synced
}

// OffsetMS returns the last measured offset in milliseconds.
func (s *Service) OffsetMS() int64 {
	s.mu.RLock()
	defer s.mu.RUnlock()
	return s.status.OffsetMS
}

func absDuration(d time.Duration) time.Duration {
	if d < 0 {
		return -d
	}
	return d
}

// osClockSyncedReader is overridden in tests.
var osClockSyncedReader = readOSClockSynced
