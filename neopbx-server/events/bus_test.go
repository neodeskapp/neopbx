package events

import (
	"encoding/json"
	"testing"
	"time"
)

func receive(t *testing.T, sub *Subscriber) Event {
	t.Helper()
	select {
	case evt := <-sub.Ch:
		return evt
	case <-time.After(time.Second):
		t.Fatal("no event within a second")
		return Event{}
	}
}

func nothing(t *testing.T, sub *Subscriber) {
	t.Helper()
	select {
	case evt := <-sub.Ch:
		t.Fatalf("got %+v, want nothing", evt)
	default:
	}
}

func TestPublishReachesSubscribersWithTheTime(t *testing.T) {
	bus := NewBus()
	at := time.Date(2026, 12, 5, 10, 0, 0, 123_000_000, time.UTC)
	bus.now = func() time.Time { return at }
	sub := bus.Subscribe("")
	defer bus.Unsubscribe(sub)

	bus.Publish(Event{Type: "call_started", Data: map[string]string{"call_id": "c1"}})
	evt := receive(t, sub)
	if evt.Type != "call_started" || evt.Data["call_id"] != "c1" || !evt.At.Equal(at) {
		t.Errorf("got %+v", evt)
	}
	var raw map[string]any
	if err := json.Unmarshal(Marshal(evt), &raw); err != nil || raw["at"] != "2026-12-05T10:00:00.123Z" {
		t.Errorf("JSON %s, %v", Marshal(evt), err)
	}
}

func TestFilterKeepsOtherTypesOut(t *testing.T) {
	bus := NewBus()
	calls := bus.Subscribe("call_started")
	all := bus.Subscribe("")
	defer bus.Unsubscribe(calls)
	defer bus.Unsubscribe(all)

	bus.SettingsChanged(SettingsConfig)
	bus.Publish(Event{Type: "call_started"})

	if evt := receive(t, all); evt.Type != TypeSettingsChanged || evt.Data["what"] != SettingsConfig {
		t.Errorf("first event %+v", evt)
	}
	if evt := receive(t, all); evt.Type != "call_started" {
		t.Errorf("second event %+v", evt)
	}
	if evt := receive(t, calls); evt.Type != "call_started" {
		t.Errorf("filtered event %+v", evt)
	}
	nothing(t, calls)
}

func TestUnsubscribeClosesAndStopsDelivery(t *testing.T) {
	bus := NewBus()
	sub := bus.Subscribe("")
	bus.Unsubscribe(sub)
	bus.Unsubscribe(sub)
	if _, open := <-sub.Ch; open {
		t.Fatal("the channel is still open")
	}
	if bus.Count() != 0 {
		t.Errorf("Count = %d", bus.Count())
	}
	bus.Publish(Event{Type: "x"})
}

func TestSlowSubscriberMissesEventsWithoutBlocking(t *testing.T) {
	bus := NewBus()
	sub := bus.SubscribeBuffered("", 2)
	defer bus.Unsubscribe(sub)
	done := make(chan struct{})
	go func() {
		for range 5 {
			bus.Publish(Event{Type: "x"})
		}
		close(done)
	}()
	select {
	case <-done:
	case <-time.After(time.Second):
		t.Fatal("Publish blocked on a full subscriber")
	}
	if bus.Published() != 5 || bus.Dropped() != 3 {
		t.Errorf("published %d dropped %d, want 5 and 3", bus.Published(), bus.Dropped())
	}
}

func TestNilBusIgnoresPublish(t *testing.T) {
	var bus *Bus
	bus.Publish(Event{Type: "x"})
}
