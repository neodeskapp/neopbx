package chat

import (
	"slices"
	"testing"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store/storetest"
)

// flowConversations lists a number's conversations with their state and
// the authors of their messages, oldest first.
func flowConversations(t *testing.T, w *smsWorld, address string) []string {
	t.Helper()
	rows, err := w.db.Query(w.ctx, `SELECT c.state, m.author_kind, m.author_name, m.body, COALESCE(m.delivery, '') FROM chat_conversations c
		JOIN chat_contacts ct ON ct.id = c.contact_id JOIN chat_messages m ON m.conversation_id = c.id
		WHERE ct.address = ? AND m.system_code = '' ORDER BY c.id, m.id`, address)
	if err != nil {
		t.Fatal(err)
	}
	defer rows.Close()
	var out []string
	for rows.Next() {
		var state, kind, name, body, delivery string
		if err := rows.Scan(&state, &kind, &name, &body, &delivery); err != nil {
			t.Fatal(err)
		}
		out = append(out, state+" "+kind+" "+name+": "+body+" "+delivery)
	}
	return out
}

// A flow's text goes out from the number called, sits in a closed
// conversation so it waits for nobody, and an answer opens a new one.
// Into an open conversation it goes as a line of it.
func TestACallFlowTextsFromTheNumberCalled(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		w := newSMSWorld(t, db)
		bv := w.viewer(w.ben)
		text := FlowText{DepartmentID: w.main, Flow: "Orders", DID: ourNumber, To: "030 23125840", Body: "Your order has shipped"}
		if err := w.s.TextFromFlow(w.ctx, text); err != nil {
			t.Fatal(err)
		}
		if got := w.only(bv, "waiting"); len(got) != 0 {
			t.Fatalf("the text waits for someone: %v", ids(got))
		}
		must(w.s.SendQueued(w.ctx))
		if len(w.ch.sent) != 1 || w.ch.sent[0].From != ourNumber || w.ch.sent[0].To.Address != "+493023125840" ||
			w.ch.sent[0].Text != "Your order has shipped" {
			t.Fatalf("sent %+v", w.ch.sent)
		}
		w.inbound("+493023125840", "Thanks!")
		if got := w.only(bv, "waiting"); len(got) != 1 {
			t.Fatalf("the answer opens %v", ids(got))
		}
		text.Body = "It arrives tomorrow"
		if err := w.s.TextFromFlow(w.ctx, text); err != nil {
			t.Fatal(err)
		}
		want := []string{"closed system Orders: Your order has shipped sent", "waiting contact +493023125840: Thanks! ",
			"waiting system Orders: It arrives tomorrow queued"}
		if got := flowConversations(t, w, "+493023125840"); !slices.Equal(got, want) {
			t.Errorf("conversations\n got %q\nwant %q", got, want)
		}
	})
}

// Without the number called, the department's SMS number sends; another
// department has none. Opt-outs, emergency numbers, a channel that is off
// and an empty text are refused.
func TestACallFlowsTextIsRefusedWhereAPersonsWouldBe(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		w := newSMSWorld(t, db)
		// With an area code, 112 would otherwise be a Berlin number.
		w.tx(func(tx *store.Tx) error {
			_, err := tx.Exec(w.ctx, `INSERT INTO server_config (key, value, updated_at) VALUES (?, '30', ?)`, calling.KeyAreaCode,
				store.TimeValue(w.clock.now()))
			return err
		})
		ok := FlowText{DepartmentID: w.main, Flow: "Orders", To: "+493023125841", Body: "Hello"}
		if err := w.s.TextFromFlow(w.ctx, ok); err != nil {
			t.Fatalf("from the department's number: %v", err)
		}
		other := ok
		other.DepartmentID = w.support
		wantErr(t, "a department without an SMS number", w.s.TextFromFlow(w.ctx, other), ErrSMSNumberNotFound)
		for _, n := range []string{"112", "0112", "110"} {
			e := ok
			e.To = n
			wantErr(t, "the emergency number "+n, w.s.TextFromFlow(w.ctx, e), ErrNumberInvalid)
		}
		empty := ok
		empty.Body = "  "
		wantErr(t, "an empty text", w.s.TextFromFlow(w.ctx, empty), ErrBodyEmpty)
		w.inbound("+493023125841", "STOP")
		wantErr(t, "a contact who opted out", w.s.TextFromFlow(w.ctx, ok), ErrOptedOut)
		w.ch.ready = false
		fresh := ok
		fresh.To = "+493023125842"
		wantErr(t, "the channel off", w.s.TextFromFlow(w.ctx, fresh), ErrChannelOff)
	})
}

// A flow's post lands in the team chat of its department, made if nobody
// opened it yet, with the flow's name as author; the members are told
// and nobody else reads it.
func TestACallFlowPostsInTheTeamChat(t *testing.T) {
	storetest.Each(t, func(t *testing.T, db *store.DB) {
		w := newWorld(t, db)
		ada, mira := w.account("ada", w.main, "user"), w.account("mira", w.support, "user")
		if err := w.s.PostFromFlow(w.ctx, w.main, "Orders", "Ben Schulz asked about order 48213"); err != nil {
			t.Fatal(err)
		}
		if got := w.note.take(); !slices.Equal(got, []int64{ada}) {
			t.Errorf("told %v", got)
		}
		list, _ := must2(t, w.s.List, w.ctx, w.viewer(ada))
		if len(list) != 1 || list[0].Kind != KindDepartment || list[0].LastMessage == nil ||
			list[0].LastMessage.Text != "Ben Schulz asked about order 48213" || list[0].UnreadCount != 1 {
			t.Fatalf("ada's list %+v", list)
		}
		page := must(w.s.Messages(w.ctx, w.viewer(ada), mustID(list[0].ID), 0, 0, 10))
		if m := page.Items[0]; m.Author.Kind != AuthorSystem || m.Author.Name != "Orders" || m.System != nil || m.EditableUntil != nil {
			t.Errorf("the post %+v", m)
		}
		if list, _ := must2(t, w.s.List, w.ctx, w.viewer(mira)); len(list) != 1 || list[0].LastMessage != nil {
			t.Errorf("mira's list %+v", list)
		}
		wantErr(t, "an empty post", w.s.PostFromFlow(w.ctx, w.main, "Orders", " "), ErrBodyEmpty)
	})
}
