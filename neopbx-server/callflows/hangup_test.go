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
