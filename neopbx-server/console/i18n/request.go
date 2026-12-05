package i18n

import (
	"net/http"
	"sort"
	"strconv"
	"strings"
)

// CookieName is the cookie that keeps the language someone picked before
// signing in. The web app sets it; it is no secret and not HttpOnly.
const CookieName = "neopbx_lang"

// Pick is the language of a request, the first of these that is loaded:
// the signed-in account's language (account, "" for none), the cookie,
// then Accept-Language, then def. A value that names no loaded language
// gives way to the next.
func (b *Bundle) Pick(r *http.Request, account, def string) string {
	if account != "" && b.Has(account) {
		return account
	}
	if c, err := r.Cookie(CookieName); err == nil && b.Has(c.Value) {
		return c.Value
	}
	if lang := Accepted(b.Has, strings.Join(r.Header.Values("Accept-Language"), ",")); lang != "" {
		return lang
	}
	return def
}

// Accepted is the first language of an Accept-Language header that has
// reports, by quality: for each entry its full tag ("zh-TW"), the language
// the tag stands for (zh-Hant and zh-HK are zh-TW, no and nn are nb), and
// the part before the first dash. "" when none fits.
func Accepted(has func(string) bool, header string) string {
	type entry struct {
		tag string
		q   float64
		pos int
	}
	var list []entry
	for i, part := range strings.Split(header, ",") {
		tag, params, _ := strings.Cut(strings.TrimSpace(part), ";")
		tag = strings.TrimSpace(tag)
		if tag == "" || tag == "*" {
			continue
		}
		q := 1.0
		if v, ok := strings.CutPrefix(strings.TrimSpace(params), "q="); ok {
			if f, err := strconv.ParseFloat(v, 64); err == nil {
				q = f
			}
		}
		if q <= 0 {
			continue
		}
		list = append(list, entry{tag, q, i})
	}
	sort.SliceStable(list, func(i, j int) bool { return list[i].q > list[j].q })
	for _, e := range list {
		for _, code := range candidates(e.tag) {
			if has(code) {
				return code
			}
		}
	}
	return ""
}

// candidates are the codes a browser tag may mean, most exact first.
func candidates(tag string) []string {
	parts := strings.Split(strings.ToLower(tag), "-")
	lang := parts[0]
	var out []string
	if len(parts) > 1 {
		out = append(out, lang+"-"+strings.ToUpper(parts[len(parts)-1]))
	}
	switch lang {
	case "zh":
		for _, p := range parts[1:] {
			switch p {
			case "hant", "tw", "hk", "mo":
				return append(out, "zh-TW", "zh")
			}
		}
	case "no", "nn":
		return append(out, "nb")
	}
	return append(out, lang)
}
