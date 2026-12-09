package callflows

import (
	"context"
	"database/sql"
	"errors"
	"strings"

	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/mail"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/lookup"
)

// MailQueue is the Mailer of the server: it puts a flow's mail into the
// mail queue (package mail), which sends it with the mail settings.
type MailQueue struct {
	Service *mail.Service
	DB      *store.DB
}

// ErrNoMail says the server has no mail settings, so a flow's mail cannot
// go out.
var ErrNoMail = errors.New("the server has no mail settings")

// MailKind is the kind of a flow's mails in the mail queue.
const MailKind = "call_flow"

// Send queues one mail.
func (m MailQueue) Send(ctx context.Context, to, subject, body string) error {
	if m.Service == nil {
		return ErrNoMail
	}
	if _, ok, err := m.Service.Ready(ctx, m.DB); err != nil {
		return err
	} else if !ok {
		return ErrNoMail
	}
	err := m.DB.InTx(ctx, func(tx *store.Tx) error {
		return m.Service.Enqueue(ctx, tx, mail.Mail{Kind: MailKind, To: to, Subject: subject, Text: body})
	})
	if err != nil {
		return err
	}
	m.Service.Wake()
	return nil
}

// PhonebookLookup is the lookup provider "phonebook": it finds a number in
// the company phonebook, of the flow's department in multi-company mode
// and of every department otherwise. The number must be in E.164, as the
// engine keeps callers' numbers.
type PhonebookLookup struct {
	DB *store.DB
}

// Lookup finds the oldest entry with the number.
func (p PhonebookLookup) Lookup(ctx context.Context, departmentID int64, number string) (LookupResult, bool, error) {
	if !strings.HasPrefix(number, "+") {
		return LookupResult{}, false, nil
	}
	multi, err := access.MultiCompany(ctx, p.DB)
	if err != nil {
		return LookupResult{}, false, err
	}
	query := `SELECT p.first_name, p.last_name, p.company FROM phonebook_numbers n JOIN phonebook_entries p ON p.id = n.entry_id
		WHERE n.number = ? AND p.scope = 'company'`
	args := []any{number}
	if multi {
		query += ` AND p.department_id = ?`
		args = append(args, departmentID)
	}
	var first, last, company string
	err = p.DB.QueryRow(ctx, query+` ORDER BY p.id LIMIT 1`, args...).Scan(&first, &last, &company)
	if errors.Is(err, sql.ErrNoRows) {
		return LookupResult{}, false, nil
	}
	if err != nil {
		return LookupResult{}, false, err
	}
	name := strings.TrimSpace(first + " " + last)
	if name == "" {
		name = company
	}
	return LookupResult{Name: name, Company: company}, true, nil
}

// ProvidersName is the lookup provider of a flow that asks the server's
// lookup providers (docs/lookup.md) of the flow's department, such as
// NeoDesk and the REST template, the first in their order that knows the
// number winning. Each provider keeps its own address guard and cache.
const ProvidersName = "providers"

// LookupProviders answers the lookup step from the lookup part.
type LookupProviders struct {
	Service *lookup.Service
}

// Lookup asks the providers of the department for a number in E.164.
func (p LookupProviders) Lookup(ctx context.Context, departmentID int64, number string) (LookupResult, bool, error) {
	if p.Service == nil || !strings.HasPrefix(number, "+") {
		return LookupResult{}, false, nil
	}
	c, err := p.Service.Providers(ctx, []int64{departmentID}, number)
	if err != nil || c == nil {
		return LookupResult{}, false, err
	}
	return LookupResult{Name: c.Name, Company: c.Company}, true, nil
}
