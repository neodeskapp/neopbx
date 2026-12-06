package helm

import (
	"io/fs"
	"os"
	"path/filepath"
	"regexp"
	"testing"
)

func TestChartUsesDocumentedSettings(t *testing.T) {
	doc, err := os.ReadFile("../../../neopbx-server/console/config/doc.go")
	if err != nil {
		t.Fatal(err)
	}
	row := regexp.MustCompile(`(?m)^//\t(NEOPBX_[A-Z0-9_]+)\s+`)
	documented := make(map[string]bool)
	for _, match := range row.FindAllStringSubmatch(string(doc), -1) {
		documented[match[1]] = true
	}

	env := regexp.MustCompile(`\bNEOPBX_[A-Z0-9_]+\b`)
	checked := 0
	err = filepath.WalkDir("../neopbx", func(path string, entry fs.DirEntry, err error) error {
		if err != nil || entry.IsDir() {
			return err
		}
		source, err := os.ReadFile(path)
		if err != nil {
			return err
		}
		for _, name := range env.FindAllString(string(source), -1) {
			checked++
			if !documented[name] {
				t.Errorf("%s uses %s, which is missing from config/doc.go", path, name)
			}
		}
		return nil
	})
	if err != nil {
		t.Fatal(err)
	}
	if checked == 0 {
		t.Fatal("no server settings found in the chart")
	}
}
