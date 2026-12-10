package callflows

import (
	"context"
	"errors"
	"slices"
	"strings"
	"testing"
)

func orderFlow() Document {
	f := newFlow().variable("pin", "string", "").variable("status", "number", "0").variable("customer", "string", "").
		node("start", TypeStart, StartConfig{}).
		node("menu", TypeMenu, MenuConfig{Prompts: prompt("ivr.option_sales"), Options: []string{"1", "2"}, TimeoutSeconds: 5, MaxInvalid: 2}).
		node("pin", TypeInput, InputConfig{Prompts: prompt("flow.enter_digits"), Variable: "pin", MinDigits: 4, MaxDigits: 6, StopKey: "#",
			TimeoutSeconds: 5}).
		node("ask", TypeHTTP, HTTPConfig{Method: "GET", URL: "https://crm.example/orders/{{pin}}", Status: "status",
			Headers: []Header{{Name: "X-Key", Value: "{{secret.api_key}}"}},
			Extract: []Extract{{Variable: "customer", Path: "customer"}}}).
		node("known", TypeCondition, ConditionConfig{Branches: []Branch{{ID: "yes", When: "customer != ''"}}}).
		node("mail", TypeEmail, EmailConfig{To: "orders@fernhill.example", Subject: "Order {{pin}}", Body: "{{customer}}"}).
		node("sales", TypeTransfer, TransferConfig{Target: "number", Number: "200"}).
		node("bye", TypeDisconnect, bye()).
		edge("start", "next", "menu").edge("menu", "1", "sales").edge("menu", "2", "pin").edge("menu", "timeout", "bye").
		edge("menu", "invalid", "bye").edge("pin", "valid", "ask").edge("pin", "invalid", "bye").edge("pin", "timeout", "bye").
		edge("ask", "ok", "known").edge("ask", "error", "bye").edge("known", "yes", "mail").edge("known", "else", "bye").
		edge("mail", "sent", "sales").edge("mail", "failed", "sales")
	return f.Document
}

func testRun(t *testing.T, d Document, s Script) Run {
	t.Helper()
	prog, fs := Check(d, Env{Secrets: []string{"api_key"}, Providers: []string{"phonebook"}})
	if HasErrors(fs) {
		t.Fatalf("%s", show(fs))
	}
	dbg := &Debugger{}
	run, err := dbg.Test(context.Background(), Flow{ID: 4, Number: "704", DepartmentID: 1}, prog, SecretSet{Values: map[string]string{"api_key": "k"}, Hosts: map[string]string{"api_key": "crm.example"}}, s)
	if err != nil {
		t.Fatal(err)
	}
	return run
}

func TestATestRunFollowsTheScriptedCaller(t *testing.T) {
	run := testRun(t, orderFlow(), Script{CallerNumber: "+493023125017", Inputs: []string{"2", "4711#"},
		Responses: []ScriptResponse{{NodeID: "ask", Status: 200, Body: `{"customer":"Fernhill IT"}`}}})
	if run.Result != ResultTransfer || !slices.Equal(run.Path, []string{"start", "menu", "pin", "ask", "known", "mail", "sales"}) {
		t.Fatalf("result %s, path %v, events %+v", run.Result, run.Path, run.Events)
	}
	if run.Variables["pin"].Text() != "4711" || run.Variables["status"].Text() != "200" || run.Variables["customer"].Text() != "Fernhill IT" {
		t.Errorf("variables %v", run.Variables)
	}
	if run.InputsUsed != 2 || len(run.Mails) != 1 || run.Mails[0] != "orders@fernhill.example: Order 4711" {
		t.Errorf("inputs %d, mails %v", run.InputsUsed, run.Mails)
	}
	transfer := false
	for _, ev := range run.Events {
		if strings.Contains(ev.Detail, "k") && ev.Event == "request" && strings.Contains(ev.Detail, "X-Key") {
			t.Errorf("the secret shows: %+v", ev)
		}
		transfer = transfer || ev.Event == "end" && ev.Detail == "transfer: extension number:200"
	}
	if !transfer {
		t.Errorf("the trace does not say where the call went: %+v", run.Events)
	}
}

