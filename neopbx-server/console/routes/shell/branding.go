package shell

import (
	_ "embed"
	"encoding/json"
	"net/http"
	"regexp"
	"sort"
	"strings"
)

// favicon is the NeoPBX favicon, the file of web-ui/static/img/brand
// (from neodeskapp/branding, neopbx/svg) unchanged. An uploaded favicon
// replaces it once branding exists.
//
//go:embed favicon.svg
var favicon []byte

// paletteName is a palette key ("bgPrimary"); paletteValue a colour the
// stylesheet may carry: no character that ends a declaration or a block.
var (
	paletteName  = regexp.MustCompile(`^[a-z][A-Za-z0-9]{0,40}$`)
	paletteValue = regexp.MustCompile(`^[#(),.%\sA-Za-z0-9-]{1,60}$`)
	upper        = regexp.MustCompile(`[A-Z]`)
)

// brandingCSS writes the two palettes as the variables tokens.css reads
// (bgPrimary becomes --bg-primary), one block per theme. Without the
// palettes file it is empty and tokens.css keeps its defaults.
func brandingCSS(pal map[string]json.RawMessage) string {
	var b strings.Builder
	for _, theme := range []string{"light", "dark"} {
		var p map[string]string
		if raw, ok := pal[theme]; !ok || json.Unmarshal(raw, &p) != nil || len(p) == 0 {
			continue
		}
		keys := make([]string, 0, len(p))
		for k := range p {
			keys = append(keys, k)
		}
		sort.Strings(keys)
		b.WriteString(":root[data-theme='" + theme + "'] {\n")
		for _, k := range keys {
			v := strings.TrimSpace(p[k])
			if !paletteName.MatchString(k) || !paletteValue.MatchString(v) {
				continue
			}
			name := "--" + upper.ReplaceAllStringFunc(k, func(c string) string { return "-" + strings.ToLower(c) })
			b.WriteString("\t" + name + ": " + v + ";\n")
		}
		b.WriteString("}\n")
	}
	return b.String()
}

func (h *handlers) brandingCSS(w http.ResponseWriter, _ *http.Request) {
	w.Header().Set("Content-Type", "text/css; charset=utf-8")
	w.Header().Set("Cache-Control", "no-cache")
	_, _ = w.Write([]byte(brandingCSS(h.palettes)))
}

func (h *handlers) favicon(w http.ResponseWriter, _ *http.Request) {
	w.Header().Set("Content-Type", "image/svg+xml")
	w.Header().Set("Cache-Control", "no-cache")
	_, _ = w.Write(favicon)
}
