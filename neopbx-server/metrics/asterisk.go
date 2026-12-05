package metrics

import "github.com/prometheus/client_golang/prometheus"

// AsteriskMetrics are the server's link to Asterisk: whether it is up,
// how often it came back, and how the configuration applies went.
type AsteriskMetrics struct {
	connected  prometheus.Gauge
	reconnects prometheus.Counter
	applies    prometheus.Counter
	failures   prometheus.Counter
	restarts   prometheus.Counter
}

func newAsteriskMetrics(reg prometheus.Registerer) *AsteriskMetrics {
	m := &AsteriskMetrics{
		connected: prometheus.NewGauge(prometheus.GaugeOpts{
			Name: "neopbx_asterisk_connected",
			Help: "1 while the server's ARI connection to Asterisk is up, else 0",
		}),
		reconnects: prometheus.NewCounter(prometheus.CounterOpts{
			Name: "neopbx_asterisk_reconnects_total",
			Help: "Times the ARI connection came back after it was lost",
		}),
		applies: prometheus.NewCounter(prometheus.CounterOpts{
			Name: "neopbx_asterisk_config_applies_total",
			Help: "Times the server wrote Asterisk's configuration and reloaded what changed, failed ones included",
		}),
		failures: prometheus.NewCounter(prometheus.CounterOpts{
			Name: "neopbx_asterisk_config_apply_failures_total",
			Help: "Applies of Asterisk's configuration that failed: refused settings, a failed write or a failed reload",
		}),
		restarts: prometheus.NewCounter(prometheus.CounterOpts{
			Name: "neopbx_asterisk_restarts_total",
			Help: "Restarts of Asterisk the server asked for",
		}),
	}
	reg.MustRegister(m.connected, m.reconnects, m.applies, m.failures, m.restarts)
	return m
}

// SetConnected records whether the ARI connection is up.
func (m *AsteriskMetrics) SetConnected(up bool) {
	if m == nil {
		return
	}
	if up {
		m.connected.Set(1)
	} else {
		m.connected.Set(0)
	}
}

// Reconnected counts a connection that came back after it was lost.
func (m *AsteriskMetrics) Reconnected() {
	if m == nil {
		return
	}
	m.reconnects.Inc()
}

// Applied counts an apply of the configuration, and a failure.
func (m *AsteriskMetrics) Applied(failed bool) {
	if m == nil {
		return
	}
	m.applies.Inc()
	if failed {
		m.failures.Inc()
	}
}

// Restarted counts a restart of Asterisk the server asked for.
func (m *AsteriskMetrics) Restarted() {
	if m == nil {
		return
	}
	m.restarts.Inc()
}

// Asterisk is the recorder of the link to Asterisk, nil while its group
// is off.
func (c *Collector) Asterisk() *AsteriskMetrics {
	if c == nil {
		return nil
	}
	return c.ast
}
