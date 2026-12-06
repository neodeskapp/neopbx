package supervisor

import (
	"context"
	"strconv"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/events"
	"github.com/neodeskapp/neopbx/neopbx-server/live"
	"github.com/neodeskapp/neopbx/neopbx-server/queues/queuestore"
)

// queueAudience is how long PushQueues keeps a queue's department and
// supervisors before it reads them again.
const queueAudience = 5 * time.Second

type audience struct {
	department  string
	supervisors []string
	at          time.Time
}

// PushQueues turns the queue engine's queue_changed events into live
// messages for the console's events socket (type queue.changed), for
// queue.view in the queue's department and the queue's supervisors. It
// runs until ctx ends.
func PushQueues(ctx context.Context, db *store.DB, bus *events.Bus) {
	if bus == nil {
		return
	}
	sub := bus.SubscribeBuffered(queuestore.EventQueueChanged, 1024)
	defer bus.Unsubscribe(sub)
	cache := map[string]audience{}
	for {
		select {
		case <-ctx.Done():
			return
		case ev, ok := <-sub.Ch:
			if !ok {
				return
			}
			q := QueueMessage(ev.Data)
			a, ok := cache[q.ID]
			if !ok || time.Since(a.at) > queueAudience {
				a = readAudience(ctx, db, q.ID)
				cache[q.ID] = a
			}
			q.DepartmentID = a.department
			if q.DepartmentID == "" {
				continue
			}
			live.PublishQueue(bus, q, httpx.TimeOf(time.Now()), a.supervisors)
		}
	}
}

func readAudience(ctx context.Context, db *store.DB, queueID string) audience {
	a := audience{at: time.Now()}
	id, err := strconv.ParseInt(queueID, 10, 64)
	if err != nil {
		return a
	}
	var dept int64
	if err := db.QueryRow(ctx, `SELECT department_id FROM queues WHERE id = ?`, id).Scan(&dept); err != nil {
		return a
	}
	a.department = strconv.FormatInt(dept, 10)
	sup, _ := ids(ctx, db, `SELECT extension_id FROM queue_supervisors WHERE queue_id = ?`, id)
	for _, s := range sup {
		a.supervisors = append(a.supervisors, strconv.FormatInt(s, 10))
	}
	return a
}

// QueueMessage reads the data of a queue_changed event.
func QueueMessage(data map[string]string) live.Queue {
	n := func(k string) int {
		v, _ := strconv.Atoi(data[k])
		return v
	}
	q := live.Queue{ID: data["queue_id"], Waiting: n("waiting"), Agents: live.QueueAgents{
		Available: n("agents_available"), Ringing: n("agents_ringing"), Busy: n("agents_busy"),
		WrapUp: n("agents_wrap_up"), OnBreak: n("agents_on_break"), LoggedOut: n("agents_logged_out"),
	}}
	if s := data["longest_waiting_since"]; s != "" {
		if t, err := httpx.ParseTime(s); err == nil {
			ht := httpx.TimeOf(t)
			q.LongestWaitingSince = &ht
		}
	}
	return q
}
