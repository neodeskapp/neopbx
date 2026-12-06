package console

import (
	"context"
	"strconv"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/kit"
	"github.com/neodeskapp/neopbx/neopbx-server/console/livepush"
)

// livePushCheckEvery overrides how often an open socket checks its
// holder, for tests; 0 is the service's default.
var livePushCheckEvery time.Duration

// startLivePush adds the console's events socket and the job that sends
// the live state to it, and answers the service (nil without sockets).
func startLivePush(d *kit.Deps, a *authn.Service) *livepush.Service {
	if d.Sockets == nil {
		return nil
	}
	push := livepush.New(livepush.Options{
		Bus: d.Bus, Auth: a, CheckEvery: livePushCheckEvery,
		Extension: func(ctx context.Context, accountID int64) (string, error) {
			x, found, err := calling.ExtensionOfAccount(ctx, d.Store, accountID)
			if err != nil || !found {
				return "", err
			}
			return strconv.FormatInt(x.ID, 10), nil
		},
		Dropped: func() int64 {
			n := d.Live.Dropped()
			if d.Bus != nil {
				n += d.Bus.Dropped()
			}
			return n
		},
	})
	push.Register(d.Sockets)
	if d.Jobs != nil {
		d.Jobs.Add("live push", push.Run)
	}
	return push
}
