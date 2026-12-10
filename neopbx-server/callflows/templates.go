package callflows

import (
	"encoding/json"
)

// Template is a ready-made flow a new flow can start from.
type Template struct {
	ID       string   `json:"id"`
	Document Document `json:"document"`
}

func cfg(v any) json.RawMessage {
	b, _ := json.Marshal(v)
	return b
}

func items(keys ...string) []Item {
	out := make([]Item, len(keys))
	for i, k := range keys {
		out[i] = Item{Prompt: k}
	}
	return out
}

// Templates are the ready-made flows: a menu, an order status line that
// asks a shop's API, and a line that takes messages outside office hours.
// Their names and descriptions are texts of the console
// (callflows.template.<id>).
func Templates() []Template {
	menu := Document{Format: Format, Version: FormatVersion, Limits: DefaultLimits, Variables: []Variable{},
		Nodes: []Node{
			{ID: "start", Type: TypeStart, X: 40, Y: 40, Config: cfg(StartConfig{})},
			{ID: "menu", Type: TypeMenu, X: 40, Y: 180, Config: cfg(MenuConfig{
				Prompts: []Item{{Prompt: "ivr.welcome"}, {Prompt: "ivr.option_sales", Vars: map[string]string{"key": "'1'"}},
					{Prompt: "ivr.option_support", Vars: map[string]string{"key": "'2'"}}},
				Options: []string{"1", "2"}, TimeoutSeconds: 5, Repeats: 2, MaxInvalid: 3})},
			{ID: "sales", Type: TypeTransfer, X: 40, Y: 360, Config: cfg(TransferConfig{Target: "number", Number: "200"})},
			{ID: "support", Type: TypeTransfer, X: 280, Y: 360, Config: cfg(TransferConfig{Target: "number", Number: "201"})},
			{ID: "goodbye", Type: TypeDisconnect, X: 520, Y: 360, Config: cfg(DisconnectConfig{Prompts: items("general.goodbye")})},
		},
		Edges: []Edge{{From: "start", Port: "next", To: "menu"}, {From: "menu", Port: "1", To: "sales"},
			{From: "menu", Port: "2", To: "support"}, {From: "menu", Port: "timeout", To: "goodbye"},
			{From: "menu", Port: "invalid", To: "goodbye"}},
	}
	orders := Document{Format: Format, Version: FormatVersion, Limits: DefaultLimits,
		Variables: []Variable{{Name: "order", Type: "string"}, {Name: "status", Type: "number", Default: "0"},
			{Name: "state", Type: "string"}},
		Nodes: []Node{
			{ID: "start", Type: TypeStart, X: 40, Y: 40, Config: cfg(StartConfig{})},
			{ID: "ask", Type: TypeInput, X: 40, Y: 180, Config: cfg(InputConfig{Prompts: items("flow.enter_digits"), Variable: "order",
				MinDigits: 4, MaxDigits: 10, StopKey: "#", TimeoutSeconds: 5, DigitTimeoutSeconds: 3, Repeats: 2})},
			{ID: "wait", Type: TypePlay, X: 40, Y: 340, Config: cfg(PlayConfig{Prompts: items("flow.please_wait")})},
			{ID: "shop", Type: TypeHTTP, X: 40, Y: 480, Config: cfg(HTTPConfig{Method: "GET",
				URL:     "https://shop.example/api/orders/{{order}}",
				Headers: []Header{{Name: "Authorization", Value: "Bearer {{secret.api_key}}"}}, TimeoutMS: 3000, MaxBytes: 65536,
				Status: "status", Extract: []Extract{{Variable: "state", Path: "state"}}})},
			{ID: "shipped", Type: TypeCondition, X: 40, Y: 640, Config: cfg(ConditionConfig{Branches: []Branch{
				{ID: "shipped", Label: "", When: "state == 'shipped'"}}})},
			{ID: "on_its_way", Type: TypeDisconnect, X: 40, Y: 800, Config: cfg(DisconnectConfig{Prompts: items("flow.order_shipped")})},
			{ID: "agent", Type: TypeTransfer, X: 560, Y: 640, Config: cfg(TransferConfig{Target: "number", Number: "200"})},
			{ID: "goodbye", Type: TypeDisconnect, X: 560, Y: 340, Config: cfg(DisconnectConfig{Prompts: items("general.goodbye")})},
		},
		Edges: []Edge{{From: "start", Port: "next", To: "ask"}, {From: "ask", Port: "valid", To: "wait"},
			{From: "ask", Port: "invalid", To: "agent"}, {From: "ask", Port: "timeout", To: "goodbye"},
			{From: "wait", Port: "next", To: "shop"}, {From: "shop", Port: "ok", To: "shipped"}, {From: "shop", Port: "error", To: "agent"},
			{From: "shipped", Port: "shipped", To: "on_its_way"}, {From: "shipped", Port: "else", To: "agent"}},
	}
	night := Document{Format: Format, Version: FormatVersion, Limits: DefaultLimits, TimeZone: "Europe/Berlin",
		Variables: []Variable{{Name: "message", Type: "string"}},
		Nodes: []Node{
			{ID: "start", Type: TypeStart, X: 40, Y: 40, Config: cfg(StartConfig{})},
			{ID: "open", Type: TypeDateTime, X: 40, Y: 180, Config: cfg(DateTimeConfig{
				Times: []TimeRule{{Days: []int{1, 2, 3, 4, 5}, From: "08:00", To: "18:00"}}})},
			{ID: "office", Type: TypeTransfer, X: 40, Y: 340, Config: cfg(TransferConfig{Target: "number", Number: "200"})},
			{ID: "record", Type: TypeRecord, X: 320, Y: 340, Config: cfg(RecordConfig{Prompts: items("hours.closed", "flow.record_after_tone"),
				Variable: "message", MaxSeconds: 120, SilenceSeconds: 5, Beep: true, StopKey: "#", QuietLevel: DefaultQuietLevel, HeardMS: DefaultHeardMS})},
			{ID: "mail", Type: TypeEmail, X: 320, Y: 500, Config: cfg(EmailConfig{To: "office@example.com",
				Subject: "Message from {{caller.number}}", Body: "{{caller.name}} ({{caller.number}}) left a message: {{message}}"})},
			{ID: "thanks", Type: TypeDisconnect, X: 320, Y: 660, Config: cfg(DisconnectConfig{Prompts: items("flow.recorded", "general.goodbye")})},
		},
		Edges: []Edge{{From: "start", Port: "next", To: "open"}, {From: "open", Port: "match", To: "office"},
			{From: "open", Port: "no_match", To: "record"}, {From: "record", Port: "recorded", To: "mail"},
			{From: "record", Port: "empty", To: "thanks"}, {From: "mail", Port: "sent", To: "thanks"}, {From: "mail", Port: "failed", To: "thanks"}},
	}
	out := []Template{{ID: "menu", Document: menu}, {ID: "order_status", Document: orders}, {ID: "after_hours", Document: night}}
	for i := range out {
		out[i].Document = canonical(out[i].Document)
	}
	return out
}

// canonical is a document as the server writes it: every config in its
// canonical form, lists empty and never null.
func canonical(d Document) Document {
	var out Document
	if err := json.Unmarshal(d.JSON(), &out); err != nil {
		return d
	}
	out.normalize()
	return out
}

// TemplateByID returns a ready-made flow.
func TemplateByID(id string) (Document, bool) {
	for _, t := range Templates() {
		if t.ID == id {
			return t.Document, true
		}
	}
	return Document{}, false
}
