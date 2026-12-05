package branding

import (
	"fmt"
	"math"
)

// The console's contrast rule, the same as web-ui/tests/unit/contrast.test.ts
// checks for the built-in palettes (WCAG 1.4.3 and 1.4.11): every text
// colour reaches 4.5:1 on every surface, borders, the focus ring, the away
// dot and the chart colours 3:1. A palette an admin saves must keep it;
// Check finds the pairs that do not.

// Surfaces, texts and parts are the console's tokens, with the palette key
// each one reads. The tokens without a palette key are fixed per theme
// (fixedTokens).
var (
	checkSurfaces = []token{{"--bg", "bgPrimary"}, {"--bg-subtle", "bgSecondary"}, {"--hover", "bgTertiary"}, {"--bg-float", "bgElevated"}}
	checkTexts    = []token{
		{"--text", "textPrimary"}, {"--text-muted", "textSecondary"}, {"--accent", "accentBlue"},
		{"--success", "accentGreen"}, {"--danger", "accentRed"}, {"--warning", "accentYellow"}, {"--info", "accentPurple"},
	}
	checkParts         = []token{{"--border", "borderPrimary"}, {"--focus", "accentBlue"}, {"--presence-away", ""}}
	checkSeries        = []token{{"--series-1", ""}, {"--series-2", ""}, {"--series-3", ""}}
	checkChartSurfaces = checkSurfaces[:2]
)

type token struct {
	name, key string
}

// fixedTokens are the colours tokens.css sets itself, per theme, that a
// palette does not change. TestFixedTokensMatchTokensCSS keeps them in
// step with the file.
var fixedTokens = map[string]map[string]string{
	"light": {"--presence-away": "#aa8000", "--series-1": "#1f6feb", "--series-2": "#c85a1e", "--series-3": "#0f9e96"},
	"dark":  {"--presence-away": "#e3b341", "--series-1": "#4493ec", "--series-2": "#d06a2c", "--series-3": "#22a49a"},
}

// Minimum contrast ratios.
const (
	MinText = 4.5
	MinPart = 3.0
)

// Problem is a pair of colours of a palette below its limit: the token in
// front, the one behind, the ratio it reaches and the one it needs.
type Problem struct {
	Theme string  `json:"theme"`
	Front string  `json:"front"`
	Back  string  `json:"back"`
	Ratio float64 `json:"ratio"`
	Min   float64 `json:"min"`
}

func (p Problem) String() string {
	return fmt.Sprintf("%s: %s on %s reaches %.2f:1, needs %.1f:1", p.Theme, p.Front, p.Back, p.Ratio, p.Min)
}

// Check returns the pairs of a full palette (Derive done) of a theme that
// break the contrast rule, nil when it holds. A colour that does not read
// counts as a problem of its own with ratio 0.
func Check(theme string, p Palette) []Problem {
	var out []Problem
	color := func(t token) (rgba, bool) {
		if t.key == "" {
			return parseColor(fixedTokens[theme][t.name])
		}
		return parseColor(p[t.key])
	}
	bg, okBG := color(checkSurfaces[0])
	pair := func(front, back token, min float64) {
		f, ok1 := color(front)
		b, ok2 := color(back)
		if !ok1 || !ok2 {
			out = append(out, Problem{Theme: theme, Front: front.name, Back: back.name, Min: min})
			return
		}
		if b.a < 1 && okBG {
			b = b.over(bg)
		}
		if r := ratio(f, b); r < min {
			out = append(out, Problem{Theme: theme, Front: front.name, Back: back.name, Ratio: math.Floor(r*100) / 100, Min: min})
		}
	}
	for _, s := range checkSurfaces {
		for _, t := range checkTexts {
			pair(t, s, MinText)
		}
	}
	// Text on the accent and on its hover shade
	on, _ := parseColor(p.OnAccent())
	for _, back := range []token{{"--accent", "accentBlue"}, {"--accent-hover", "accentBlueHover"}} {
		b, ok := color(back)
		if !ok {
			continue
		}
		if r := ratio(on, b); r < MinText {
			out = append(out, Problem{Theme: theme, Front: "--on-accent", Back: back.name, Ratio: math.Floor(r*100) / 100, Min: MinText})
		}
	}
	// Text on the tint of a selected item: the accent at 15 % over the page
	if acc, ok := color(token{"--accent", "accentBlue"}); ok && okBG {
		tint := rgba{acc.r, acc.g, acc.b, 0.15}.over(bg)
		for _, t := range checkTexts[:2] {
			f, ok := color(t)
			if !ok {
				continue
			}
			if r := ratio(f, tint); r < MinText {
				out = append(out, Problem{Theme: theme, Front: t.name, Back: "--accent-tint", Ratio: math.Floor(r*100) / 100, Min: MinText})
			}
		}
	}
	for _, s := range checkSurfaces {
		for _, t := range checkParts {
			pair(t, s, MinPart)
		}
	}
	for _, s := range checkChartSurfaces {
		for _, t := range checkSeries {
			pair(t, s, MinPart)
		}
	}
	return out
}

// CheckBoth checks the light and the dark palette.
func CheckBoth(p Palettes) []Problem {
	return append(Check("light", p.Light), Check("dark", p.Dark)...)
}
