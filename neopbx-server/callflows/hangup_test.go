package callflows

import (
	"slices"
	"strings"
	"testing"
	"time"
)

// A message the caller ends by hanging up is kept (#1021): the flow takes
// "if something was recorded" and runs the steps that need no caller, the
// mail here, and stops where it would talk to the caller again. A hang-up
// in the first second keeps nothing.
func TestAHangUpDuringARecordingKeepsTheMessage(t *testing.T) {
	d := newFlow().variable("message", "string", "").node("start", TypeStart, StartConfig{}).
		node("rec", TypeRecord, RecordConfig{Prompts: prompt("flow.record_after_tone"), Variable: "message", MaxSeconds: 60,
			SilenceSeconds: 5, Beep: true, StopKey: "#"}).
		node("mail", TypeEmail, EmailConfig{To: "office@fernhill.example", Subject: "Message", Body: "Recording {{message}}"}).
		node("bye", TypeDisconnect, bye()).node("empty", TypeDisconnect, DisconnectConfig{}).
		edge("start", "next", "rec").edge("rec", "recorded", "mail").edge("rec", "empty", "empty").
		edge("mail", "sent", "bye").edge("mail", "failed", "bye").Document
	for _, tc := range []struct {
		name  string
		talk  time.Duration
		mails []string
		path  string
	}{
		{"six seconds", 6 * time.Second, []string{"office@fernhill.example|Message|Recording callflows/1-c1-1"}, "start,rec,mail"},
		{"half a second", 500 * time.Millisecond, nil, "start,rec"},
	} {
		t.Run(tc.name, func(t *testing.T) {
			h := newHarness(t, d)
			h.callIn()
			h.advance(4 * time.Second)
			// The beep is the catalogue's, not Asterisk's own
			if got := h.plays(); !slices.Equal(got, []string{"1700+1800"}) {
				t.Fatalf("plays %v", got)
			}
			var rec string
			for _, a := range h.ast.Actions() {
				if strings.HasPrefix(a, "record ") {
					rec = a
				}
			}
			if rec == "" || strings.Contains(rec, "beep") {
				t.Fatalf("the recording %q", rec)
			}
			h.advance(tc.talk)
			h.trunk.HangUp()
			h.settle()
			h.rt.Wait()
			h.mailer.mu.Lock()
			mails := slices.Clone(h.mailer.sent)
			h.mailer.mu.Unlock()
			if !slices.Equal(mails, tc.mails) {
				t.Errorf("mails %q", mails)
			}
			if seg := h.flowSegment(h.record("c1")); seg.Result != "left" || seg.Detail != tc.path {
				t.Errorf("segment %s %q", seg.Result, seg.Detail)
			}
			h.clean()
		})
	}
}

