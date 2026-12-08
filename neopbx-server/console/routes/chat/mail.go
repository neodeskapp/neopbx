package chat

import (
	"context"
	"crypto/subtle"
	"net/http"
	netmail "net/mail"
	"strconv"
	"strings"

	"github.com/neodeskapp/neopbx/neopbx-server/chat"
	"github.com/neodeskapp/neopbx/neopbx-server/console/authn"
	"github.com/neodeskapp/neopbx/neopbx-server/console/brandmail"
	"github.com/neodeskapp/neopbx/neopbx-server/console/i18n"
	"github.com/neodeskapp/neopbx/neopbx-server/console/kit"
	pbxmail "github.com/neodeskapp/neopbx/neopbx-server/console/mail"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

func validAddress(s string) bool {
	a, err := netmail.ParseAddress(s)
	return err == nil && a.Address == s && len(s) <= 254
}

func equalToken(a, b string) bool {
	return b != "" && len(a) == len(b) && subtle.ConstantTimeCompare([]byte(a), []byte(b)) == 1
}

func rtl(code string) bool {
	for _, l := range i18n.Languages {
		if l.Code == code {
			return l.RTL
		}
	}
	return false
}

// MaxTranscriptLines is the most lines a transcript mail shows in its
// HTML part; the text part holds every line.
const MaxTranscriptLines = 400

// mailTranscript queues the conversation's transcript to an address, in
// the language of the request.
func (h *handlers) mailTranscript(r *http.Request, v chat.Viewer, id int64, to string) error {
	ctx := r.Context()
	t, err := h.s.Transcript(ctx, v, id)
	if err != nil {
		return err
	}
	text := t.Text(h.labels(r))
	lang := kit.Lang(r)
	vars := kit.Vars{"title": t.Conversation.Title, "name": v.Name}
	subject := kit.T(r, "server.chat.transcript.subject", vars)
	lines := strings.Split(strings.TrimRight(text, "\n"), "\n")
	if len(lines) > MaxTranscriptLines {
		lines = append(lines[:MaxTranscriptLines], kit.T(r, "server.chat.transcript.cut", nil))
	}
	c := brandmail.Content{Lang: lang, RTL: rtl(lang), Heading: subject, Preheader: kit.T(r, "server.chat.transcript.lead", vars),
		Paragraphs: append([]string{kit.T(r, "server.chat.transcript.lead", vars)}, lines...),
		Footer:     []string{kit.T(r, "server.chat.transcript.footer", nil)}}
	_, html, err := brandmail.Render(c)
	if err != nil {
		return err
	}
	err = h.d.Store.InTx(ctx, func(tx *store.Tx) error {
		return h.d.Mail.Enqueue(ctx, tx, pbxmail.Mail{Kind: "chat_transcript", AccountID: v.AccountID, To: to, Lang: lang,
			Subject: subject, Text: kit.T(r, "server.chat.transcript.lead", vars) + "\n\n" + text, HTML: html})
	})
	if err != nil {
		return err
	}
	h.d.Mail.Wake()
	return h.s.AuditExport(ctx, authn.Actor(r), t.Conversation, "mailed", chat.FormatText, to)
}

// digestMailer queues the chat's digest mails in each account's language.
type digestMailer struct{ d *kit.Deps }

func (m *digestMailer) Ready(ctx context.Context, q store.Querier) bool {
	if m.d.Mail == nil {
		return false
	}
	_, ready, err := m.d.Mail.Ready(ctx, q)
	return err == nil && ready
}

func (m *digestMailer) Wake() {
	if m.d.Mail != nil {
		m.d.Mail.Wake()
	}
}

func (m *digestMailer) QueueDigest(ctx context.Context, tx *store.Tx, a chat.DigestAccount, items []chat.DigestItem) error {
	lang := a.Language
	if lang == "" || m.d.I18n == nil || !m.d.I18n.Has(lang) {
		lang = m.d.DefaultLanguage()
	}
	t := func(key string, vars i18n.Vars) string { return m.d.I18n.T(lang, key, vars) }
	total := 0
	var facts []brandmail.Fact
	for _, it := range items {
		total += it.Unread
		facts = append(facts, brandmail.Fact{Label: it.Title, Value: m.d.I18n.Plural(lang, "server.chat.digest.item", int64(it.Unread),
			i18n.Vars{"count": strconv.Itoa(it.Unread), "name": it.LastAuthor})})
	}
	subject := m.d.I18n.Plural(lang, "server.chat.digest.subject", int64(total), i18n.Vars{"count": strconv.Itoa(total)})
	c := brandmail.Content{Lang: lang, RTL: rtl(lang), Heading: subject, Preheader: t("server.chat.digest.lead", nil),
		Greeting: t("server.mail.greeting", i18n.Vars{"name": a.Name}), Paragraphs: []string{t("server.chat.digest.lead", nil)},
		Facts: facts, Note: []string{t("server.chat.digest.why", nil)}}
	if m.d.Config != nil && m.d.Config.PublicURL != "" {
		c.Button, c.URL, c.LinkHint = t("server.chat.digest.open", nil), strings.TrimRight(m.d.Config.PublicURL, "/")+"/phone/chat", t("server.mail.link_hint", nil)
	}
	text, html, err := brandmail.Render(c)
	if err != nil {
		return err
	}
	return m.d.Mail.Enqueue(ctx, tx, pbxmail.Mail{Kind: "chat_digest", AccountID: a.ID, To: a.Email, Lang: lang, Subject: subject, Text: text, HTML: html})
}
