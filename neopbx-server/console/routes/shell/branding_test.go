package shell

import (
	"encoding/json"
	"strings"
	"testing"
)

func TestBrandingCSSLeavesOutWhatCouldBreakTheStylesheet(t *testing.T) {
	pal := map[string]json.RawMessage{
		"light": json.RawMessage(`{"bgPrimary":"#ffffff","textPrimary":"red;} body{display:none","__proto":"#000","accentBlueMuted":"rgba(27, 98, 207, 0.12)"}`),
		"dark":  json.RawMessage(`null`),
	}
	css := brandingCSS(pal)
	want := ":root[data-theme='light'] {\n\t--accent-blue-muted: rgba(27, 98, 207, 0.12);\n\t--bg-primary: #ffffff;\n}\n"
	if css != want {
		t.Errorf("got\n%s\nwant\n%s", css, want)
	}
	if strings.Contains(css, "display") {
		t.Error("a value that ends the declaration got in")
	}
	if brandingCSS(nil) != "" {
		t.Error("no palettes should give an empty stylesheet")
	}
}
