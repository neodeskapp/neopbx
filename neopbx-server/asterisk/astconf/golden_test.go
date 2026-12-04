package astconf

import (
	"bytes"
	"flag"
	"os"
	"path/filepath"
	"reflect"
	"sort"
	"strings"
	"testing"
)

var update = flag.Bool("update", false, "rewrite the golden files in testdata/golden")

const goldenDir = "testdata/golden"

// TestRenderMatchesGolden compares every file rendered from the sample with
// its reviewed golden file. Run "go test -run TestRenderMatchesGolden
// -update" after a deliberate change and review the diff line by line.
func TestRenderMatchesGolden(t *testing.T) {
	files, err := Render(sampleConfig())
	if err != nil {
		t.Fatal(err)
	}
	if *update {
		old, _ := filepath.Glob(filepath.Join(goldenDir, "*.conf"))
		for _, f := range old {
			if err := os.Remove(f); err != nil {
				t.Fatal(err)
			}
		}
		for name, b := range files {
			if err := os.WriteFile(filepath.Join(goldenDir, name), b, 0o644); err != nil {
				t.Fatal(err)
			}
		}
	}
	entries, err := os.ReadDir(goldenDir)
	if err != nil {
		t.Fatal(err)
	}
	var golden []string
	for _, e := range entries {
		if !strings.HasPrefix(e.Name(), ".") {
			golden = append(golden, e.Name())
		}
	}
	sort.Strings(golden)
	if !reflect.DeepEqual(golden, files.Names()) {
		t.Fatalf("rendered files %v, golden files %v", files.Names(), golden)
	}
	for _, name := range golden {
		want, err := os.ReadFile(filepath.Join(goldenDir, name))
		if err != nil {
			t.Fatal(err)
		}
		if !bytes.Equal(files[name], want) {
			t.Errorf("%s differs from its golden file; got:\n%s", name, files[name])
		}
	}
}

// TestRenderIsDeterministic renders the sample with its lists in a
// different order and expects the same bytes.
func TestRenderIsDeterministic(t *testing.T) {
	a, err := Render(sampleConfig())
	if err != nil {
		t.Fatal(err)
	}
	cfg := sampleConfig()
	reverse := func(n int, swap func(i, j int)) {
		for i, j := 0, n-1; i < j; i, j = i+1, j-1 {
			swap(i, j)
		}
	}
	reverse(len(cfg.Devices), func(i, j int) { cfg.Devices[i], cfg.Devices[j] = cfg.Devices[j], cfg.Devices[i] })
	reverse(len(cfg.Trunks), func(i, j int) { cfg.Trunks[i], cfg.Trunks[j] = cfg.Trunks[j], cfg.Trunks[i] })
	reverse(len(cfg.Hints), func(i, j int) { cfg.Hints[i], cfg.Hints[j] = cfg.Hints[j], cfg.Hints[i] })
	reverse(len(cfg.MusicOnHold), func(i, j int) {
		cfg.MusicOnHold[i], cfg.MusicOnHold[j] = cfg.MusicOnHold[j], cfg.MusicOnHold[i]
	})
	reverse(len(cfg.Modules), func(i, j int) { cfg.Modules[i], cfg.Modules[j] = cfg.Modules[j], cfg.Modules[i] })
	reverse(len(cfg.System.LocalNetworks), func(i, j int) {
		cfg.System.LocalNetworks[i], cfg.System.LocalNetworks[j] = cfg.System.LocalNetworks[j], cfg.System.LocalNetworks[i]
	})
	b, err := Render(cfg)
	if err != nil {
		t.Fatal(err)
	}
	for _, name := range a.Names() {
		if !bytes.Equal(a[name], b[name]) {
			t.Errorf("%s depends on the order of the input lists", name)
		}
	}
}
