package provisioning

import (
	"encoding/xml"
	"errors"
	"io/fs"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"testing"
)

// firmwareSettings reads the setting names out of a vendor's file, in the
// form its firmware line lists them. Vendors join here when their models
// name a firmware line.
var firmwareSettings = map[string]func(t *testing.T, body []byte) []string{
	"auerswald": func(t *testing.T, body []byte) []string {
		// Element paths below the configuration, attributes as @name
		var root xmlNode
		if err := xml.Unmarshal(body, &root); err != nil {
			t.Fatal(err)
		}
		var out []string
		var walk func(n xmlNode, path string)
		walk = func(n xmlNode, path string) {
			for _, a := range n.Attrs {
				out = append(out, path+"/@"+a.Name.Local)
			}
			for _, c := range n.Children {
				walk(c, strings.TrimPrefix(path+"/"+c.XMLName.Local, "/"))
			}
		}
		for _, c := range root.Children {
			walk(c, c.XMLName.Local)
			out = append(out, c.XMLName.Local)
		}
		return out
	},
	"fanvil": func(t *testing.T, body []byte) []string {
		var out []string
		for name := range fanvilParameters(t, body) {
			out = append(out, fanvilLineNumber.ReplaceAllString(name, "SIPN "))
		}
		return out
	},
	"grandstream": func(t *testing.T, body []byte) []string {
		// The XML alias templates list an account's settings once, for
		// account 1; the line names them account.N.
		_, params := grandstreamParameters(t, body)
		var out []string
		for _, name := range sortedKeys(params) {
			out = append(out, grandstreamAccountName.ReplaceAllString(name, "$1.N."))
		}
		return out
	},
	"snom": func(t *testing.T, body []byte) []string {
		s := parseSnom(t, body)
		var out []string
		for _, it := range s.Settings.Items {
			out = append(out, it.XMLName.Local)
		}
		if len(s.Keys) > 0 {
			out = append(out, "fkey")
		}
		return out
	},
}

var (
	fanvilLineNumber       = regexp.MustCompile(`^SIP[0-9]+ `)
	grandstreamAccountName = regexp.MustCompile(`^(account|pks\.[a-z]+)\.[0-9]+\.`)
)

// xmlNode is any XML element with its attributes and children.
type xmlNode struct {
	XMLName  xml.Name
	Attrs    []xml.Attr `xml:",any,attr"`
	Children []xmlNode  `xml:",any"`
}

// richProfile uses every part of a profile the model can take: as many
// lines as it holds, a key on every kind, one on the last expansion
// module, and every optional setting.
func richProfile(m *Model, mac string) Profile {
	p := sampleProfile(m.ID, mac, 2)
	p.Lines = p.Lines[:min(len(p.Lines), m.Lines)]
	var keys []Key
	for _, k := range p.Keys {
		if k.Index <= m.KeyCapacity() && (k.Kind != KeyLine || k.Line <= len(p.Lines)) {
			keys = append(keys, k)
		}
	}
	if m.Expansion != nil {
		keys = append(keys, Key{Index: m.KeyCapacity(), Kind: KeyBLF, Value: "204", Label: "Module"})
	}
	p.Keys = keys
	return p
}

// TestFilesUseOnlyTheirFirmwaresSettings renders every model of a vendor
// with firmware lines and checks each setting of its files against the
// list of its line: a template that writes a setting the vendor documents
// for another firmware, or not at all, fails here.
func TestFilesUseOnlyTheirFirmwaresSettings(t *testing.T) {
	c, drivers := testDrivers(t)
	for vendor, names := range firmwareSettings {
		v := c.Vendor(vendor)
		for _, m := range v.Models {
			t.Run(m.ID, func(t *testing.T) {
				line := v.FirmwareLine(m.Firmware)
				if line == nil {
					t.Fatalf("%s names no firmware line", m.ID)
				}
				mac := macFor(vendor)
				p := richProfile(m, mac)
				d := drivers[vendor]
				for _, spec := range d.Files(m, mac) {
					r, err := d.Render(spec, RenderInput{Profile: &p, Model: m, MAC: mac})
					if err != nil {
						t.Fatalf("%s: %v", spec.Name, err)
					}
					seen := 0
					for _, name := range names(t, r.Body) {
						seen++
						if !line.Knows(name) {
							t.Errorf("%s writes %s, which firmware %s does not list (vendors/%s/firmware/%s.json)", spec.Name, name, line.Name, vendor, line.ID)
						}
					}
					if seen == 0 {
						t.Fatalf("%s: no setting read", spec.Name)
					}
				}
			})
		}
	}
}

// TestTheDocsListEveryModel compares the models table in
// docs/provisioning.md with the catalog.
func TestTheDocsListEveryModel(t *testing.T) {
	c, _ := testDrivers(t)
	path := filepath.Join("..", "..", "docs", "provisioning.md")
	doc, err := os.ReadFile(path)
	if errors.Is(err, fs.ErrNotExist) {
		// The call sandbox mounts neopbx-server alone; the go job runs it
		t.Skip("docs/provisioning.md is not beside neopbx-server here")
	}
	if err != nil {
		t.Fatal(err)
	}
	want, err := ReplaceModelsDoc(string(doc), ModelsMarkdown(c))
	if err != nil {
		t.Fatal(err)
	}
	if want != string(doc) {
		t.Errorf("the models table in docs/provisioning.md is not the catalog's:\n%s\nrun in neopbx-server: go run ./cmd/phonedocs", lineDiff(want, string(doc)))
	}
	for _, v := range c.Vendors() {
		for _, m := range v.Models {
			if !strings.Contains(string(doc), "| "+m.Name+" | "+m.Family+" |") {
				t.Errorf("the table has no row for %s", m.ID)
			}
		}
	}
}
