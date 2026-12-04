package static

import (
	"errors"
	"io/fs"
	"os"
	"path/filepath"
	"testing"
)

// The binary's tree loads whatever lang/ and themes/ hold, none included,
// and never shows the placeholder.
func TestEmbeddedTreeLoadsWithoutTheOtherFolders(t *testing.T) {
	tree, err := Embedded()
	if err != nil {
		t.Fatal(err)
	}
	if _, err := fs.Stat(tree, ".gitkeep"); !errors.Is(err, fs.ErrNotExist) {
		t.Errorf("the placeholder is visible: %v", err)
	}
	lang := Sub(tree, "lang")
	if _, err := fs.ReadDir(lang, "."); err != nil && !errors.Is(err, fs.ErrNotExist) {
		t.Errorf("lang: %v", err)
	}
}

func TestFilesFromDisk(t *testing.T) {
	dir := t.TempDir()
	if err := os.MkdirAll(filepath.Join(dir, "lang"), 0o755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(dir, "lang", "en.json"), []byte("{}"), 0o644); err != nil {
		t.Fatal(err)
	}
	tree, err := Files(dir)
	if err != nil {
		t.Fatal(err)
	}
	if _, err := fs.ReadFile(Sub(tree, "lang"), "en.json"); err != nil {
		t.Errorf("en.json from disk: %v", err)
	}
	if _, err := fs.ReadFile(Sub(tree, "themes"), "x.json"); !errors.Is(err, fs.ErrNotExist) {
		t.Errorf("a missing folder: %v", err)
	}
	if _, err := Files(filepath.Join(dir, "missing")); err == nil {
		t.Error("a missing folder opened")
	}
}
