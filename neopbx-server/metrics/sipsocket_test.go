package metrics

import "testing"

// The web callers' socket metrics belong to the Asterisk group and count
// what the proxy reports.
func TestSIPSocketMetrics(t *testing.T) {
	var none *Collector
	none.SIPSockets().Opened() // nil-safe
	if _, ok := scrape(t, New(Settings{}))["neopbx_asterisk_ws_sockets"]; ok {
		t.Error("socket metrics without the Asterisk group")
	}
	c := New(Settings{Asterisk: true})
	m := c.SIPSockets()
	m.Opened()
	m.Opened()
	m.Closed("browser")
	m.Refused("signed_out")
	m.Message("to_asterisk", 500)
	m.Message("to_asterisk", 300)
	m.Message("to_browser", 100)
	got := scrape(t, c)
	if v := got["neopbx_asterisk_ws_sockets"].GetMetric()[0].GetGauge().GetValue(); v != 1 {
		t.Errorf("open sockets %v, want 1", v)
	}
	byLabel := func(name, label string) float64 {
		for _, m := range got[name].GetMetric() {
			for _, l := range m.GetLabel() {
				if l.GetValue() == label {
					return m.GetCounter().GetValue()
				}
			}
		}
		return -1
	}
	for _, c := range []struct {
		name, label string
		want        float64
	}{
		{"neopbx_asterisk_ws_messages_total", "to_asterisk", 2},
		{"neopbx_asterisk_ws_messages_total", "to_browser", 1},
		{"neopbx_asterisk_ws_bytes_total", "to_asterisk", 800},
		{"neopbx_asterisk_ws_closed_total", "browser", 1},
		{"neopbx_asterisk_ws_refused_total", "signed_out", 1},
	} {
		if v := byLabel(c.name, c.label); v != c.want {
			t.Errorf("%s{%s} = %v, want %v", c.name, c.label, v, c.want)
		}
	}
}
