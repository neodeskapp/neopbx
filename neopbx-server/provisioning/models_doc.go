package provisioning

import (
	"fmt"
	"strings"
)

// The models table in docs/provisioning.md is written from the catalog,
// between these two lines: cmd/phonedocs puts it there, and a test fails
// when the file holds another table.
const (
	ModelsDocStart = "<!-- models: written by `go run ./cmd/phonedocs` from provisioning/vendors, do not edit -->"
	ModelsDocEnd   = "<!-- models: end -->"
)

// ModelsMarkdown is the table of every vendor's models, one section per
// vendor in the catalog's order and the models in the vendor's order.
func ModelsMarkdown(c *Catalog) string {
	var b strings.Builder
	for i, v := range c.Vendors() {
		if i > 0 {
			b.WriteString("\n")
		}
		fmt.Fprintf(&b, "### %s\n\n", v.Name)
		b.WriteString("| Model | Family | Firmware | Lines | Keys | Expansion modules | Codecs | TLS | SRTP | Tested |\n")
		b.WriteString("|---|---|---|---|---|---|---|---|---|---|\n")
		for _, m := range v.Models {
			firmware := ""
			if f := v.FirmwareLine(m.Firmware); f != nil {
				firmware = f.Name
			}
			expansion := ""
			if e := m.Expansion; e != nil {
				expansion = fmt.Sprintf("%d %s, %d keys each", e.Modules, e.Name, e.Keys)
			}
			if m.DECTHandsets > 0 {
				expansion = strings.TrimPrefix(expansion+fmt.Sprintf(", %d DECT handsets", m.DECTHandsets), ", ")
			}
			srtp, tested := "no", "no"
			if m.SRTP {
				srtp = "yes"
			}
			if m.TestedFirmware != "" {
				tested = m.TestedFirmware
			}
			fmt.Fprintf(&b, "| %s | %s | %s | %d | %d | %s | %s | %s | %s | %s |\n", m.Name, m.Family, firmware, m.Lines,
				m.LineKeys, expansion, strings.Join(m.Codecs, ", "), strings.Join(m.TLSVersions, ", "), srtp, tested)
		}
	}
	return b.String()
}

// ReplaceModelsDoc puts the table between the two marker lines of doc.
func ReplaceModelsDoc(doc, table string) (string, error) {
	start := strings.Index(doc, ModelsDocStart+"\n")
	end := strings.Index(doc, ModelsDocEnd)
	if start < 0 || end < start {
		return "", fmt.Errorf("the file has no %q and %q lines", ModelsDocStart, ModelsDocEnd)
	}
	return doc[:start+len(ModelsDocStart)+1] + table + doc[end:], nil
}
