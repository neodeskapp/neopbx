package meetings

import (
	"crypto/subtle"
	"net/netip"
	"strings"
	"time"
)

// Passcode attempts (#580). Wrong passcodes are counted per address: ten
// from one address (an IPv6 network /64 counts as one) for one meeting in
// 15 minutes stop that address for the rest of the 15 minutes. A meeting
// that got many wrong ones from everywhere is only slowed down: one try
// every two seconds, so nobody with the link can lock its real guests
// out, while guessing a six-digit passcode takes weeks. The table of
// counts holds at most maxAttemptKeys entries; when it is full the
// entries of the oldest tries go first.
const (
	attemptsPerAddress = 10
	addressWindow      = 15 * time.Minute
	meetingSlowAfter   = 30
	meetingWindow      = time.Hour
	meetingInterval    = 2 * time.Second
	maxAttemptKeys     = 10000
)

// sameCode compares a passcode in constant time.
func sameCode(got, want string) bool {
	return subtle.ConstantTimeCompare([]byte(got), []byte(want)) == 1
}

// attemptAddress is the part of an address attempts count for: the /64
// of an IPv6 address, the address itself otherwise ("tel:<number>" for a
// caller).
func attemptAddress(ip string) string {
	a, err := netip.ParseAddr(strings.TrimSpace(ip))
	if err != nil {
		return ip
	}
	a = a.Unmap()
	if a.Is4() {
		return a.String()
	}
	p, err := a.Prefix(64)
	if err != nil {
		return a.String()
	}
	return p.String()
}

// allowAttempt reports whether another passcode may be tried from an
// address for a meeting; fail records a wrong one.
func (s *Service) allowAttempt(link, ip string, fail bool) bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	now := s.now()
	byAddress, byMeeting := "a\x00"+link+"\x00"+attemptAddress(ip), "m\x00"+link
	a, m := s.recent(byAddress, now), s.recent(byMeeting, now)
	if len(a) >= attemptsPerAddress {
		return false
	}
	if len(m) >= meetingSlowAfter && now.Sub(m[len(m)-1]) < meetingInterval {
		return false
	}
	if fail {
		s.record(byAddress, append(a, now))
		if len(m) >= meetingSlowAfter {
			// Only the newest count: the meeting stays slow while they come.
			m = m[len(m)-meetingSlowAfter+1:]
		}
		s.record(byMeeting, append(m, now))
	}
	return true
}

// recent is the tries of a key within its window; the key goes when none
// are left.
func (s *Service) recent(key string, now time.Time) []time.Time {
	window := addressWindow
	if strings.HasPrefix(key, "m\x00") {
		window = meetingWindow
	}
	list := s.attempts[key]
	i := 0
	for i < len(list) && now.Sub(list[i]) > window {
		i++
	}
	list = list[i:]
	if len(list) == 0 {
		delete(s.attempts, key)
	} else {
		s.attempts[key] = list
	}
	return list
}

// record keeps a key's tries, making room in a full table first.
func (s *Service) record(key string, list []time.Time) {
	if _, ok := s.attempts[key]; !ok && len(s.attempts) >= maxAttemptKeys {
		now := s.now()
		for k := range s.attempts {
			s.recent(k, now)
		}
		for len(s.attempts) >= maxAttemptKeys {
			oldest, at := "", now
			for k, l := range s.attempts {
				if last := l[len(l)-1]; oldest == "" || last.Before(at) {
					oldest, at = k, last
				}
			}
			delete(s.attempts, oldest)
		}
	}
	s.attempts[key] = list
}
