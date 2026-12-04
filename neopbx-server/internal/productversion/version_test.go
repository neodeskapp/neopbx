package productversion

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

// The embedded version is the repository's VERSION file
func TestProductIsTheRepositoryVersion(t *testing.T) {
	data, err := os.ReadFile(filepath.Join("..", "..", "..", "VERSION"))
	if err != nil {
		t.Fatal(err)
	}
	if want := strings.TrimSpace(string(data)); Product() != want {
		t.Errorf("Product() = %q, VERSION says %q", Product(), want)
	}
}
