package livechat

import (
	"context"
	"errors"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/chat"
	"github.com/neodeskapp/neopbx/neopbx-server/chat/channel"
	"github.com/neodeskapp/neopbx/neopbx-server/logging"
	"github.com/neodeskapp/neopbx/neopbx-server/widget"
)

// connect carries the widget's visitors into the chat as the channel
// "web" (docs/live-chat.md, "Chats in the agents' chat"): the widget
// hands visitor messages to the chat (Inbox), and the chat hands agents'
// answers and closes back to the widget (a channel of its registry).
// Register calls it before the server serves.
func connect(c *chat.Service, w *widget.Service) {
	if c == nil || w == nil || w.HasInbox() {
		return
	}
	c.Channels().Add(webChannel{w: w})
	w.SetInbox(inbox{c: c})
}

// inbox is the widget's Inbox over the chat.
type inbox struct{ c *chat.Service }

func (in inbox) Deliver(ctx context.Context, d widget.Delivery) (int64, error) {
	return in.c.ReceiveWeb(ctx, chat.WebMessage{ConversationID: d.ConversationID, SessionID: d.SessionID, DepartmentID: d.DepartmentID,
		Destination: d.Destination, Title: d.WidgetName, VisitorName: d.VisitorName, Text: d.Text, Offline: d.Offline})
}

func (in inbox) Ended(ctx context.Context, conversationID, sessionID int64, byAgent bool) error {
	code := chat.WebEndedByVisitor
	if byAgent {
		code = chat.WebEndedByAgent
	}
	return in.c.WebEnded(ctx, conversationID, sessionID, code)
}

func (in inbox) Staffed(ctx context.Context, departmentID int64, d calling.Destination) bool {
	return in.c.WebStaffed(ctx, departmentID, d)
}

// webChannel is the chat's channel "web": an agent's answer goes to the
// visitor's session, and a conversation an agent closes ends it.
type webChannel struct{ w *widget.Service }

func (webChannel) Name() string               { return chat.ChannelWeb }
func (webChannel) Ready(context.Context) bool { return true }

// session is the visitor session of a conversation that can still get a
// message: not ended, and seen within widget.SessionIdle.
func (c webChannel) session(ctx context.Context, conversationID int64) (widget.Session, bool) {
	x, err := widget.SessionOfConversation(ctx, c.w.DB(), conversationID)
	if err != nil || x.EndedAt != nil || x.Offline || c.w.Now().Sub(x.LastSeenAt.Time) > widget.SessionIdle {
		return x, false
	}
	return x, true
}

func (c webChannel) Reachable(ctx context.Context, conversationID int64) bool {
	_, ok := c.session(ctx, conversationID)
	return ok
}

func (c webChannel) Send(ctx context.Context, m channel.Outbound) (string, error) {
	x, ok := c.session(ctx, m.ConversationID)
	if !ok {
		return "", channel.Permanent(errors.New("visitor_left"))
	}
	sid, _ := widget.ParseID(x.ID)
	err := c.w.Reply(ctx, sid, m.AuthorName, m.Text, m.MessageID)
	if errors.Is(err, widget.ErrSessionEnded) || errors.Is(err, widget.ErrSessionNotFound) {
		return "", channel.Permanent(errors.New("visitor_left"))
	}
	if err != nil {
		return "", err
	}
	return "", nil
}

func (c webChannel) Closed(ctx context.Context, conversationID int64) {
	err := c.w.AgentEnded(ctx, conversationID)
	if err != nil && !errors.Is(err, widget.ErrVisitorNotFound) {
		logging.Logf("live-chat", "WARN: end the visitor of conversation %d: %v", conversationID, err)
	}
}
