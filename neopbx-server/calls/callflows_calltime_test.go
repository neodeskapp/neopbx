//go:build calls

package calls_test

import (
	"encoding/json"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/callflows"
	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/carriersim"
)

// A call's time in flows on the real Asterisk (#1268): two flows that wait
// for a key and send the call to each other at their limit, 6 and 10
// seconds. The second flow gets what is left of the longest limit counted
// from the first entry, so the caller hears "not available" about ten
// seconds after the call came in and the call ends.
func TestACallsTimeInAllItsFlowsEndsOnAsterisk(t *testing.T) {
	t.Parallel()
	cfg := func(v any) json.RawMessage { b, _ := json.Marshal(v); return b }
	waiting := func(seconds int, other string) callflows.Document {
		d := callflows.Document{Format: callflows.Format, Version: callflows.FormatVersion,
			Limits: callflows.DefaultLimits, Fallback: &calling.Destination{Kind: callflows.Kind, ID: other},
			Nodes: []callflows.Node{
				{ID: "start", Type: callflows.TypeStart, Config: cfg(callflows.StartConfig{})},
				{ID: "menu", Type: callflows.TypeMenu, Config: cfg(callflows.MenuConfig{Prompts: []callflows.Item{{Prompt: "ivr.welcome"}},
					Options: []string{"1"}, TimeoutSeconds: 3})},
				{ID: "bye", Type: callflows.TypeDisconnect, Config: cfg(callflows.DisconnectConfig{Prompts: []callflows.Item{{Prompt: "general.goodbye"}}})},
			},
			Edges: []callflows.Edge{{From: "start", Port: "next", To: "menu"}, {From: "menu", Port: "1", To: "bye"},
				{From: "menu", Port: "timeout", To: "menu"}, {From: "menu", Port: "invalid", To: "menu"}}}
		d.Limits.MaxSeconds = seconds
		return d
	}
	program := func(d callflows.Document) *callflows.Program {
		prog, fs := callflows.Check(d, callflows.Env{})
		if callflows.HasErrors(fs) {
			t.Fatalf("the flow has problems: %+v", fs)
		}
		return prog
	}
	flows := flowStore{
		1: {Flow: callflows.Flow{ID: 1, Number: "700", DepartmentID: 1, PublishedVersion: 1}, Program: program(waiting(6, "2"))},
		2: {Flow: callflows.Flow{ID: 2, Number: "701", DepartmentID: 1, PublishedVersion: 1}, Program: program(waiting(10, "1"))},
	}
	speaker := callflows.ToneSpeaker{Dir: flowToneDir, Tones: map[string]float64{"ivr.welcome": flowMenuTone,
		"general.goodbye": flowByeTone, "flow.not_available": flowInputTone}}
	pbx := startFlowWith(t, flows, speaker)
	ctx := pbx.Context()
	outside, err := pbx.Carrier.RegisterPhone(ctx, pbx.Farm, "outside")
	must(t, err)
	out, err := outside.Dial(ctx, carriersim.RegistrationDID(1))
	must(t, err)
	must(t, out.WaitAnswered(ctx))
	answered := time.Now()
	must(t, out.Hears(ctx, flowMenuTone))
	rec, err := pbx.WaitEnded(ctx, "c1")
	must(t, err)
	if took := time.Since(answered); took < 8*time.Second || took > 18*time.Second {
		t.Errorf("the call ended %v after it was answered, want about ten seconds", took)
	}
	n := 0
	var last string
	for _, s := range rec.Segments {
		if s.Kind == callflows.SegmentCallFlow {
			n++
			last = s.Result
		}
	}
	if n != 2 || last != callflows.ResultLimit {
		t.Errorf("%d flow segments, the last %q", n, last)
	}
}
