package console

import (
	"context"
	"slices"
	"strconv"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/kit"
	"github.com/neodeskapp/neopbx/neopbx-server/console/livepush"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/events"
	"github.com/neodeskapp/neopbx/neopbx-server/forwarding"
	"github.com/neodeskapp/neopbx/neopbx-server/live"
	"github.com/neodeskapp/neopbx/neopbx-server/logging"
)

// livePushCheckEvery overrides how often an open socket checks its
// holder, for tests; 0 is the service's default.
var livePushCheckEvery time.Duration

// startLivePush adds the console's events socket and the jobs that send
// live state, status changes and chat online changes to it, and answers
// the service (nil without sockets).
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
		OnOnline: func(accountID int64, online bool) {
			publishChatOnline(d, accountID, online)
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
		if d.Bus != nil && d.Store != nil {
			d.Jobs.Add("live status", func(ctx context.Context) {
				runStatusLivePush(ctx, d)
			})
		}
	}
	return push
}

// runStatusLivePush forwards user-selected status changes
// (forwarding.EventStatusChanged) onto /ws/console-events as
// extension.status for every account that may read that extension's
// status over HTTP.
func runStatusLivePush(ctx context.Context, d *kit.Deps) {
	sub := d.Bus.SubscribeBuffered(forwarding.EventStatusChanged, 256)
	defer d.Bus.Unsubscribe(sub)
	for {
		select {
		case <-ctx.Done():
			return
		case ev, ok := <-sub.Ch:
			if !ok {
				return
			}
			publishExtensionStatus(ctx, d, ev.Data)
		}
	}
}

func publishExtensionStatus(parent context.Context, d *kit.Deps, data map[string]string) {
	if d.Bus == nil || d.Store == nil || len(data) == 0 {
		return
	}
	extID, err := strconv.ParseInt(data["extension_id"], 10, 64)
	if err != nil || extID <= 0 {
		return
	}
	ctx, cancel := context.WithTimeout(parent, 5*time.Second)
	defer cancel()
	deptID, _ := strconv.ParseInt(data["department_id"], 10, 64)
	extNum := data["extension"]
	if extNum == "" || deptID <= 0 {
		if x, err := calling.GetExtension(ctx, d.Store, extID); err == nil {
			extNum = x.Number
			deptID = x.DepartmentID
		}
	}
	aud, err := statusAudience(ctx, d.Store, extID, deptID)
	if err != nil {
		logging.Logf("livepush", "WARN: status audience for extension %d: %v", extID, err)
		return
	}
	var until *httpx.Time
	if raw := data["until"]; raw != "" {
		if t, err := time.Parse(time.RFC3339Nano, raw); err == nil {
			u := httpx.TimeOf(t)
			until = &u
		}
	}
	deptText := ""
	if deptID > 0 {
		deptText = strconv.FormatInt(deptID, 10)
	}
	d.Bus.Publish(events.Event{Type: live.BusType, Payload: &live.Message{
		Type: live.TypeStatus,
		At:   httpx.TimeOf(time.Now()),
		Status: &live.ExtensionStatus{
			ExtensionID:  strconv.FormatInt(extID, 10),
			Extension:    extNum,
			DepartmentID: deptText,
			Status:       data["status"],
			Message:      data["message"],
			Until:        until,
		},
		Audience: aud,
	}})
}

// statusAudience returns the exact set of accounts that may read the
// extension's status over HTTP (GET /api/me/status, GET /api/presence,
// GET /api/extensions/{id}/status).
func statusAudience(ctx context.Context, db *store.DB, extID, deptID int64) (live.Audience, error) {
	aud := live.Audience{
		Permission:  "presence.view",
		Permissions: []string{"extension.view", "status.edit", "extension.edit"},
		Department:  deptID,
		Extensions:  []string{strconv.FormatInt(extID, 10)},
	}
	if deptID <= 0 {
		return aud, nil
	}
	multi, err := access.MultiCompany(ctx, db)
	if err != nil {
		return live.Audience{}, err
	}
	published, err := access.PublishedDepartments(ctx, db)
	if err != nil {
		return live.Audience{}, err
	}
	members := []int64{deptID}
	if !multi {
		if slices.Contains(published, deptID) {
			aud.PublishedDepartment = true
		}
		rows, err := db.Query(ctx, `SELECT viewer_department_id FROM presence_shares WHERE department_id = ? ORDER BY viewer_department_id`, deptID)
		if err != nil {
			return live.Audience{}, err
		}
		defer rows.Close()
		for rows.Next() {
			var v int64
			if err := rows.Scan(&v); err != nil {
				return live.Audience{}, err
			}
			if !slices.Contains(members, v) {
				members = append(members, v)
			}
		}
		if err := rows.Err(); err != nil {
			return live.Audience{}, err
		}
	}
	aud.MemberDepartments = members
	return aud, nil
}

// publishChatOnline publishes chat.online when an account's active
// console-events socket count transitions between zero and one. Only
// accounts that may see the person in GET /api/chat/people or share a
// chat_members conversation receive it.
func publishChatOnline(d *kit.Deps, accountID int64, online bool) {
	if d.Bus == nil || d.Store == nil || accountID <= 0 {
		return
	}
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	aud, err := chatOnlineAudience(ctx, d.Store, accountID)
	if err != nil {
		logging.Logf("livepush", "WARN: chat online audience for account %d: %v", accountID, err)
		return
	}
	state := online
	d.Bus.Publish(events.Event{Type: live.BusType, Payload: &live.Message{
		Type: live.TypeChatOnline,
		At:   httpx.TimeOf(time.Now()),
		Chat: &live.Chat{
			AccountID: strconv.FormatInt(accountID, 10),
			Online:    &state,
		},
		Audience: aud,
	}})
}

func chatOnlineAudience(ctx context.Context, db *store.DB, accountID int64) (live.Audience, error) {
	multi, err := access.MultiCompany(ctx, db)
	if err != nil {
		return live.Audience{}, err
	}
	published, err := access.PublishedDepartments(ctx, db)
	if err != nil {
		return live.Audience{}, err
	}
	depts, err := queryInt64s(ctx, db, `SELECT department_id FROM memberships WHERE account_id = ? ORDER BY department_id`, accountID)
	if err != nil {
		return live.Audience{}, err
	}
	accounts, err := queryInt64s(ctx, db, `SELECT DISTINCT m2.account_id FROM chat_members m1
		JOIN chat_members m2 ON m2.conversation_id = m1.conversation_id
		WHERE m1.account_id = ? ORDER BY m2.account_id`, accountID)
	if err != nil {
		return live.Audience{}, err
	}
	if !slices.Contains(accounts, accountID) {
		accounts = append(accounts, accountID)
	}
	aud := live.Audience{Accounts: accounts}
	if len(depts) > 0 {
		aud.Permission = "presence.view"
		aud.Departments = depts
		aud.MemberDepartments = depts
		if !multi {
			for _, d := range depts {
				if slices.Contains(published, d) {
					aud.PublishedDepartment = true
					break
				}
			}
		}
	}
	return aud, nil
}

func queryInt64s(ctx context.Context, db *store.DB, query string, args ...any) ([]int64, error) {
	rows, err := db.Query(ctx, query, args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []int64
	for rows.Next() {
		var id int64
		if err := rows.Scan(&id); err != nil {
			return nil, err
		}
		out = append(out, id)
	}
	return out, rows.Err()
}
