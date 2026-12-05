package metrics

import (
	"time"

	"github.com/prometheus/client_golang/prometheus"
)

// TLSMetrics are the certificate the server uses and its ACME orders. An
// alert on neopbx_tls_certificate_expiry_timestamp_seconds - time() warns
// before a certificate ends, whatever its source.
type TLSMetrics struct {
	expiry     *prometheus.GaugeVec
	selfSigned prometheus.Gauge
	orders     *prometheus.CounterVec
}

func newTLSMetrics(reg prometheus.Registerer) *TLSMetrics {
	m := &TLSMetrics{
		expiry: prometheus.NewGaugeVec(prometheus.GaugeOpts{
			Name: "neopbx_tls_certificate_expiry_timestamp_seconds",
			Help: "When the certificate in use ends, as a Unix time; the label names its source",
		}, []string{"source"}),
		selfSigned: prometheus.NewGauge(prometheus.GaugeOpts{
			Name: "neopbx_tls_certificate_self_signed",
			Help: "1 while the certificate in use is self-signed, else 0",
		}),
		orders: prometheus.NewCounterVec(prometheus.CounterOpts{
			Name: "neopbx_acme_orders_total",
			Help: "ACME orders by result: success, failure or rate_limited",
		}, []string{"result"}),
	}
	for _, r := range []string{"success", "failure", "rate_limited"} {
		m.orders.WithLabelValues(r)
	}
	reg.MustRegister(m.expiry, m.selfSigned, m.orders)
	return m
}

// TLS returns the certificate recorder, nil when the group is off.
func (c *Collector) TLS() *TLSMetrics {
	if c == nil {
		return nil
	}
	return c.tls
}

// SetCertificate records the certificate in use.
func (m *TLSMetrics) SetCertificate(source string, notAfter time.Time, selfSigned bool) {
	if m == nil {
		return
	}
	m.expiry.Reset()
	m.expiry.WithLabelValues(source).Set(float64(notAfter.Unix()))
	if selfSigned {
		m.selfSigned.Set(1)
	} else {
		m.selfSigned.Set(0)
	}
}

// Order counts an ACME order by its result.
func (m *TLSMetrics) Order(result string) {
	if m == nil {
		return
	}
	m.orders.WithLabelValues(result).Inc()
}
