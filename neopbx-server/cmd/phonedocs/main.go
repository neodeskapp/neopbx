// Command phonedocs writes the table of supported phone models in
// docs/provisioning.md from the catalog (provisioning/vendors):
//
//	go run ./cmd/phonedocs
//
// It replaces what stands between the table's two marker lines and leaves
// the rest of the file as it is. A test in package provisioning fails when
// the file holds another table.
package main

import (
	"flag"
	"fmt"
	"os"

	"github.com/neodeskapp/neopbx/neopbx-server/provisioning"
)

func main() {
	file := flag.String("file", "../docs/provisioning.md", "the page that holds the table")
	flag.Parse()
	if err := write(*file); err != nil {
		fmt.Fprintln(os.Stderr, "phonedocs:", err)
		os.Exit(1)
	}
}

func write(file string) error {
	c, err := provisioning.LoadCatalog()
	if err != nil {
		return err
	}
	doc, err := os.ReadFile(file)
	if err != nil {
		return err
	}
	out, err := provisioning.ReplaceModelsDoc(string(doc), provisioning.ModelsMarkdown(c))
	if err != nil {
		return fmt.Errorf("%s: %w", file, err)
	}
	return os.WriteFile(file, []byte(out), 0o644)
}
