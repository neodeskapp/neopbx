package fax

import (
	"regexp"
	"strconv"
	"strings"
)

// CoverFields are what a cover page can say. The template names each
// with its placeholder: {to_name}, {to_number}, {from_name},
// {from_extension}, {from_fax}, {company}, {date}, {pages}, {subject},
// {note}.
type CoverFields struct {
	ToName, ToNumber                 string
	FromName, FromExtension, FromFax string
	Company, Date, Subject, Note     string
	Pages                            int
}

// CoverPlaceholders lists the placeholders a cover template may use.
var CoverPlaceholders = []string{"to_name", "to_number", "from_name", "from_extension", "from_fax", "company", "date", "pages", "subject", "note"}

var rePlaceholder = regexp.MustCompile(`\{([a-z_]+)\}`)

// coverText fills a cover template: the server's, or the built-in one in
// the sender's language. A line whose placeholders are all empty is left
// out, so a cover without a subject has no "Subject:" line.
func (s *Service) coverText(tpl, lang string, f CoverFields) string {
	if strings.TrimSpace(tpl) == "" {
		if s.o.I18n != nil {
			tpl = s.o.I18n.T(lang, "server.fax.cover_template", nil)
		}
		if tpl == "" || tpl == "server.fax.cover_template" {
			tpl = "Fax\n\nTo: {to_name} {to_number}\nFrom: {from_name} {company}\nFax: {from_fax}\nDate: {date}\nPages: {pages}\nSubject: {subject}\n\n{note}"
		}
	}
	return FillCover(tpl, f)
}

// FillCover fills a cover template with the fields.
func FillCover(tpl string, f CoverFields) string {
	values := map[string]string{
		"to_name": f.ToName, "to_number": f.ToNumber, "from_name": f.FromName, "from_extension": f.FromExtension,
		"from_fax": f.FromFax, "company": f.Company, "date": f.Date, "pages": strconv.Itoa(f.Pages),
		"subject": f.Subject, "note": f.Note,
	}
	var out []string
	for _, line := range strings.Split(strings.ReplaceAll(tpl, "\r\n", "\n"), "\n") {
		names := rePlaceholder.FindAllStringSubmatch(line, -1)
		empty := len(names) > 0
		for _, n := range names {
			if v, ok := values[n[1]]; ok && strings.TrimSpace(v) != "" {
				empty = false
			}
		}
		if empty {
			continue
		}
		filled := rePlaceholder.ReplaceAllStringFunc(line, func(m string) string {
			if v, ok := values[m[1:len(m)-1]]; ok {
				return v
			}
			return m
		})
		for _, part := range strings.Split(filled, "\n") {
			out = append(out, strings.TrimRight(part, " "))
		}
	}
	return strings.Join(out, "\n")
}
