package queues

import (
	"context"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/asterisk"
	"github.com/neodeskapp/neopbx/neopbx-server/asterisk/fake"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
)

// agentApp gives agent a1 a sleeping phone app the push can wake.
func agentApp(h *harness) *fake.Phone {
	h.dir.AddDevice(engine.Device{ID: "da1-app", ExtensionID: "a1"})
	p := h.ast.AddPhone(engine.EndpointPrefix+"da1-app", asterisk.Party{Number: "201", Name: "Ext 201"}, fake.Behaviour{})
	p.SetOnline(false)
	return p
}

func wakeAgentApp(c *engine.Config) { c.Wakeable = func(id string) bool { return id == "da1-app" } }

// The queue offers the caller to agent 1 for 20 s; the agent presses
// Answer on the woken app 2 s before the offer ends. The offer is no
// missed call while the app connects: agent 2 does not ring and agent 1,
// whom one missed call logs out, stays logged in. When the app answers,
// the queue counts an answered call; when it does not, the miss counts
// once the app's own ring time is over (#1075).
func TestAWokenAgentThatPressedAnswerHoldsTheOffer(t *testing.T) {
	for _, answers := range []bool{true, false} {
		name := "answers"
		if !answers {
			name = "does not answer"
		}
		t.Run(name, func(t *testing.T) {
			h := newHarness(t, wakeAgentApp)
			ag := h.agents(2, fake.Behaviour{})
			app := agentApp(h)
			k := h.callers(1)
			h.load(h.queue("q1", "801", Hunt, 2, func(q *Queue) {
				q.Ring = 20 * time.Second
				q.MissedLogout = 1
			}))

			k[0].Dial("801")
			h.settle()
			if !ag[0].Ringing() || ag[1].Ringing() {
				t.Fatalf("ringing %v", h.ringing())
			}
			h.advance(18 * time.Second)
			app.SetOnline(true)
			if _, err := h.eng.AnswerPending(context.Background(), engine.AnswerPendingRequest{CallID: "c1", ExtensionID: "a1", DeviceID: "da1-app"}); err != nil {
				t.Fatalf("AnswerPending: %v", err)
			}
			h.settle()
			h.advance(5 * time.Second)
			if !app.Ringing() || ag[1].Ringing() {
				t.Fatalf("23 s: the app rings %v, agent 2 rings %v", app.Ringing(), ag[1].Ringing())
			}
			if c := h.counters("q1"); c.Missed != 0 {
				t.Fatalf("23 s: %d missed", c.Missed)
			}

			if answers {
				if !app.Answer() {
					t.Fatal("the app could not answer")
				}
				h.settle()
				if !k[0].TalksTo(app) || ag[1].Ringing() {
					t.Fatal("the caller does not talk to agent 1's app")
				}
				if c := h.counters("q1"); c.Answered != 1 || c.Missed != 0 {
					t.Errorf("counters %+v", c)
				}
				k[0].HangUp()
				h.settle()
				if l := h.live("q1"); l.Agents[AgentLoggedOut] != 0 {
					t.Errorf("agents %+v: agent 1 was logged out", l.Agents)
				}
				h.assertClean()
				return
			}

			// The app's own 30 s end 48 s into the call: then the miss,
			// and agent 2 rings.
			h.advance(24 * time.Second)
			if !app.Ringing() || ag[1].Ringing() {
				t.Fatalf("47 s: the app rings %v, agent 2 rings %v", app.Ringing(), ag[1].Ringing())
			}
			h.advance(time.Second)
			if app.Ringing() || !ag[1].Ringing() {
				t.Fatalf("48 s: the app rings %v, agent 2 rings %v", app.Ringing(), ag[1].Ringing())
			}
			if c := h.counters("q1"); c.Missed != 1 {
				t.Errorf("counters %+v", c)
			}
			k[0].HangUp()
			h.settle()
			h.assertClean()
		})
	}
}

// The caller may wait 30 s; agent 1's offer rings longer. The agent
// presses Answer on the woken app 2 s before the 30 s end. The caller is
// no timeout while the app connects: the queue keeps the caller and counts
// an answered call. When the app does not answer, the timeout counts once
// the app's own ring time is over and the call ends (#1075).
func TestAWokenAgentThatPressedAnswerHoldsTheMaximumWait(t *testing.T) {
	for _, answers := range []bool{true, false} {
		name := "answers"
		if !answers {
			name = "does not answer"
		}
		t.Run(name, func(t *testing.T) {
			h := newHarness(t, wakeAgentApp)
			ag := h.agents(1, fake.Behaviour{})
			app := agentApp(h)
			k := h.callers(1)
			h.load(h.queue("q1", "801", RingAll, 1, func(q *Queue) {
				q.Ring = 2 * time.Minute
				q.MaxWait = 30 * time.Second
			}))

			k[0].Dial("801")
			h.settle()
			if !ag[0].Ringing() {
				t.Fatal("agent 1 does not ring")
			}
			h.advance(28 * time.Second)
			app.SetOnline(true)
			if _, err := h.eng.AnswerPending(context.Background(), engine.AnswerPendingRequest{CallID: "c1", ExtensionID: "a1", DeviceID: "da1-app"}); err != nil {
				t.Fatalf("AnswerPending: %v", err)
			}
			h.settle()
			h.advance(5 * time.Second)
			if !app.Ringing() || k[0].Calls() != 1 {
				t.Fatalf("33 s: the app rings %v, the caller has %d calls", app.Ringing(), k[0].Calls())
			}
			if c := h.counters("q1"); c.TimedOut != 0 {
				t.Fatalf("33 s: counters %+v", c)
			}

			if answers {
				if !app.Answer() {
					t.Fatal("the app could not answer")
				}
				h.settle()
				if !k[0].TalksTo(app) {
					t.Fatal("the caller does not talk to agent 1's app")
				}
				if c := h.counters("q1"); c.Answered != 1 || c.TimedOut != 0 {
					t.Errorf("counters %+v", c)
				}
				k[0].HangUp()
				h.settle()
				h.assertClean()
				return
			}

			h.advance(24 * time.Second)
			if !app.Ringing() || k[0].Calls() != 1 {
				t.Fatalf("57 s: the app rings %v, the caller has %d calls", app.Ringing(), k[0].Calls())
			}
			h.advance(time.Second)
			if app.Ringing() || k[0].Calls() != 0 {
				t.Fatalf("58 s: the app rings %v, the caller has %d calls", app.Ringing(), k[0].Calls())
			}
			if c := h.counters("q1"); c.TimedOut != 1 || c.Answered != 0 {
				t.Errorf("counters %+v", c)
			}
			if rec := h.rec("c1"); rec.Outcome != engine.OutcomeNoAnswer {
				t.Errorf("outcome %q", rec.Outcome)
			}
			h.assertClean()
		})
	}
}
