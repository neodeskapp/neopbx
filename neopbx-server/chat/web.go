package chat

import (
	"context"
	"database/sql"
	"errors"
	"strings"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// ChannelWeb is the channel of the live chat widget on a company's
// website (docs/live-chat.md). Its contact is one visitor session: the
// widget keeps who the visitor is, the chat keeps the conversation.
const ChannelWeb = "web"

// WebMessage is a website visitor's message, as the widget hands it on.
// Every member comes from the server's own records of the session, never
// from the visitor's browser, except Text and VisitorName.
type WebMessage struct {
	// ConversationID is the conversation the session feeds, 0 for its
	// first message.
	ConversationID int64
	SessionID      int64
	// DepartmentID is the widget's department.
	DepartmentID int64
	// Destination is the widget's: who the conversation waits for. Nil
	// waits for nobody, and only supervisors see it.
	Destination *calling.Destination
	// Title names the conversation while the visitor gave no name: the
	// widget's name.
	Title       string
	VisitorName string
	Text        string
	// Offline marks a message of the offline form: nobody was there, and
	// nobody can answer it in the widget.
	Offline bool
}

// webAddress is the contact address of a visitor session.
func webAddress(sessionID int64) string { return "session-" + idText(sessionID) }

// webDepartment is the department of a visitor's conversation: the one
// that answers it (its destination's), like an SMS number's, else the
// widget's.
func webDepartment(ctx context.Context, q store.Querier, m WebMessage) int64 {
	if m.Destination == nil || m.Destination.IsZero() {
		return m.DepartmentID
	}
	d, err := calling.DestinationDepartment(ctx, q, *m.Destination)
	if err != nil {
		return m.DepartmentID
	}
	return d
}

// ReceiveWeb takes a visitor's message: into the session's conversation
// while it is open, else into a new external conversation on the channel
// "web" that waits for the widget's destination by the rules of
// docs/chat.md. It answers the conversation.
func (s *Service) ReceiveWeb(ctx context.Context, m WebMessage) (int64, error) {
	text := strings.TrimSpace(m.Text)
	if text == "" || m.SessionID <= 0 {
		return 0, ErrBodyEmpty
	}
	if runes(text) > MaxBodyRunes {
		text = cut(text, MaxBodyRunes)
	}
	name := cut(strings.TrimSpace(m.VisitorName), 120)
	var evs []event
	var notify []int64
	var conv conversationRow
	err := s.o.DB.InTx(ctx, func(tx *store.Tx) error {
		now := s.now()
		c, ok, err := s.webConversation(ctx, tx, m.ConversationID, m.SessionID)
		if err != nil {
			return err
		}
		if !ok {
			dept := webDepartment(ctx, tx, m)
			contact, err := contactFor(ctx, tx, dept, ChannelWeb, webAddress(m.SessionID), name, now)
			if err != nil {
				return err
			}
			state, assignee := StateWaiting, any(nil)
			kind, dest := "", ""
			if m.Destination != nil && !m.Destination.IsZero() {
				kind, dest = m.Destination.Kind, m.Destination.ID
				// A widget that goes to one person's extension gives them
				// the conversation at once.
				if kind == calling.KindExtension && !m.Offline {
					if acc, ok := s.extensionAgent(ctx, tx, dest, dept); ok {
						state, assignee = StateActive, acc
					}
				}
			}
			id, err := tx.Insert(ctx, `INSERT INTO chat_conversations (kind, department_id, title, channel, channel_address, contact_id, state,
				assignee_id, destination_kind, destination_id, created_at, updated_at) VALUES ('external', ?, ?, 'web', '', ?, ?, ?, ?, ?, ?, ?)`,
				dept, cut(strings.TrimSpace(m.Title), MaxTitleRunes), contact, state, assignee, kind, dest, store.TimeValue(now), store.TimeValue(now))
			if err != nil {
				return err
			}
			if c, err = getConversationRow(ctx, tx, id); err != nil {
				return err
			}
			if m.Offline {
				l, err := s.systemLine(ctx, tx, c, "visitor_offline_message", map[string]string{})
				if err != nil {
					return err
				}
				evs = append(evs, messageEvent(c, l))
			}
		}
		mid, err := tx.Insert(ctx, `INSERT INTO chat_messages (conversation_id, author_kind, author_name, body, direction, created_at)
			VALUES (?, 'contact', ?, ?, 'in', ?)`, c.ID, name, text, store.TimeValue(now))
		if err != nil {
			return err
		}
		if err := touch(ctx, tx, &c, mid, now); err != nil {
			return err
		}
		msg, err := s.loadMessage(ctx, tx, mid)
		if err != nil {
			return err
		}
		evs = append([]event{conversationEvent(c)}, append(evs, messageEvent(c, msg))...)
		if notify, err = audience(ctx, tx, c); err != nil {
			return err
		}
		conv = c
		return nil
	})
	if err != nil {
		return 0, err
	}
	s.publish(ctx, evs)
	s.notify(ctx, conv, notify, nil)
	return conv.ID, nil
}

// webConversation is the open conversation of a visitor session: the one
// the widget names, when it is still there, still open and still this
// session's.
func (s *Service) webConversation(ctx context.Context, q store.Querier, id, sessionID int64) (conversationRow, bool, error) {
	if id <= 0 {
		return conversationRow{}, false, nil
	}
	c, err := getConversationRow(ctx, q, id)
	if errors.Is(err, ErrNotFound) {
		return c, false, nil
	}
	if err != nil {
		return c, false, err
	}
	if c.Kind != KindExternal || c.Channel != ChannelWeb || c.State == StateClosed || !c.ContactID.Valid {
		return c, false, nil
	}
	var address string
	err = q.QueryRow(ctx, `SELECT address FROM chat_contacts WHERE id = ?`, c.ContactID.Int64).Scan(&address)
	if errors.Is(err, sql.ErrNoRows) || (err == nil && address != webAddress(sessionID)) {
		return c, false, nil
	}
	return c, err == nil, err
}

// The codes of the lines a visitor's end writes.
const (
	WebEndedByVisitor = "visitor_left"
	WebEndedByAgent   = "visitor_ended"
)

// WebEnded closes a visitor's conversation when their session ended in
// the widget: the visitor left (WebEndedByVisitor) or an agent ended it
// on the Live chat page (WebEndedByAgent). Nothing more can reach the
// visitor, so it leaves the open lists; its assignee and the supervisors
// still read it.
func (s *Service) WebEnded(ctx context.Context, conversationID, sessionID int64, code string) error {
	if code != WebEndedByAgent {
		code = WebEndedByVisitor
	}
	var evs []event
	err := s.o.DB.InTx(ctx, func(tx *store.Tx) error {
		c, ok, err := s.webConversation(ctx, tx, conversationID, sessionID)
		if err != nil || !ok {
			return err
		}
		before, err := audience(ctx, tx, c)
		if err != nil {
			return err
		}
		if err := s.closeRow(ctx, tx, &c, 0, code, map[string]string{}, &evs); err != nil {
			return err
		}
		evs = append(evs, conversationEventTo(c, before))
		return nil
	})
	if err != nil {
		return err
	}
	s.publish(ctx, evs)
	return nil
}

// WebStaffed reports whether a widget's chat would reach anyone now: an
// agent with chat.view in the department that answers it is offered a
// conversation that waits for the destination (the extension's own
// account, a member of the ring group, a logged-in queue agent who is
// not on a break). A widget without one shows its offline form.
func (s *Service) WebStaffed(ctx context.Context, departmentID int64, d calling.Destination) bool {
	if d.IsZero() {
		return false
	}
	dept := webDepartment(ctx, s.o.DB, WebMessage{DepartmentID: departmentID, Destination: &d})
	agents, err := audience(ctx, s.o.DB, conversationRow{Kind: KindExternal, State: StateWaiting,
		DepartmentID: sql.NullInt64{Int64: dept, Valid: true}, DestinationKind: d.Kind, DestinationID: d.ID})
	return err == nil && len(agents) > 0
}

// ForgetWeb deletes what the chat keeps of visitor sessions: the contact
// of each, and with it the conversations and their messages. The live
// chat's retention calls it before it deletes the sessions.
func (s *Service) ForgetWeb(ctx context.Context, sessionIDs []int64) (int, error) {
	n := 0
	for _, sid := range sessionIDs {
		res, err := s.o.DB.Exec(ctx, `DELETE FROM chat_contacts WHERE channel = 'web' AND address = ?`, webAddress(sid))
		if err != nil {
			return n, err
		}
		k, _ := res.RowsAffected()
		n += int(k)
	}
	return n, nil
}
