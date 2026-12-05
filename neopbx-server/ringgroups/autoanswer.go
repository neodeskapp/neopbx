package ringgroups

import (
	_ "embed"
	"encoding/json"
	"fmt"
	"sort"
)

//go:embed autoanswer.json
var autoAnswerJSON []byte

// Vendor is how one phone vendor is asked to answer by itself.
type Vendor struct {
	ID   string `json:"id"`
	Name string `json:"name"`
	// Headers are the SIP headers added to the INVITE, by name.
	Headers map[string]string `json:"headers"`
	Sources []string          `json:"sources"`
	Note    string            `json:"note"`
}

type autoAnswerFile struct {
	About   string   `json:"about"`
	Default string   `json:"default"`
	Vendors []Vendor `json:"vendors"`
}

var autoAnswer = mustAutoAnswer(autoAnswerJSON)

func mustAutoAnswer(raw []byte) autoAnswerFile {
	f, err := parseAutoAnswer(raw)
	if err != nil {
		panic(err)
	}
	return f
}

func parseAutoAnswer(raw []byte) (autoAnswerFile, error) {
	var f autoAnswerFile
	if err := json.Unmarshal(raw, &f); err != nil {
		return f, fmt.Errorf("ringgroups: autoanswer.json: %w", err)
	}
	seen := map[string]bool{}
	for _, v := range f.Vendors {
		if v.ID == "" || seen[v.ID] || len(v.Headers) == 0 || len(v.Sources) == 0 {
			return f, fmt.Errorf("ringgroups: autoanswer.json: vendor %q needs an id of its own, headers and sources", v.ID)
		}
		seen[v.ID] = true
	}
	if !seen[f.Default] {
		return f, fmt.Errorf("ringgroups: autoanswer.json: the default vendor %q is not listed", f.Default)
	}
	return f, nil
}

// Vendors lists the vendors of the data file in its order.
func Vendors() []Vendor { return append([]Vendor(nil), autoAnswer.Vendors...) }

// VendorFor returns a vendor's entry, or the default one for a vendor the
// file does not list.
func VendorFor(id string) Vendor {
	for _, v := range autoAnswer.Vendors {
		if v.ID == id {
			return v
		}
	}
	return VendorFor(autoAnswer.Default)
}

// AutoAnswerVariables returns the channel variables that add a vendor's
// auto-answer headers to the INVITE: PJSIP_HEADER(add,<name>).
func AutoAnswerVariables(vendor string) map[string]string {
	v := VendorFor(vendor)
	names := make([]string, 0, len(v.Headers))
	for name := range v.Headers {
		names = append(names, name)
	}
	sort.Strings(names)
	out := make(map[string]string, len(names))
	for _, name := range names {
		out["PJSIP_HEADER(add,"+name+")"] = v.Headers[name]
	}
	return out
}
