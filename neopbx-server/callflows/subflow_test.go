package callflows

import (
	"context"
	"slices"
	"strings"
	"testing"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/engine"
)

// The order line runs the customer check (flow 2) with the order and takes
// back its state: the check says the order is shipped, goes back, and the
// order line puts the call through to Bob.
func orderLineWithCheck(sub string) Document {
	return newFlow().variable("order", "string", "4711").variable("state", "string", "").variable("pin", "string", "1234").
		node("start", TypeStart, StartConfig{}).
		node("check", TypeSubFlow, SubFlowConfig{FlowID: sub, Inputs: []string{"order"}, Outputs: []string{"state"}}).
		node("shipped", TypeCondition, ConditionConfig{Branches: []Branch{{ID: "yes", When: "state == 'shipped' && pin == '1234'"}}}).
		node("sales", TypeTransfer, TransferConfig{Target: "destination", Destination: toBob()}).
		node("bye", TypeDisconnect, bye()).
		edge("start", "next", "check").edge("check", "done", "shipped").edge("check", "error", "bye").
		edge("shipped", "yes", "sales").edge("shipped", "else", "bye").Document
}

func customerCheck() Document {
	return newFlow().variable("order", "string", "").variable("state", "string", "unknown").variable("pin", "string", "").
		node("start", TypeStart, StartConfig{}).
		node("look", TypeSet, SetConfig{Assignments: []Assignment{{Variable: "state", Value: "if(order == '4711', 'shipped', 'unknown')"},
			{Variable: "pin", Value: "'0000'"}}}).
		node("say", TypePlay, PlayConfig{Prompts: prompt("ivr.welcome")}).
		node("back", TypeGoBack, GoBackConfig{}).
		edge("start", "next", "look").edge("look", "next", "say").edge("say", "next", "back").Document
}

func segments(rec engine.CallRecord) []string {
	var out []string
	for _, s := range rec.Segments {
		if s.Kind == SegmentCallFlow {
			out = append(out, s.Target.ID+":"+s.Result)
		}
	}
	return out
}

// The inner flow starts with the passed order, the outer one takes back
// only the state: the PIN the inner flow set stays the outer one's.
func TestASubFlowRunsWithItsInputsAndGoesBackWithItsOutputs(t *testing.T) {
	h := newHarness(t, orderLineWithCheck("2"), customerCheck())
	h.callIn()
	h.advance(3 * time.Second)
	if !h.bob.Ringing() {
		t.Fatalf("bob does not ring; ports %s", h.ports())
	}
	if got := h.plays(); !slices.Equal(got, []string{"1000"}) {
		t.Errorf("plays %v", got)
	}
	if h.ports() != "start.next start.next look.next say.next check.done shipped.yes" {
		t.Errorf("ports %s", h.ports())
	}
	h.trunk.HangUp()
	h.settle()
	if got := segments(h.record("c1")); !slices.Equal(got, []string{"1:sub_flow", "2:went_back", "1:transfer"}) {
		t.Errorf("segments %v", got)
	}
	h.clean()
}

// A flow that is not there or is the flow itself takes "error"; flows that
// run each other stop at MaxDepth.
func TestASubFlowThatCannotRunTakesError(t *testing.T) {
	for name, docs := range map[string][]Document{
		"not there": {orderLineWithCheck("9")},
		"itself":    {orderLineWithCheck("1")},
		"too deep":  {orderLineWithCheck("2"), orderLineWithCheck("1")},
	} {
		t.Run(name, func(t *testing.T) {
			h := newHarness(t, docs...)
			h.callIn()
			h.advance(3 * time.Second)
			if !strings.HasSuffix(h.ports(), "check.error") {
				t.Fatalf("ports %s", h.ports())
			}
			if got := h.plays(); !slices.Equal(got, []string{"1100"}) {
				t.Fatalf("plays %v", got)
			}
			if name == "too deep" {
				if n := strings.Count(h.ports(), "start.next"); n != MaxDepth+1 {
					t.Errorf("%d flows entered, want %d", n, MaxDepth+1)
				}
			}
			h.trunk.HangUp()
			h.settle()
			h.clean()
		})
	}
}

// A flow nobody ran fails at "go back", so its fallback takes the call.
func TestGoingBackWithoutAFlowTakesTheFallback(t *testing.T) {
	d := customerCheck()
	d.Fallback = toBob()
	h := newHarness(t, d)
	h.callIn()
	h.advance(3 * time.Second)
	if !h.bob.Ringing() {
		t.Fatal("the fallback does not take the call")
	}
	h.trunk.HangUp()
	h.settle()
	if seg := h.flowSegment(h.record("c1")); seg.Result != ResultError {
		t.Fatalf("segment %+v", seg)
	}
	h.clean()
}

// The check wants a flow in reach and variables the flow has.
func TestTheSubFlowStepIsChecked(t *testing.T) {
	env := Env{Flow: func(id string) bool { return id == "2" }}
	for _, tc := range []struct {
		sub, input, field, code string
	}{
		{"2", "order", "", ""},
		{"", "order", "flow_id", FindRequired},
		{"3", "order", "flow_id", FindFlow},
		{"2", "nope", "inputs.0", FindVariableUnknown},
	} {
		d := newFlow().variable("order", "string", "").node("start", TypeStart, StartConfig{}).
			node("run", TypeSubFlow, SubFlowConfig{FlowID: tc.sub, Inputs: []string{tc.input}}).node("bye", TypeDisconnect, bye()).
			edge("start", "next", "run").edge("run", "done", "bye").edge("run", "error", "bye").Document
		_, fs := Check(d, env)
		got := ""
		for _, f := range fs {
			if f.NodeID == "run" && f.Severity == SeverityError {
				got = f.Field + " " + f.Code
			}
		}
		want := ""
		if tc.code != "" {
			want = tc.field + " " + tc.code
		}
		if got != want {
			t.Errorf("%+v: finding %q, want %q", tc, got, want)
		}
	}
}

// A try runs the published version of the flow a sub-flow step names, and
// the path goes through both flows.
func TestATestRunGoesThroughASubFlow(t *testing.T) {
	check := func(d Document) *Program {
		t.Helper()
		prog, fs := Check(d, Env{})
		if HasErrors(fs) {
			t.Fatalf("%s", show(fs))
		}
		return prog
	}
	inner := &Running{Flow: Flow{ID: 2, Number: "702", DepartmentID: 1, Name: "Customer check", PublishedVersion: 1},
		Program: check(customerCheck())}
	run, err := (&Debugger{Flows: flows{2: inner}}).Test(context.Background(), Flow{ID: 1, Number: "701", DepartmentID: 1},
		check(orderLineWithCheck("2")), SecretSet{}, Script{})
	if err != nil {
		t.Fatal(err)
	}
	if want := []string{"start", "check", "start", "look", "say", "back", "shipped", "sales"}; !slices.Equal(run.Path, want) {
		t.Fatalf("path %v, want %v", run.Path, want)
	}
	if run.Result != ResultTransfer {
		t.Errorf("result %q", run.Result)
	}
	// Without the other flows the step takes "error"
	run, err = (&Debugger{}).Test(context.Background(), Flow{ID: 1, Number: "701", DepartmentID: 1},
		check(orderLineWithCheck("2")), SecretSet{}, Script{})
	if err != nil {
		t.Fatal(err)
	}
	if run.Path[len(run.Path)-1] != "bye" {
		t.Errorf("path without the other flows %v", run.Path)
	}
}
