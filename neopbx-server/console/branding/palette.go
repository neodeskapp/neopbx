package branding

import (
	"encoding/json"
	"fmt"
	"sort"
	"strings"
)

// Palette is the colours of one theme (light or dark), keyed as in
// config/theme-palettes.json ("bgPrimary"). Every value is a CSS colour.
type Palette map[string]string

// Palettes are the light and the dark palette.
type Palettes struct {
	Light Palette `json:"light"`
	Dark  Palette `json:"dark"`
}

// Of is the palette of a theme, "light" or "dark".
func (p Palettes) Of(theme string) Palette {
	if theme == "dark" {
		return p.Dark
	}
	return p.Light
}

// Themes are the two themes in their order.
var Themes = []string{"light", "dark"}

// EditableKeys are the colours an admin sets in a theme of their own. The
// hover shades and tints of the five accents are made from them (Derive).
var EditableKeys = []string{
	"bgPrimary", "bgSecondary", "bgTertiary", "bgElevated",
	"textPrimary", "textSecondary",
	"borderPrimary", "borderSecondary",
	"accentBlue", "accentGreen", "accentRed", "accentYellow", "accentPurple",
}

// accents are the palette keys that have a hover shade and a tint.
var accents = []string{"accentBlue", "accentGreen", "accentRed", "accentYellow", "accentPurple"}

// AllKeys are every key of a full palette: the editable ones and the
// shades made from the accents.
var AllKeys = func() []string {
	out := append([]string{}, EditableKeys...)
	for _, a := range accents {
		out = append(out, a+"Hover", a+"Muted")
	}
	sort.Strings(out)
	return out
}()

// ParsePalettes reads the palettes file. Both themes must be there with
// every key of AllKeys.
func ParsePalettes(raw []byte) (Palettes, error) {
	var p Palettes
	if err := json.Unmarshal(raw, &p); err != nil {
		return Palettes{}, err
	}
	for _, theme := range Themes {
		pal := p.Of(theme)
		for _, k := range AllKeys {
			if _, ok := parseColor(pal[k]); !ok {
				return Palettes{}, fmt.Errorf("the %s palette has no colour %s", theme, k)
			}
		}
	}
	return p, nil
}

// Clone copies a palette.
func (p Palette) Clone() Palette {
	out := make(Palette, len(p))
	for k, v := range p {
		out[k] = v
	}
	return out
}

// Derive fills in the hover shade and the tint of each accent from the
// accent itself: darker on the light theme and lighter on the dark one, as
// in the built-in palettes.
func (p Palette) Derive(dark bool) Palette {
	out := p.Clone()
	for _, a := range accents {
		c, ok := parseColor(p[a])
		if !ok {
			continue
		}
		out[a+"Hover"] = hover(c, dark).hex()
		out[a+"Muted"] = muted(c)
	}
	return out
}

// WithAccent lays an accent colour over a palette, with its hover shade
// and tint; "" leaves the palette as it is.
func (p Palette) WithAccent(accent string, dark bool) Palette {
	c, ok := parseColor(accent)
	if accent == "" || !ok {
		return p
	}
	out := p.Clone()
	out["accentBlue"] = c.hex()
	out["accentBlueHover"] = hover(c, dark).hex()
	out["accentBlueMuted"] = muted(c)
	return out
}

// Editable is the part of a palette an admin edits.
func (p Palette) Editable() Palette {
	out := Palette{}
	for _, k := range EditableKeys {
		if v, ok := p[k]; ok {
			out[k] = v
		}
	}
	return out
}

// cssName is the custom property of a palette key: bgPrimary is
// --bg-primary.
func cssName(key string) string {
	var b strings.Builder
	b.WriteString("--")
	for _, r := range key {
		if r >= 'A' && r <= 'Z' {
			b.WriteByte('-')
			b.WriteRune(r + 'a' - 'A')
			continue
		}
		b.WriteRune(r)
	}
	return b.String()
}

// darkOnAccent is the dark text on the accent, the dark theme's own
// (tokens.css).
const darkOnAccent = "#0c1b1e"

// OnAccent is the text colour on the accent: white or a near black,
// whichever reads better on both the accent and its hover shade.
func (p Palette) OnAccent() string {
	acc, ok1 := parseColor(p["accentBlue"])
	hov, ok2 := parseColor(p["accentBlueHover"])
	if !ok1 || !ok2 {
		return "#ffffff"
	}
	white, _ := parseColor("#ffffff")
	black, _ := parseColor(darkOnAccent)
	w := min(ratio(white, acc), ratio(white, hov))
	b := min(ratio(black, acc), ratio(black, hov))
	if b > w {
		return darkOnAccent
	}
	return "#ffffff"
}

// CSS writes the palettes as the custom properties tokens.css reads, one
// block per theme, and the text on the accent. The text on the accent is
// set under html:root, which outweighs tokens.css's own rule for the dark
// theme and gives way to the more contrast settings of a11y.css, which
// name more.
func CSS(p Palettes) string {
	var b strings.Builder
	for _, theme := range Themes {
		pal := p.Of(theme)
		if len(pal) == 0 {
			continue
		}
		b.WriteString(":root[data-theme='" + theme + "'] {\n")
		for _, k := range AllKeys {
			v, ok := pal[k]
			if !ok || !safeCSSValue(v) {
				continue
			}
			b.WriteString("\t" + cssName(k) + ": " + v + ";\n")
		}
		b.WriteString("}\n")
		b.WriteString("html:root[data-theme='" + theme + "'] {\n\t--on-accent: " + pal.OnAccent() + ";\n}\n")
	}
	return b.String()
}

// safeCSSValue reports a value that is a colour and nothing that could
// end a declaration or a block.
func safeCSSValue(v string) bool {
	if strings.ContainsAny(v, ";{}<>\\\"'") {
		return false
	}
	_, ok := parseColor(v)
	return ok
}
