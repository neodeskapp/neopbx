//go:build calls

package calls_test

import (
	"context"
	"encoding/json"
	"fmt"
	"strconv"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/callflows"
	"github.com/neodeskapp/neopbx/neopbx-server/calls"
	"github.com/neodeskapp/neopbx/neopbx-server/calls/sandbox"
	"github.com/neodeskapp/neopbx/neopbx-server/carriersim"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/phonefarm"
)

// mailBox keeps the mails a flow sends.
type mailBox struct {
	mu   sync.Mutex
	sent []string
}

func (m *mailBox) Send(_ context.Context, to, subject, body string) error {
	m.mu.Lock()
	defer m.mu.Unlock()
	m.sent = append(m.sent, to+"|"+subject+"|"+body)
	return nil
}

func (m *mailBox) all() []string {
	m.mu.Lock()
	defer m.mu.Unlock()
	return append([]string(nil), m.sent...)
}

var flowBeepTone = phonefarm.Tones[3] // tone.beep

// A message after hours on the real Asterisk (#1021): the caller hears the
// prompt and the beep (the catalogue's, not Asterisk's own, which the
// image lacks), speaks six seconds and hangs up, as callers do. The
// recording is kept, the flow takes "if something was recorded" and the
// mail goes out with the recording's name; the file holds the six seconds.
func TestACallFlowKeepsAMessageTheCallerEndsByHangingUp(t *testing.T) {
	t.Parallel()
	cfg := func(v any) json.RawMessage { b, _ := json.Marshal(v); return b }
	d := callflows.Document{Format: callflows.Format, Version: callflows.FormatVersion,
		Variables: []callflows.Variable{{Name: "message", Type: "string"}},
		Nodes: []callflows.Node{
			{ID: "start", Type: callflows.TypeStart, Config: cfg(callflows.StartConfig{})},
			{ID: "rec", Type: callflows.TypeRecord, Config: cfg(callflows.RecordConfig{Prompts: []callflows.Item{{Prompt: "ivr.welcome"}},
				Variable: "message", MaxSeconds: 60, SilenceSeconds: 5, Beep: true, StopKey: "#"})},
			{ID: "mail", Type: callflows.TypeEmail, Config: cfg(callflows.EmailConfig{To: "office@fernhill.example",
				Subject: "Message from {{caller.number}}", Body: "Recording {{message}}"})},
			{ID: "bye", Type: callflows.TypeDisconnect, Config: cfg(callflows.DisconnectConfig{Prompts: []callflows.Item{{Prompt: "general.goodbye"}}})},
			{ID: "nothing", Type: callflows.TypeDisconnect, Config: cfg(callflows.DisconnectConfig{Prompts: []callflows.Item{{Prompt: "general.goodbye"}}})},
		},
		Edges: []callflows.Edge{{From: "start", Port: "next", To: "rec"}, {From: "rec", Port: "recorded", To: "mail"},
			{From: "rec", Port: "empty", To: "nothing"}, {From: "mail", Port: "sent", To: "bye"}, {From: "mail", Port: "failed", To: "bye"}}}
	prog, fs := callflows.Check(d, callflows.Env{})
	if callflows.HasErrors(fs) {
		t.Fatalf("the flow has problems: %+v", fs)
	}
	flows := flowStore{1: {Flow: callflows.Flow{ID: 1, Number: "700", DepartmentID: 1, PublishedVersion: 1}, Program: prog}}
	speaker := callflows.ToneSpeaker{Dir: flowToneDir, Tones: map[string]float64{"ivr.welcome": flowMenuTone, "tone.beep": flowBeepTone,
		"general.goodbye": flowByeTone}}
	mails := &mailBox{}
	rt := &callflows.Runtime{Flows: flows, Speaker: speaker, Mailer: mails}
	s := outsideSetup(func(r *engine.Routing) {
		x := r.DIDs[carriersim.RegistrationDID(1)]
		x.Destination = engine.Ref{Kind: callflows.Kind, ID: "1"}
		r.DIDs[x.Number] = x
	})
	s.Engine = func(p *calls.PBX, cfg *engine.Config) {
		dests := engine.NewDestinations(20 * time.Second)
		dests.Register(callflows.Kind, rt)
		cfg.Destinations = dests
	}
	pbx := calls.Start(t, s)
	t.Cleanup(rt.Wait)
	files := map[string][]byte{}
	for _, hz := range speaker.Frequencies() {
		files[fmt.Sprintf("neopbx/flow-test/%d.wav", int(hz))] = sandbox.ToneWAV([]float64{hz}, time.Second)
	}
	must(t, pbx.Asterisk.Put(pbx.Context(), sandbox.Upload{Dir: "/var/lib", Files: files}))
	pbx.WaitRegistered()
	ctx := pbx.Context()
	outside, err := pbx.Carrier.RegisterPhone(ctx, pbx.Farm, "outside")
	must(t, err)
	out, err := outside.Dial(ctx, carriersim.RegistrationDID(1))
	must(t, err)
	must(t, out.WaitAnswered(ctx))
	must(t, out.Hears(ctx, flowMenuTone))
	must(t, out.Hears(ctx, flowBeepTone))
	// The caller speaks (the phone sends its tone all along) and hangs up
	time.Sleep(6 * time.Second)
	must(t, out.Hangup(ctx))
	rec, err := pbx.WaitEnded(ctx, "c1")
	must(t, err)
	seg := flowSegment(t, rec)
	if seg.Result != "left" || seg.Detail != "start,rec,mail" {
		t.Errorf("segment %s %q", seg.Result, seg.Detail)
	}
	rt.Wait()
	sent := mails.all()
	name := "callflows/1-c1-1"
	if len(sent) != 1 || sent[0] != "office@fernhill.example|Message from "+rec.From.Number+"|Recording "+name {
		t.Fatalf("mails %q", sent)
	}
	// 8 kHz, 16 bit: the file holds at least five of the six seconds
	size, _, err := pbx.Asterisk.Exec(ctx, "stat", "-c", "%s", "/var/spool/asterisk/recording/"+name+".wav")
	must(t, err)
	if n, _ := strconv.Atoi(strings.TrimSpace(size)); n < 5*16000 {
		t.Errorf("the recording has %d bytes", n)
	}
}
