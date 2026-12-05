package metrics

import (
	"bytes"
	"sort"
	"strings"
	"testing"

	dto "github.com/prometheus/client_model/go"
	"github.com/prometheus/common/expfmt"
	"github.com/prometheus/common/model"
)

// scrape parses what c writes.
func scrape(t *testing.T, c *Collector) map[string]*dto.MetricFamily {
	t.Helper()
	var buf bytes.Buffer
	if err := c.WritePrometheus(&buf); err != nil {
		t.Fatalf("WritePrometheus: %v", err)
	}
	parser := expfmt.NewTextParser(model.UTF8Validation)
	families, err := parser.TextToMetricFamilies(&buf)
	if err != nil {
		t.Fatalf("parse: %v\n%s", err, buf.String())
	}
	return families
}

func labelNames(m *dto.Metric) string {
	var names []string
	for _, l := range m.GetLabel() {
		names = append(names, l.GetName())
	}
	sort.Strings(names)
	return strings.Join(names, ",")
}

func hasPrefix(families map[string]*dto.MetricFamily, prefix string) bool {
	for name := range families {
		if strings.HasPrefix(name, prefix) {
			return true
		}
	}
	return false
}

// NEOPBX_METRICS_RUNTIME switches the standard Go and process collectors.
func TestRuntimeSwitch(t *testing.T) {
	on := scrape(t, New(Settings{Runtime: true}))
	for _, name := range []string{"go_goroutines", "go_gc_duration_seconds", "go_memstats_heap_alloc_bytes", "process_start_time_seconds"} {
		if _, ok := on[name]; !ok {
			t.Errorf("runtime on: %s is missing", name)
		}
	}
	off := scrape(t, New(Settings{}))
	if hasPrefix(off, "go_") || hasPrefix(off, "process_") {
		t.Errorf("runtime off still has go_* or process_* metrics")
	}
}

// Every target says which build runs.
func TestBuildInfo(t *testing.T) {
	families := scrape(t, New(Settings{Version: "0.0.2"}))
	f, ok := families["neopbx_build_info"]
	if !ok {
		t.Fatal("neopbx_build_info is missing")
	}
	m := f.GetMetric()[0]
	if m.GetGauge().GetValue() != 1 || labelNames(m) != "version" || m.GetLabel()[0].GetValue() != "0.0.2" {
		t.Errorf("neopbx_build_info = %v", m)
	}
}
