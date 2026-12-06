package chat

import (
	"context"
	"database/sql"
	"errors"
	"slices"
	"strconv"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// The permissions of external conversations, in the conversation's
// department: chat.view lets an agent be offered one and take it,
// chat.edit lets a supervisor read, take, hand on and close every one.
const (
	PermAgent      = "chat.view"
	PermSupervisor = "chat.edit"
)

// Viewer is who reads or writes: an account with its grants.
type Viewer struct {
	AccountID int64
	Username  string
	Name      string
	Grants    *access.Grants
	// ExtensionID is the account's extension, 0 for none.
	ExtensionID int64
	// Published and MultiCompany decide whom the account may chat with
	// (Grants.Directory).
	Published    []int64
	MultiCompany bool
}

// ViewerOf reads what decides an account's view of the chat.
func ViewerOf(ctx context.Context, q store.Querier, accountID int64, g *access.Grants) (Viewer, error) {
	v := Viewer{AccountID: accountID, Grants: g}
	var first, last string
	err := q.QueryRow(ctx, `SELECT username, first_name, last_name FROM accounts WHERE id = ?`, accountID).Scan(&v.Username, &first, &last)
	if err != nil {
		return v, err
	}
	v.Name = displayName(v.Username, first, last)
	x, found, err := calling.ExtensionOfAccount(ctx, q, accountID)
	if err != nil {
		return v, err
	}
	if found {
		v.ExtensionID = x.ID
	}
	if v.MultiCompany, err = access.MultiCompany(ctx, q); err != nil {
		return v, err
	}
	if v.Published, err = access.PublishedDepartments(ctx, q); err != nil {
		return v, err
	}
	return v, nil
}

// Reach is the departments whose members the viewer may chat with.
func (v Viewer) Reach() access.Scope { return v.Grants.Directory(v.Published, v.MultiCompany) }

func displayName(username, first, last string) string {
	switch {
	case first != "" && last != "":
		return first + " " + last
	case first != "":
		return first
	case last != "":
		return last
	}
	return username
}

// conversationRow is a conversation as stored.
type conversationRow struct {
	ID              int64
	Kind            string
	DepartmentID    sql.NullInt64
	Title           string
	CreatedBy       sql.NullInt64
	Channel         string
	ChannelAddress  string
	ContactID       sql.NullInt64
	State           string
	AssigneeID      sql.NullInt64
	DestinationKind string
	DestinationID   string
	ClosedAt        sql.NullString
	LastMessageID   int64
}

const conversationColumns = `c.id, c.kind, c.department_id, c.title, c.created_by, c.channel, c.channel_address, c.contact_id,
	c.state, c.assignee_id, c.destination_kind, c.destination_id, c.closed_at, c.last_message_id`

func scanConversationRow(sc interface{ Scan(...any) error }) (conversationRow, error) {
	var c conversationRow
	err := sc.Scan(&c.ID, &c.Kind, &c.DepartmentID, &c.Title, &c.CreatedBy, &c.Channel, &c.ChannelAddress, &c.ContactID,
		&c.State, &c.AssigneeID, &c.DestinationKind, &c.DestinationID, &c.ClosedAt, &c.LastMessageID)
	return c, err
}

func getConversationRow(ctx context.Context, q store.Querier, id int64) (conversationRow, error) {
	c, err := scanConversationRow(q.QueryRow(ctx, `SELECT `+conversationColumns+` FROM chat_conversations c WHERE c.id = ?`, id))
	if errors.Is(err, sql.ErrNoRows) {
		return c, ErrNotFound
	}
	return c, err
}

// Access is what one viewer may do with one conversation.
type Access struct {
	Read bool
	// Member: a member of a direct or group conversation, or of the
	// department of a department conversation.
	Member bool
	Role   string
	// Candidate: an agent the waiting conversation is offered to.
	Candidate bool
	// Assignee: the agent who took the external conversation.
	Assignee bool
	// Supervisor: chat.edit in the external conversation's department.
	Supervisor bool
}

// accessOf works out what the viewer may do with the conversation.
func accessOf(ctx context.Context, q store.Querier, v Viewer, c conversationRow) (Access, error) {
	var a Access
	switch c.Kind {
	case KindDirect, KindGroup:
		var role string
		err := q.QueryRow(ctx, `SELECT role FROM chat_members WHERE conversation_id = ? AND account_id = ?`, c.ID, v.AccountID).Scan(&role)
		if errors.Is(err, sql.ErrNoRows) {
			return a, nil
		}
		if err != nil {
			return a, err
		}
		a.Read, a.Member, a.Role = true, true, role
	case KindDepartment:
		if c.DepartmentID.Valid && v.Grants.Member(c.DepartmentID.Int64) {
			a.Read, a.Member = true, true
		}
	case KindExternal:
		dept := c.DepartmentID.Int64
		a.Supervisor = v.Grants.HasIn(PermSupervisor, dept)
		a.Assignee = c.AssigneeID.Valid && c.AssigneeID.Int64 == v.AccountID
		if !c.AssigneeID.Valid && c.State == StateWaiting && v.Grants.HasIn(PermAgent, dept) {
			ok, err := isCandidate(ctx, q, v.ExtensionID, c.DestinationKind, c.DestinationID)
			if err != nil {
				return a, err
			}
			a.Candidate = ok
		}
		a.Read = a.Supervisor || a.Assignee || a.Candidate
	}
	return a, nil
}

// candidateSQL is the condition that the extension ? is offered a waiting
// conversation c by its destination: the extension itself, a member of the
// ring group, or an agent of the queue who is logged in and not on a
// break. It takes the extension id three times.
const candidateSQL = `((c.destination_kind = 'extension' AND c.destination_id = ?)
	OR (c.destination_kind = 'ring_group' AND EXISTS (SELECT 1 FROM ring_group_members m
		WHERE CAST(m.ring_group_id AS TEXT) = c.destination_id AND m.extension_id = ?))
	OR (c.destination_kind = 'queue' AND EXISTS (SELECT 1 FROM queue_agents qa
		WHERE CAST(qa.queue_id AS TEXT) = c.destination_id AND qa.extension_id = ? AND qa.logged_in = 1
		AND NOT EXISTS (SELECT 1 FROM queue_breaks b WHERE b.extension_id = qa.extension_id))))`

func isCandidate(ctx context.Context, q store.Querier, extension int64, kind, id string) (bool, error) {
	if extension == 0 || kind == "" {
		return false, nil
	}
	var n int
	err := q.QueryRow(ctx, `SELECT COUNT(*) FROM (SELECT CAST(? AS TEXT) AS destination_kind, CAST(? AS TEXT) AS destination_id) c WHERE `+candidateSQL,
		kind, id, idText(extension), extension, extension).Scan(&n)
	return n > 0, err
}

// visibleSQL is the condition of the conversations c the viewer may read,
// with its arguments.
func visibleSQL(v Viewer) (string, []any) {
	cond := `((c.kind IN ('direct', 'group') AND EXISTS (SELECT 1 FROM chat_members cm WHERE cm.conversation_id = c.id AND cm.account_id = ?))`
	args := []any{v.AccountID}
	var mine []int64
	for d := range v.Grants.Memberships() {
		mine = append(mine, d)
	}
	slices.Sort(mine)
	member := access.Scope{IDs: mine}
	mc, ma := member.SQL("c.department_id")
	cond += ` OR (c.kind = 'department' AND ` + mc + `)`
	args = append(args, ma...)
	sc, sa := v.Grants.Scope(PermSupervisor).SQL("c.department_id")
	ac, aa := v.Grants.Scope(PermAgent).SQL("c.department_id")
	cond += ` OR (c.kind = 'external' AND (c.assignee_id = ? OR ` + sc + ` OR (c.state = 'waiting' AND c.assignee_id IS NULL AND ` + ac
	args = append(args, v.AccountID)
	args = append(args, sa...)
	args = append(args, aa...)
	if v.ExtensionID != 0 {
		cond += ` AND ` + candidateSQL
		args = append(args, idText(v.ExtensionID), v.ExtensionID, v.ExtensionID)
	} else {
		cond += ` AND 1=0`
	}
	cond += `))))`
	return cond, args
}

// readable loads a conversation the viewer may read; one it may not read
// answers ErrNotFound, so ids cannot be probed.
func readable(ctx context.Context, q store.Querier, v Viewer, id int64) (conversationRow, Access, error) {
	c, err := getConversationRow(ctx, q, id)
	if err != nil {
		return c, Access{}, err
	}
	a, err := accessOf(ctx, q, v, c)
	if err != nil {
		return c, a, err
	}
	if !a.Read {
		return c, a, ErrNotFound
	}
	return c, a, nil
}

// abilities are what the access lets the viewer do now.
func abilities(c conversationRow, a Access) Abilities {
	var b Abilities
	switch c.Kind {
	case KindDirect:
		b.Write = a.Member
	case KindGroup:
		b.Write = a.Member
		b.Manage = a.Role == RoleOwner || a.Role == RoleAdmin
		b.Delete = a.Role == RoleOwner
		b.Leave = a.Member
	case KindDepartment:
		b.Write = a.Member
	case KindExternal:
		open := c.State != StateClosed
		b.Write = open && (a.Assignee || a.Candidate || a.Supervisor)
		b.Take = open && !a.Assignee && (a.Candidate || a.Supervisor)
		b.Transfer = open && (a.Assignee || a.Supervisor)
		b.Close = open && (a.Assignee || a.Supervisor)
		b.Reopen = !open && (a.Assignee || a.Supervisor)
		b.Delete = a.Supervisor
	}
	return b
}

// audience is the accounts that may read the conversation now, for the
// live events, the notifications and the digest. Supervisors of an
// external conversation are not listed: the live events reach them by
// their permission.
func audience(ctx context.Context, q store.Querier, c conversationRow) ([]int64, error) {
	var rows interface {
		Next() bool
		Scan(...any) error
		Close() error
		Err() error
	}
	var err error
	switch c.Kind {
	case KindDirect, KindGroup:
		rows, err = q.Query(ctx, `SELECT account_id FROM chat_members WHERE conversation_id = ? ORDER BY account_id`, c.ID)
	case KindDepartment:
		rows, err = q.Query(ctx, `SELECT m.account_id FROM memberships m JOIN accounts a ON a.id = m.account_id
			WHERE m.department_id = ? AND a.status = 'active' ORDER BY m.account_id`, c.DepartmentID.Int64)
	case KindExternal:
		if c.AssigneeID.Valid {
			return []int64{c.AssigneeID.Int64}, nil
		}
		if c.State != StateWaiting {
			return nil, nil
		}
		rows, err = q.Query(ctx, `SELECT DISTINCT x.account_id FROM extensions x
			JOIN (SELECT CAST(? AS TEXT) AS destination_kind, CAST(? AS TEXT) AS destination_id) c ON 1=1
			WHERE x.account_id IS NOT NULL AND x.enabled = 1 AND `+candidateRowsSQL+` ORDER BY x.account_id`,
			c.DestinationKind, c.DestinationID)
	default:
		return nil, nil
	}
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
	if err := rows.Err(); err != nil {
		return nil, err
	}
	if c.Kind == KindExternal {
		// An agent is offered the conversation only with chat.view in its
		// department.
		var agents []int64
		for _, id := range out {
			g, err := access.Load(ctx, q, id)
			if err != nil {
				return nil, err
			}
			if g.HasIn(PermAgent, c.DepartmentID.Int64) {
				agents = append(agents, id)
			}
		}
		return agents, nil
	}
	return out, nil
}

// candidateRowsSQL is candidateSQL for every extension x at once.
const candidateRowsSQL = `((c.destination_kind = 'extension' AND c.destination_id = CAST(x.id AS TEXT))
	OR (c.destination_kind = 'ring_group' AND EXISTS (SELECT 1 FROM ring_group_members m
		WHERE CAST(m.ring_group_id AS TEXT) = c.destination_id AND m.extension_id = x.id))
	OR (c.destination_kind = 'queue' AND EXISTS (SELECT 1 FROM queue_agents qa
		WHERE CAST(qa.queue_id AS TEXT) = c.destination_id AND qa.extension_id = x.id AND qa.logged_in = 1
		AND NOT EXISTS (SELECT 1 FROM queue_breaks b WHERE b.extension_id = qa.extension_id))))`

func idText(id int64) string { return strconv.FormatInt(id, 10) }

func parseID(s string) (int64, bool) {
	n, err := strconv.ParseInt(s, 10, 64)
	return n, err == nil && n > 0
}
