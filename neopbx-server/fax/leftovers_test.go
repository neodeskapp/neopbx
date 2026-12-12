package fax

import (
	"errors"
	"sync"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store/storetest"
)

// Sending a fax again is refused at once when its sender could not send
// it at the next try (#1530): the sender without an extension is told
// fax_no_extension, anyone else fax_sender_left, and nothing is queued.
func TestARetryIsRefusedWhenItsSenderCannotSend(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		f := newFixture(t, db)
		jana := f.account("jana", "jana@fernhill.example", f.main)
		rita := f.account("rita", "rita@fernhill.example", f.main)
		ext := f.extension("201", f.main, jana)
		f.ensure()
		own := f.personBox(jana)
		x, err := f.submit(jana, own, "03023125950", pngUpload(t), false)
		if err != nil {
			t.Fatal(err)
		}
		nothing := func(tx *store.Tx) error { return nil }
		if x, err = f.s.Cancel(f.ctx, x, nothing); err != nil || x.Status != StatusCancelled {
			t.Fatalf("cancel %+v %v", x, err)
		}
		f.giveExtension(ext, 0)
		if _, err := f.s.Retry(f.ctx, x, jana, nothing); !errors.Is(err, ErrNoExtension) {
			t.Errorf("jana without an extension sends again: %v", err)
		}
		if _, err := f.s.Retry(f.ctx, x, rita, nothing); !errors.Is(err, ErrSenderLeft) {
			t.Errorf("someone else sends jana's fax again: %v", err)
		}
		if got, _ := GetFax(f.ctx, db, x.ID); got.Status != StatusCancelled {
			t.Fatalf("the refused fax is %s", got.Status)
		}
		f.giveExtension(ext, jana)
		if got, err := f.s.Retry(f.ctx, x, jana, nothing); err != nil || got.Status != StatusQueued {
			t.Fatalf("jana with her extension again: %+v %v", got, err)
		}
	})
}

// Cancelling a fax whose call runs writes one audit entry however often
// the request is repeated while the call ends, and a cancel that read the
// fax as queued just before the queue started it stops it instead of
// answering fax_not_cancellable (#1518).
func TestCancellingAFaxIsAuditedOnceAndWinsTheRace(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		f := newFixture(t, db)
		jana, b := f.sender()
		x, err := f.submit(jana, b, "03023125950", pngUpload(t), false)
		if err != nil {
			t.Fatal(err)
		}
		queued, _ := GetFax(f.ctx, db, x.ID)
		snd := &cancelSender{f: f, pagesDone: 0, delay: 400 * time.Millisecond}
		f.s.Attach(snd)
		f.s.RunOnce(f.ctx)
		if cur, _ := GetFax(f.ctx, db, x.ID); cur.Status != StatusSending {
			t.Fatalf("not started: %s", cur.Status)
		}
		var mu sync.Mutex
		audited := 0
		audit := func(tx *store.Tx) error { mu.Lock(); audited++; mu.Unlock(); return nil }
		type answer struct {
			f   Fax
			err error
		}
		answers := make(chan answer, 3)
		// The first request still holds the fax as queued: the queue
		// started it since.
		go func() { got, err := f.s.Cancel(f.ctx, queued, audit); answers <- answer{got, err} }()
		for range 2 {
			go func() {
				cur, _ := GetFax(f.ctx, db, x.ID)
				got, err := f.s.Cancel(f.ctx, cur, audit)
				answers <- answer{got, err}
			}()
		}
		for range 3 {
			a := <-answers
			if a.err != nil || a.f.Status != StatusCancelled {
				t.Errorf("a cancel answered %+v %v", a.f.Status, a.err)
			}
		}
		if audited != 1 {
			t.Errorf("%d audit entries for one cancelled fax", audited)
		}
	})
}