func TestATestRunWithoutAScriptedAnswerTakesTheErrorPort(t *testing.T) {
	run := testRun(t, orderFlow(), Script{Inputs: []string{"2", "4711#"}})
	if run.Result != ResultDisconnect || !slices.Contains(run.Path, "bye") || slices.Contains(run.Path, "known") {
		t.Fatalf("result %s, path %v", run.Result, run.Path)
	}
}

func TestATestRunEndsWhenTheCallerHasNothingMoreToPress(t *testing.T) {
	run := testRun(t, orderFlow(), Script{Inputs: []string{"2"}})
	if run.Result != "left" || run.Path[len(run.Path)-1] != "pin" {
		t.Fatalf("result %s, path %v", run.Result, run.Path)
	}
	// An empty input lets the timeout happen.
	run = testRun(t, orderFlow(), Script{Inputs: []string{""}})
	if run.Result != ResultDisconnect || !slices.Equal(run.Path, []string{"start", "menu", "bye"}) {
		t.Fatalf("result %s, path %v", run.Result, run.Path)
	}
}

func TestScriptsAreChecked(t *testing.T) {
	for _, s := range []Script{
		{CallerNumber: "0301234"}, {Inputs: []string{"12a"}}, {Hours: map[string]string{"1": "maybe"}}, {StartAt: "tomorrow"},
		{MaxSeconds: 99999},
	} {
		if err := s.Check(); !errors.Is(err, ErrScriptInvalid) {
			t.Errorf("%+v: %v", s, err)
		}
	}
}

func TestATestRunUsesTheScriptedHoursAndTime(t *testing.T) {
	d := newFlow().node("start", TypeStart, StartConfig{}).node("hours", TypeOfficeHours, OfficeHoursConfig{ScheduleID: "3"}).
		node("when", TypeDateTime, DateTimeConfig{Times: []TimeRule{{Days: []int{6, 7}, From: "00:00", To: "24:00"}}}).
		node("a", TypeDisconnect, DisconnectConfig{}).node("b", TypeDisconnect, DisconnectConfig{}).
		node("c", TypeDisconnect, DisconnectConfig{}).
		edge("start", "next", "hours").edge("hours", "open", "when").edge("hours", "closed", "c").edge("hours", "break", "c").
		edge("hours", "holiday", "c").edge("when", "match", "a").edge("when", "no_match", "b")
	run := testRun(t, d.Document, Script{Hours: map[string]string{"3": "holiday"}})
	if run.Path[len(run.Path)-1] != "c" {
		t.Fatalf("path %v", run.Path)
	}
	run = testRun(t, d.Document, Script{StartAt: "2027-03-06T10:00:00Z"}) // a Saturday
	if run.Path[len(run.Path)-1] != "a" {
		t.Fatalf("path %v", run.Path)
	}
}

// The try's caller speaks into a recording unless the script makes them
// stay silent; then the recording is no message, as on a call.
func TestATestRunsCallerSpeaksUnlessToldToStaySilent(t *testing.T) {
	d := newFlow().variable("message", "string", "").node("start", TypeStart, StartConfig{}).
		node("rec", TypeRecord, RecordConfig{Prompts: prompt("flow.record_after_tone"), Variable: "message", MaxSeconds: 8,
			SilenceSeconds: 5, Beep: true, StopKey: "#"}).
		node("mail", TypeEmail, EmailConfig{To: "office@fernhill.example", Subject: "Message", Body: "{{message}}"}).
		node("bye", TypeDisconnect, bye()).node("empty", TypeDisconnect, DisconnectConfig{}).
		edge("start", "next", "rec").edge("rec", "recorded", "mail").edge("rec", "empty", "empty").
		edge("mail", "sent", "bye").edge("mail", "failed", "bye").Document
	for _, tc := range []struct {
		silent bool
		path   []string
	}{{false, []string{"start", "rec", "mail", "bye"}}, {true, []string{"start", "rec", "empty"}}} {
		run := testRun(t, d, Script{Inputs: []string{""}, SilentCaller: tc.silent})
		if !slices.Equal(run.Path, tc.path) {
			t.Errorf("silent %v: path %v", tc.silent, run.Path)
		}
	}
}
