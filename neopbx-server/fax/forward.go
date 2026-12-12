package fax

import (
	"context"
	"fmt"
	"net/http"
	"strings"
	"sync"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/console/brandmail"
	"github.com/neodeskapp/neopbx/neopbx-server/console/i18n"
	"github.com/neodeskapp/neopbx/neopbx-server/console/mail"
)

// Forwarding a fax by mail (POST /api/faxes/{id}/forward): a person who
// reads a fax sends its PDF to addresses they type, as an office forwards
// a fax to a customer or a colleague at home. Any address may get it, but
// few at a time and few in an hour, so the fax server cannot be used to
// spread mail; every forward is in the audit log with its addresses.

// The limits of forwarding.
const (
	// ForwardAddresses is how many addresses one forward goes to.
	ForwardAddresses = 5
	// ForwardLimit forwards per person in ForwardWindow.
	ForwardLimit  = 20
	ForwardWindow = time.Hour
)

var (
	// ErrForwardInvalid answers no address, more than ForwardAddresses
	// or one that is not a plain address.
	ErrForwardInvalid = problem(http.StatusUnprocessableEntity, "fax_forward_invalid")
	// ErrForwardTooLarge answers a fax larger than a fax mail carries.
	ErrForwardTooLarge = problem(http.StatusRequestEntityTooLarge, "fax_forward_too_large")
	// ErrForwardLimited answers a person who forwarded ForwardLimit faxes
	// in the last ForwardWindow.
	ErrForwardLimited = problem(http.StatusTooManyRequests, "fax_forward_limited")
	// ErrMailNotConfigured answers a forward on a server without mail
	// settings.
	ErrMailNotConfigured = problem(http.StatusConflict, "mail_not_configured")
)

// forwardState remembers when each person forwarded, for ForwardLimit.
type forwardState struct {
	mu   sync.Mutex
	sent map[int64][]time.Time
}

// allow counts a forward of an account, or says how long it must wait.
func (fs *forwardState) allow(accountID int64, now time.Time) (bool, time.Duration) {
	fs.mu.Lock()
	defer fs.mu.Unlock()
	if fs.sent == nil {
		fs.sent = map[int64][]time.Time{}
	}
	kept := fs.sent[accountID][:0]
	for _, t := range fs.sent[accountID] {
		if now.Sub(t) < ForwardWindow {
			kept = append(kept, t)
		}
	}
	if len(kept) >= ForwardLimit {
		fs.sent[accountID] = kept
		return false, ForwardWindow - now.Sub(kept[0])
	}
	fs.sent[accountID] = append(kept, now)
	// People who stopped forwarding are forgotten
	for id, list := range fs.sent {
		if len(list) == 0 || now.Sub(list[len(list)-1]) >= ForwardWindow {
			delete(fs.sent, id)
		}
	}
	return true, 0
}

// ForwardInput is a forward of one fax by one person.
type ForwardInput struct {
	Fax       Fax
	AccountID int64
	// By is the person's name, which the mail names as the sender.
	By string
	// To are the addresses as typed.
	To []string
	// Language is the person's, for the mail.
	Language string
}

// ForwardAddressesOf reads the typed addresses: 1 to ForwardAddresses
// plain addresses, the same one once.
func ForwardAddressesOf(to []string) ([]string, error) {
	list, err := checkMail(to)
	if err != nil || len(list) == 0 || len(list) > ForwardAddresses {
		return nil, ErrForwardInvalid
	}
	seen := map[string]bool{}
	out := list[:0]
	for _, a := range list {
		if k := strings.ToLower(a); !seen[k] {
			seen[k] = true
			out = append(out, a)
		}
	}
	return out, nil
}

// Forward mails a fax as PDF to the addresses. A refusal answers before
// anything is counted or sent; wait is set with ErrForwardLimited.
func (s *Service) Forward(ctx context.Context, in ForwardInput) (to []string, wait time.Duration, err error) {
	to, err = ForwardAddressesOf(in.To)
	if err != nil {
		return nil, 0, err
	}
	if !s.ready(ctx) {
		return nil, 0, ErrMailNotConfigured
	}
	pdf, err := s.Document(in.Fax)
	if err != nil {
		return nil, 0, err
	}
	if len(pdf) > maxAttachBytes {
		return nil, 0, ErrForwardTooLarge
	}
	if ok, wait := s.forwards.allow(in.AccountID, s.now()); !ok {
		return nil, wait, ErrForwardLimited
	}
	mails := make([]mail.Mail, 0, len(to))
	for _, a := range to {
		m, err := s.forwardMail(in, pdf, a)
		if err != nil {
			return nil, 0, err
		}
		mails = append(mails, m)
	}
	return to, 0, s.queue(ctx, mails)
}

// forwardMail is the mail of a forwarded fax: who forwarded it, where it
// came from or went to, and the PDF.
func (s *Service) forwardMail(in ForwardInput, pdf []byte, address string) (mail.Mail, error) {
	f := in.Fax
	lang := s.language(in.Language)
	other := f.RemoteNumber
	if other == "" {
		other = s.t(lang, "fax.unknown_number", nil)
	}
	subject := s.t(lang, "server.mail.fax_forwarded.subject_in", i18n.Vars{"from": other})
	if f.Direction == DirectionOut {
		subject = s.t(lang, "server.mail.fax_forwarded.subject_out", i18n.Vars{"to": other})
	}
	c := brandmail.Content{Lang: lang, RTL: rtl(lang), Heading: subject,
		Paragraphs: []string{s.t(lang, "server.mail.fax_forwarded.lead", i18n.Vars{"name": in.By})},
		Facts: []brandmail.Fact{
			{Label: s.t(lang, "server.mail.fact_pages", nil), Value: fmt.Sprint(f.Pages)},
			{Label: s.t(lang, "server.mail.fact_time", nil), Value: s.when(f.FinishedAtOrNow(s.now()))},
		},
		Note:   []string{s.t(lang, "server.mail.fax_received.attached", nil)},
		Footer: []string{s.t(lang, "server.mail.footer_auto", nil)},
	}
	c.Preheader = c.Paragraphs[0]
	text, html, err := brandmail.Render(c)
	if err != nil {
		return mail.Mail{}, err
	}
	return mail.Mail{Kind: "fax_forwarded", To: address, Lang: lang, Subject: subject, Text: text, HTML: html, Attachments: attach(f, pdf)}, nil
}
