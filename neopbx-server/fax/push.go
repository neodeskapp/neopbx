package fax

import (
	"context"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/logging"
)

// PushFunc wakes the phones of accounts for a fax (mobilepush, through
// notifications.Notifier.Fax).
type PushFunc func(accounts []int64, fax int64, at time.Time)

// SetPush sends a notice to the phone app when a fax ends, as for a new
// voicemail: a fax received goes to the people who read its box (Readers,
// the boxes their app lists), a fax sent that went out or failed to the
// person who sent it. A fax received that brought no page, and a fax
// someone stopped, wake nobody.
func (s *Service) SetPush(fn PushFunc) {
	if fn == nil {
		s.push.Store(nil)
		return
	}
	s.push.Store(&fn)
}

// pushEnd hands the end of a fax to SetPush's function.
func (s *Service) pushEnd(ctx context.Context, f Fax, hook string) {
	fn := s.push.Load()
	if fn == nil {
		return
	}
	accounts, err := s.pushAccounts(ctx, f, hook)
	if err != nil {
		logging.Logf("fax", "WARN: fax %d: push: %v", f.ID, err)
		return
	}
	if len(accounts) > 0 {
		(*fn)(accounts, f.ID, s.now())
	}
}

// pushAccounts is who a fax's end wakes.
func (s *Service) pushAccounts(ctx context.Context, f Fax, hook string) ([]int64, error) {
	switch {
	case f.Direction == DirectionIn && hook == EventReceived:
		b, err := GetBox(ctx, s.o.DB, f.BoxID)
		if err != nil {
			return nil, err
		}
		return Readers(ctx, s.o.DB, b)
	case f.Direction == DirectionOut && (hook == EventSent || hook == EventFailed) && f.SentBy != nil:
		return []int64{*f.SentBy}, nil
	}
	return nil, nil
}
