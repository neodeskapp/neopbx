package metrics

import (
	"strings"
	"testing"
	"time"
)

func TestTLSMetrics(t *testing.T) {
	c := New(Settings{TLS: true})
	m := c.TLS()
	end := time.Date(2027, 3, 1, 0, 0, 0, 0, time.UTC)
	m.SetCertificate("self_signed", end.Add(-time.Hour), true)
	m.SetCertificate("acme", end, false)
	m.Order("success")
	m.Order("rate_limited")
	var b strings.Builder
	if err := c.WritePrometheus(&b); err != nil {
		t.Fatal(err)
	}
	out := b.String()
	for _, want := range []string{
		`neopbx_tls_certificate_expiry_timestamp_seconds{source="acme"} 1.8038592e+09`,
		"neopbx_tls_certificate_self_signed 0",
		`neopbx_acme_orders_total{result="success"} 1`,
		`neopbx_acme_orders_total{result="failure"} 0`,
		`neopbx_acme_orders_total{result="rate_limited"} 1`,
	} {
		if !strings.Contains(out, want) {
			t.Errorf("no %q in\n%s", want, out)
		}
	}
	if strings.Contains(out, `source="self_signed"`) {
		t.Error("the old source's series stays")
	}
	// Off: nil and safe.
	var off *TLSMetrics = New(Settings{}).TLS()
	off.SetCertificate("acme", end, false)
	off.Order("success")
}
