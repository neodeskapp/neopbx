package fax

import (
	"errors"
	"testing"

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
