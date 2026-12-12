// Package notifications connects the call engine, chat and voicemail to
// the server's browser and mobile push transports.
package notifications

import (
	"context"
	"sync"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/logging"
	"github.com/neodeskapp/neopbx/neopbx-server/mobilepush"
	"github.com/neodeskapp/neopbx/neopbx-server/webpush"
)

type Notifier struct {
	browser *webpush.Notifier
	web     *webpush.Service
	mobile  *mobilepush.Service
	chat    chan chatNotice
}

type chatNotice struct {
	accounts []int64
	id       string
	at       time.Time
}

func New(web *webpush.Service, mobile *mobilepush.Service) *Notifier {
	n := &Notifier{web: web, mobile: mobile, chat: make(chan chatNotice, 128)}
	if web != nil {
		n.browser = webpush.NewNotifier(web)
	}
	return n
}

func (n *Notifier) Publish(e engine.LiveEvent) {
	if n.browser != nil {
		n.browser.Publish(e)
	}
	if n.mobile != nil {
		n.mobile.Publish(e)
	}
}

func (n *Notifier) SetConnected(connected func(string) bool) {
	if n.browser != nil {
		n.browser.SetConnected(connected)
	}
}

func (n *Notifier) Wakeable(id string) bool {
	return n.mobile.Wakeable(id)
}

// Silent reports a registered device not heard from lately (mobilepush).
func (n *Notifier) Silent(id string) bool {
	return n.mobile.Silent(id)
}

func (n *Notifier) Chat(browser, mobile []int64, id string, at time.Time) {
	if n.mobile != nil {
		n.mobile.Message(mobile, id, at)
	}
	if n.web != nil && len(browser) > 0 {
		select {
		case n.chat <- chatNotice{accounts: append([]int64(nil), browser...), id: id, at: at}:
		default:
			logging.Logf("push", "browser chat push queue is full")
		}
	}
}

func (n *Notifier) Voicemail(box, message int64, at time.Time) {
	if n.mobile != nil {
		n.mobile.Voicemail(box, message, at)
	}
}

// Fax wakes the phones of accounts for a fax (fax.Service.SetPush).
func (n *Notifier) Fax(accounts []int64, fax int64, at time.Time) {
	if n.mobile != nil {
		n.mobile.Fax(accounts, fax, at)
	}
}

func (n *Notifier) Run(ctx context.Context) {
	var wg sync.WaitGroup
	if n.browser != nil {
		wg.Go(func() { n.browser.Run(ctx) })
	}
	if n.mobile != nil {
		wg.Go(func() { n.mobile.Run(ctx) })
	}
	defer wg.Wait()
	for {
		select {
		case <-ctx.Done():
			return
		case notice := <-n.chat:
			_, _, err := n.web.SendTo(ctx, notice.accounts, webpush.Message{Type: "chat", ConversationID: notice.id, At: httpx.TimeOf(notice.at).String()})
			if err != nil {
				logging.Logf("push", "browser chat push: %v", err)
			}
		}
	}
}

var _ engine.Sink = (*Notifier)(nil)