// After a hang-up during a recording the flow stops where it would need
// the caller: it sends nobody on, places no call, and a limit or an error
// does not send the gone caller to the fallback.
func TestAFlowAfterAHangUpReachesNobody(t *testing.T) {
	recFlow := func() *flow {
		return newFlow().variable("message", "string", "").variable("n", "number", "0").node("start", TypeStart, StartConfig{}).
			node("rec", TypeRecord, RecordConfig{Prompts: prompt("flow.record_after_tone"), Variable: "message", MaxSeconds: 60,
				SilenceSeconds: 5, Beep: true, StopKey: "#"}).
			node("empty", TypeDisconnect, DisconnectConfig{}).
			edge("start", "next", "rec").edge("rec", "empty", "empty")
	}
	for _, tc := range []struct {
		name   string
		flow   func() *flow
		loop   bool
		result string
		path   string
	}{
		{"transfer", func() *flow {
			return recFlow().node("to", TypeTransfer, TransferConfig{Target: "destination", Destination: toBob()}).edge("rec", "recorded", "to")
		}, false, "left", "start,rec"},
		{"call now", func() *flow {
			return recFlow().node("call", TypeMakeCall, MakeCallConfig{ExtensionID: "alice", Number: "202", When: "now"}).
				node("bye", TypeDisconnect, bye()).edge("rec", "recorded", "call").edge("call", "next", "bye")
		}, false, "left", "start,rec"},
		{"callback", func() *flow {
			return recFlow().node("call", TypeMakeCall, MakeCallConfig{ExtensionID: "alice", Number: "202", When: "after_call"}).
				node("bye", TypeDisconnect, bye()).edge("rec", "recorded", "call").edge("call", "next", "bye")
		}, false, "left", "start,rec"},
		{"error", func() *flow {
			return recFlow().node("div", TypeSet, SetConfig{Assignments: []Assignment{{Variable: "n", Value: "10 / n"}}}).
				node("bye", TypeDisconnect, bye()).edge("rec", "recorded", "div").edge("div", "next", "bye")
		}, false, ResultError, "start,rec,div"},
		{"loop", func() *flow {
			return recFlow().node("inc", TypeSet, SetConfig{Assignments: []Assignment{{Variable: "n", Value: "n + 1"}}}).
				node("bye", TypeDisconnect, bye()).edge("rec", "recorded", "inc").edge("inc", "next", "bye")
		}, true, ResultLimit, ""},
	} {
		t.Run(tc.name, func(t *testing.T) {
			f := tc.flow()
			f.Fallback = toBob()
			h := newHarness(t, f.Document)
			if tc.loop {
				h.flows[1].Program.Nodes["inc"].Next["next"] = "inc"
			}
			h.callIn()
			h.advance(10 * time.Second)
			h.trunk.HangUp()
			h.settle()
			h.rt.Wait()
			h.advance(5 * time.Second)
			for _, a := range h.ast.Actions() {
				if strings.HasPrefix(a, "originate ") {
					t.Errorf("a call after the hang-up: %s", a)
				}
			}
			seg := h.flowSegment(h.record("c1"))
			if seg.Result != tc.result || (tc.path != "" && seg.Detail != tc.path) {
				t.Errorf("segment %s %q", seg.Result, seg.Detail)
			}
			h.clean()
		})
	}
}

// After a hang-up the flow ends at its first step that waits for an
// answer: the mail goes once, the request after it is not sent.
func TestAHangUpEndsTheFlowAtItsFirstRequest(t *testing.T) {
	d := newFlow().variable("message", "string", "").variable("status", "number", "0").node("start", TypeStart, StartConfig{}).
		node("rec", TypeRecord, RecordConfig{Prompts: prompt("flow.record_after_tone"), Variable: "message", MaxSeconds: 60,
			SilenceSeconds: 5, Beep: true, StopKey: "#"}).
		node("mail", TypeEmail, EmailConfig{To: "office@fernhill.example", Subject: "Message", Body: "{{message}}"}).
		node("ask", TypeHTTP, HTTPConfig{Method: "GET", URL: "https://crm.example/ping", Status: "status"}).
		node("bye", TypeDisconnect, bye()).node("empty", TypeDisconnect, DisconnectConfig{}).
		edge("start", "next", "rec").edge("rec", "recorded", "mail").edge("rec", "empty", "empty").
		edge("mail", "sent", "ask").edge("mail", "failed", "ask").edge("ask", "ok", "bye").edge("ask", "error", "bye").Document
	h := newHarness(t, d)
	h.requests.answers["https://crm.example/ping"] = Response{Status: 204}
	h.callIn()
	h.advance(10 * time.Second)
	h.trunk.HangUp()
	h.settle()
	h.rt.Wait()
	h.advance(5 * time.Second)
	h.mailer.mu.Lock()
	mails := len(h.mailer.sent)
	h.mailer.mu.Unlock()
	if mails != 1 || len(h.requests.all()) != 0 {
		t.Errorf("%d mails, %d requests", mails, len(h.requests.all()))
	}
	if seg := h.flowSegment(h.record("c1")); seg.Result != "left" || seg.Detail != "start,rec,mail" {
		t.Errorf("segment %s %q", seg.Result, seg.Detail)
	}
	h.clean()
}
