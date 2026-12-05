package metrics

import "testing"

// The link's metrics exist only with their group on, and count what the
// link reports.
func TestAsteriskMetrics(t *testing.T) {
	var none *Collector
	none.Asterisk().SetConnected(true) // nil-safe
	if hasPrefix(scrape(t, New(Settings{})), "neopbx_asterisk_") {
		t.Error("neopbx_asterisk_* without the group")
	}
	c := New(Settings{Asterisk: true})
	m := c.Asterisk()
	m.SetConnected(true)
	m.Reconnected()
	m.Reconnected()
	m.Applied(false)
	m.Applied(true)
	m.Restarted()
	got := scrape(t, c)
	for name, want := range map[string]float64{
		"neopbx_asterisk_connected":                   1,
		"neopbx_asterisk_reconnects_total":            2,
		"neopbx_asterisk_config_applies_total":        2,
		"neopbx_asterisk_config_apply_failures_total": 1,
		"neopbx_asterisk_restarts_total":              1,
	} {
		f, ok := got[name]
		if !ok {
			t.Errorf("%s is missing", name)
			continue
		}
		m := f.GetMetric()[0]
		v := m.GetCounter().GetValue()
		if m.GetGauge() != nil {
			v = m.GetGauge().GetValue()
		}
		if v != want {
			t.Errorf("%s = %v, want %v", name, v, want)
		}
	}
	m.SetConnected(false)
	if v := scrape(t, c)["neopbx_asterisk_connected"].GetMetric()[0].GetGauge().GetValue(); v != 0 {
		t.Errorf("connected after the loss: %v", v)
	}
}
