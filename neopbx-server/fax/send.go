package fax

import (
	"bytes"
	"context"
	"errors"
	"os"
	"path/filepath"
	"strings"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/auditlog"
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/engine"
	"github.com/neodeskapp/neopbx/neopbx-server/fax/document"
	"github.com/neodeskapp/neopbx/neopbx-server/logging"
)

// SendInput is a fax someone sends from a box.
type SendInput struct {
	Box Box
	// AccountID is the sender: their extension's rights and the box's
	// caller ID apply.
	AccountID int64
	// Language is the sender's, for the cover page.
	Language string
	// Number is the recipient as typed: an outside number, or the internal
	// number of a fax box.
	Number        string
	RecipientName string
	Subject       string
	Note          string
	// Cover puts a cover page first.
	Cover bool
	// Upload is the document: a PDF or an image. A fax with a cover page
	// may go without one.
	Upload []byte
	// Uploads are several documents in order, in place of Upload (a mail
	// with several attachments). The size and page limits apply to all
	// of them together.
	Uploads [][]byte
	// routeChecked says the number's routing was checked already (mail
	// to fax, which answers each refusal in its own words).
	routeChecked bool
}

// normalDial keeps what can be dialled of a typed number: digits, a
// leading plus, * and #.
func normalDial(s string) string {
	var b strings.Builder
	for i, r := range strings.TrimSpace(s) {
		switch {
		case r >= '0' && r <= '9', r == '*', r == '#':
			b.WriteRune(r)
		case r == '+' && i == 0:
			b.WriteRune(r)
		case r == ' ', r == '-', r == '(', r == ')', r == '/', r == '.':
		default:
			return ""
		}
	}
	return b.String()
}

// senderExtension is the extension of an account.
func senderExtension(ctx context.Context, q store.Querier, accountID int64) (calling.Extension, error) {
	var id int64
	err := q.QueryRow(ctx, `SELECT id FROM extensions WHERE account_id = ? ORDER BY id LIMIT 1`, accountID).Scan(&id)
	if isNoRows(err) {
		return calling.Extension{}, ErrNoExtension
	}
	if err != nil {
		return calling.Extension{}, err
	}
	return calling.GetExtension(ctx, q, id)
}

// pagesOf turns an upload and the cover into pages.
func (s *Service) pagesOf(ctx context.Context, in SendInput, set Settings, ext calling.Extension, number string) ([]*document.Page, error) {
	var pages []*document.Page
	uploads := in.Uploads
	if len(uploads) == 0 && len(in.Upload) > 0 {
		uploads = [][]byte{in.Upload}
	}
	total := 0
	for _, u := range uploads {
		total += len(u)
	}
	if total > set.MaxUploadBytes {
		return nil, ErrUploadTooLarge
	}
	if len(uploads) > 0 {
		// Converting is the costly part: only a few run at once (#490).
		release, err := s.convertTurn(ctx)
		if err != nil {
			return nil, err
		}
		defer release()
	}
	for _, u := range uploads {
		room := set.MaxPages - len(pages)
		if room <= 0 {
			return nil, ErrUploadTooManyPage
		}
		got, err := document.FromUpload(ctx, u, document.UploadOptions{
			MaxBytes: set.MaxUploadBytes, MaxPages: room, YRes: set.YRes(), Rasterizer: s.o.Rasterizer,
		})
		switch {
		case errors.Is(err, document.ErrTooLarge):
			return nil, ErrUploadTooManyPage
		case errors.Is(err, document.ErrUnsupported):
			return nil, ErrUploadUnsupported
		case errors.Is(err, document.ErrNoRasterizer):
			return nil, ErrPDFUnsupported
		case errors.Is(err, document.ErrCorrupt):
			return nil, ErrUploadCorrupt
		case err != nil:
			return nil, err
		}
		pages = append(pages, got...)
	}
	if in.Cover {
		id, err := sendIdentity(ctx, s.o.DB, in.Box, in.AccountID)
		if err != nil {
			return nil, err
		}
		company, err := companyName(ctx, s.o.DB, in.Box.DepartmentID)
		if err != nil {
			return nil, err
		}
		text := s.coverText(set.CoverTemplate, in.Language, CoverFields{
			ToName: in.RecipientName, ToNumber: number, FromName: ext.Name, FromExtension: ext.Number,
			FromFax: id.CallerID, Company: company,
			Date: s.now().In(s.o.Zone).Format("2006-01-02 15:04"), Subject: in.Subject, Note: in.Note, Pages: len(pages) + 1,
		})
		cover, err := document.Cover(text, set.YRes())
		if err != nil {
			return nil, err
		}
		pages = append([]*document.Page{cover}, pages...)
	}
	if len(pages) == 0 {
		return nil, ErrUploadMissing
	}
	return pages, nil
}

func pdfOf(pages []*document.Page, title string) ([]byte, error) {
	var b bytes.Buffer
	w := document.NewPDF(&b)
	for _, p := range pages {
		if err := w.AddPage(p); err != nil {
			return nil, err
		}
	}
	if err := w.Close(title, time.Time{}); err != nil {
		return nil, err
	}
	return b.Bytes(), nil
}

// internalBox finds the fax box an internal number belongs to.
func internalBox(ctx context.Context, q store.Querier, number string) (Box, bool, error) {
	b, internal, _, err := internalNumber(ctx, q, number)
	return b, internal, err
}

// internalNumber finds the fax box an internal number belongs to, and the
// department of any internal number: one of an extension, a group or a
// queue answers ErrRecipientInternal with its department.
func internalNumber(ctx context.Context, q store.Querier, number string) (Box, bool, int64, error) {
	var kind string
	var owner, department int64
	err := q.QueryRow(ctx, `SELECT kind, owner_id, department_id FROM numbers WHERE number = ?`, number).Scan(&kind, &owner, &department)
	if isNoRows(err) {
		return Box{}, false, 0, nil
	}
	if err != nil {
		return Box{}, false, 0, err
	}
	if kind != NumberKind {
		return Box{}, false, department, ErrRecipientInternal
	}
	b, err := GetBox(ctx, q, owner)
	return b, err == nil, department, err
}

// prepared is a fax to send after its checks: the number to dial, the
// box it goes to when the number is one of this server's, and the pages.
type prepared struct {
	set      Settings
	number   string
	internal bool
	target   Box
	pages    []*document.Page
}

// prepare checks a fax to send and makes its pages; Submit and Preview
// share it, so a preview refuses what sending would.
func (s *Service) prepare(ctx context.Context, in SendInput) (prepared, error) {
	set, err := LoadSettings(ctx, s.o.DB)
	if err != nil {
		return prepared{}, err
	}
	number := normalDial(in.Number)
	if len(number) < 2 || len(number) > 32 || !checkText(in.RecipientName, 80, false) || !checkText(in.Subject, 120, false) || len(in.Note) > 2000 {
		return prepared{}, ErrRecipientInvalid
	}
	plan, err := calling.Plan(ctx, s.o.DB)
	if err != nil {
		return prepared{}, err
	}
	if _, emergency := plan.Emergency(number); emergency {
		return prepared{}, ErrRecipientEmergency
	}
	if _, help := plan.HelpLine(number); help {
		// A fax keeps its recipient's number; a help line's is kept
		// nowhere (decision P86).
		return prepared{}, ErrRecipientHelpLine
	}
	target, internal, department, err := internalNumber(ctx, s.o.DB, number)
	if err != nil && !errors.Is(err, ErrRecipientInternal) {
		return prepared{}, err
	}
	if internal && target.ID == in.Box.ID {
		return prepared{}, ErrRecipientOwnBox
	}
	// In multi-company mode another company's numbers are numbers this one
	// does not know (#493): its boxes, and its extensions, groups and
	// queues, which would otherwise answer differently.
	if internal {
		department = target.DepartmentID
	}
	if (internal || err != nil) && department != in.Box.DepartmentID {
		multi, err := access.MultiCompany(ctx, s.o.DB)
		if err != nil {
			return prepared{}, err
		}
		if multi {
			return prepared{}, ErrRecipientInvalid
		}
	}
	if err != nil {
		return prepared{}, err
	}
	ext, err := senderExtension(ctx, s.o.DB, in.AccountID)
	// A person without an extension reads their box but sends from none
	// (decision P108); a box of the server is reached without one.
	if err != nil && (!internal || in.Box.Kind == KindUser) {
		return prepared{}, err
	}
	if !internal && !in.routeChecked {
		if err := s.checkRoute(ctx, ext, number); err != nil {
			return prepared{}, err
		}
	}
	pages, err := s.pagesOf(ctx, in, set, ext, number)
	if err != nil {
		return prepared{}, err
	}
	return prepared{set: set, number: number, internal: internal, target: target, pages: pages}, nil
}

// Submit turns an upload into a fax and queues it, or hands it straight to
// a fax box of this server when the number is one's. audit writes the
// entry of the person's action in the same transaction; it gets the fax.
// The pages are made before anything is written, so a refused upload
// leaves nothing behind.
func (s *Service) Submit(ctx context.Context, in SendInput, audit func(tx *store.Tx, f Fax) error) (Fax, error) {
	p, err := s.prepare(ctx, in)
	if err != nil {
		return Fax{}, err
	}
	set, number, internal, target, pages := p.set, p.number, p.internal, p.target, p.pages
	pdf, err := pdfOf(pages, in.Subject)
	if err != nil {
		return Fax{}, err
	}
	files := map[string][]byte{pdfName: pdf}
	if !internal {
		tif, err := document.WriteTIFF(pages)
		if err != nil {
			return Fax{}, err
		}
		files[tifName] = tif
	}
	token := newToken()
	if err := s.writeFiles(token, files); err != nil {
		return Fax{}, err
	}
	now := s.now()
	account := in.AccountID
	f := Fax{BoxID: in.Box.ID, BoxName: in.Box.Name, DepartmentID: in.Box.DepartmentID, Direction: DirectionOut, Status: StatusQueued,
		RemoteNumber: number, RemoteName: in.RecipientName, Subject: in.Subject, Pages: len(pages), Cover: in.Cover,
		MaxAttempts: set.Attempts, NextAttemptAt: httpx.TimeOf(now), SentBy: &account, CreatedAt: httpx.TimeOf(now),
		FileBytes: int64(len(pdf)), file: token}
	var delivered Fax
	err = s.o.DB.InTx(ctx, func(tx *store.Tx) error {
		if internal {
			f.Status, f.Attempts, f.MaxAttempts, f.NextAttemptAt, f.StartedAt = StatusSent, 1, 1, httpx.Time{}, httpx.TimeOf(now)
		}
		id, err := insertFax(ctx, tx, f)
		if err != nil {
			return err
		}
		f.ID = id
		if internal {
			if _, err := tx.Exec(ctx, `UPDATE faxes SET finished_at = ? WHERE id = ?`, store.TimeValue(now), id); err != nil {
				return err
			}
			delivered, err = s.deliverInternal(ctx, tx, f, in.Box, target, pdf, now)
			if err != nil {
				return err
			}
		}
		return audit(tx, f)
	})
	if err != nil {
		_ = s.removeFolder(token)
		if delivered.file != "" {
			_ = s.removeFolder(delivered.file)
		}
		return Fax{}, err
	}
	if internal {
		if err := s.mailReceived(ctx, delivered, pdf); err != nil {
			logging.Logf("fax", "WARN: fax %d: mail: %v", delivered.ID, err)
		}
		s.publish("fax.received", delivered)
	}
	s.publish("fax."+f.Status, f)
	s.Wake()
	return GetFax(ctx, s.o.DB, f.ID)
}

// deliverInternal puts a copy of a fax into another box of this server, as
// received from the sending box.
func (s *Service) deliverInternal(ctx context.Context, tx *store.Tx, f Fax, from, to Box, pdf []byte, now time.Time) (Fax, error) {
	token := newToken()
	if err := s.writeFiles(token, map[string][]byte{pdfName: pdf}); err != nil {
		return Fax{}, err
	}
	remote := from.FaxNumber
	if remote == "" {
		remote = from.Number
	}
	in := Fax{BoxID: to.ID, BoxName: to.Name, DepartmentID: to.DepartmentID, Direction: DirectionIn, Status: StatusReceived,
		RemoteNumber: remote, RemoteName: from.Name, Subject: f.Subject, Pages: f.Pages, MaxAttempts: 1, CreatedAt: httpx.TimeOf(now),
		StartedAt: httpx.TimeOf(now), FileBytes: int64(len(pdf)), file: token}
	id, err := insertFax(ctx, tx, in)
	if err != nil {
		return in, err
	}
	in.ID = id
	if _, err := tx.Exec(ctx, `UPDATE faxes SET finished_at = ? WHERE id = ?`, store.TimeValue(now), id); err != nil {
		return in, err
	}
	err = auditlog.Write(ctx, tx, systemActor, auditlog.Entry{Action: "fax.received", TargetType: "fax", TargetID: idText(id),
		DepartmentID: to.DepartmentID, Details: map[string]any{"box": to.Name, "pages": in.Pages, "from": remote, "internal": true}})
	return in, err
}

// dispatch starts the faxes that are due, as many as may run at once.
func (s *Service) dispatch(ctx context.Context) error {
	sb := s.sender.Load()
	if sb == nil {
		return nil
	}
	var running int
	if err := s.o.DB.QueryRow(ctx, `SELECT COUNT(*) FROM faxes WHERE status = 'sending'`).Scan(&running); err != nil {
		return err
	}
	room := s.o.Concurrent - running
	if room <= 0 {
		return nil
	}
	now := s.now()
	rows, err := s.o.DB.Query(ctx, `SELECT id FROM faxes WHERE direction = 'out' AND status = 'queued'
		AND (next_attempt_at IS NULL OR next_attempt_at <= ?) ORDER BY next_attempt_at, id LIMIT ?`, store.TimeValue(now), room)
	if err != nil {
		return err
	}
	var due []int64
	for rows.Next() {
		var id int64
		if err := rows.Scan(&id); err != nil {
			rows.Close()
			return err
		}
		due = append(due, id)
	}
	rows.Close()
	for _, id := range due {
		res, err := s.o.DB.Exec(ctx, `UPDATE faxes SET status = 'sending', attempts = attempts + 1, started_at = ? WHERE id = ? AND status = 'queued'`,
			store.TimeValue(now), id)
		if err != nil {
			return err
		}
		if n, _ := res.RowsAffected(); n == 0 {
			continue
		}
		s.start(ctx, sb.s, id)
	}
	return nil
}

// start hands one fax to the engine.
func (s *Service) start(ctx context.Context, sender Sender, id int64) {
	// A code retryable does not take is the fax's last try.
	fail := func(code string) {
		s.enqueue(job{kind: jobSent, faxID: id, result: engine.FaxResult{Status: "FAILED", Error: strings.ToUpper(code), Outcome: engine.Outcome(code)}})
	}
	f, err := GetFax(ctx, s.o.DB, id)
	if err != nil {
		logging.Logf("fax", "ERROR: fax %d: %v", id, err)
		return
	}
	b, err := GetBox(ctx, s.o.DB, f.BoxID)
	if err != nil || f.SentBy == nil {
		fail("no_extension")
		return
	}
	// The sender may have been disabled, or lost the box, since the fax
	// was queued (#492).
	may, err := MaySendFrom(ctx, s.o.DB, *f.SentBy, b)
	if err != nil {
		logging.Logf("fax", "WARN: fax %d: %v", id, err)
		fail("unavailable")
		return
	}
	if !may {
		fail("sender_left")
		return
	}
	ext, err := senderExtension(ctx, s.o.DB, *f.SentBy)
	if err != nil {
		fail("no_extension")
		return
	}
	who, err := sendIdentity(ctx, s.o.DB, b, *f.SentBy)
	if err != nil {
		logging.Logf("fax", "WARN: fax %d: %v", id, err)
		fail("unavailable")
		return
	}
	settings := s.engineSettings(s.Settings(), b)
	settings.StationID, settings.Header = who.StationID, who.Header
	dir := s.folder(f.file)
	req := engine.FaxSendRequest{
		ExtensionID: idText(ext.ID), Number: f.RemoteNumber, CallerID: who.CallerID, File: filepath.Join(dir, tifName),
		Settings: settings,
		Done:     func(r engine.FaxResult) { s.enqueue(job{kind: jobSent, faxID: id, result: r}) },
	}
	callID, err := sender.SendFax(ctx, req)
	var refused *engine.FaxRefusedError
	switch {
	case errors.Is(err, engine.ErrFaxEmergency), errors.Is(err, engine.ErrFaxInternal):
		fail("recipient_invalid")
	case errors.As(err, &refused):
		fail(string(refused.Kind))
	case err != nil:
		logging.Logf("fax", "WARN: fax %d: %v", id, err)
		fail("unavailable")
	default:
		if _, err := s.o.DB.Exec(ctx, `UPDATE faxes SET call_id = ? WHERE id = ? AND call_id = ''`, callID, id); err != nil {
			logging.Logf("fax", "WARN: fax %d: %v", id, err)
		}
	}
}

// MaySendFrom reports whether an account may still send from a box: it
// is active, and it reads the box itself or, for a department or shared
// box, holds fax.send with fax.view or fax.edit in the box's department.
// A person's own box is sent from by that person only (decision P107). A
// fax in the queue goes out only while this holds for its sender.
func MaySendFrom(ctx context.Context, q store.Querier, accountID int64, b Box) (bool, error) {
	var n int
	if err := q.QueryRow(ctx, `SELECT COUNT(*) FROM accounts WHERE id = ? AND status = 'active'`, accountID).Scan(&n); err != nil || n == 0 {
		return false, err
	}
	reads, err := Reads(ctx, q, accountID, b)
	if err != nil || reads {
		return reads, err
	}
	g, err := access.Load(ctx, q, accountID)
	if errors.Is(err, access.ErrNoAccount) {
		return false, nil
	}
	if err != nil {
		return false, err
	}
	return b.Kind != KindUser && g.HasIn("fax.send", b.DepartmentID) && (g.HasIn("fax.view", b.DepartmentID) || g.HasIn("fax.edit", b.DepartmentID)), nil
}

// retryable reports whether a fax that failed this way may go again.
func retryable(code string) bool {
	switch code {
	case "busy", "no_answer", "unavailable", "trunks_failed", "fax_failed", "hung_up", "timeout", "failed":
		return true
	}
	return false
}

// sent records the result of a fax out: sent, queued again for the next
// try, or failed.
func (s *Service) sent(ctx context.Context, j job) error {
	f, err := GetFax(ctx, s.o.DB, j.faxID)
	if err != nil {
		return err
	}
	if f.Status != StatusSending {
		return nil
	}
	r := j.result
	now := s.now()
	code := errorCode(r)
	status := StatusSent
	next := time.Time{}
	switch {
	case r.Success:
	case retryable(code) && f.Attempts < f.MaxAttempts:
		status = StatusQueued
		next = now.Add(time.Duration(s.Settings().RetryMinutes) * time.Minute)
	default:
		status = StatusFailed
	}
	detail := r.Error
	if r.Success {
		detail = ""
	}
	pages := f.Pages
	if r.Success && r.Pages > 0 {
		pages = r.Pages
	}
	callID := f.CallID
	if r.CallID != "" {
		callID = r.CallID
	}
	err = s.o.DB.InTx(ctx, func(tx *store.Tx) error {
		finished := any(nil)
		if status != StatusQueued {
			finished = store.TimeValue(now)
		}
		if _, err := tx.Exec(ctx, `UPDATE faxes SET status = ?, pages = ?, rate_bps = ?, ecm = ?, t38 = ?, remote_station_id = ?, error = ?,
			detail = ?, call_id = ?, next_attempt_at = ?, finished_at = ? WHERE id = ?`,
			status, pages, r.RateBPS, boolInt(r.ECM), boolInt(r.T38), r.RemoteStationID, code, detail, callID, timeOrNil(next), finished, f.ID); err != nil {
			return err
		}
		details := map[string]any{"box": f.BoxName, "to": f.RemoteNumber, "pages": pages, "attempt": f.Attempts, "error": code}
		switch status {
		case StatusSent:
			return auditlog.Write(ctx, tx, systemActor, auditlog.Entry{Action: "fax.sent", TargetType: "fax", TargetID: idText(f.ID), DepartmentID: f.DepartmentID, Details: details})
		case StatusQueued:
			return auditlog.Write(ctx, tx, systemActor, auditlog.Entry{Action: "fax.retry_scheduled", TargetType: "fax", TargetID: idText(f.ID), DepartmentID: f.DepartmentID, Details: details})
		default:
			return auditlog.Write(ctx, tx, systemActor, auditlog.Entry{Action: "fax.send_failed", TargetType: "fax", TargetID: idText(f.ID), DepartmentID: f.DepartmentID, Details: details})
		}
	})
	if err != nil {
		return err
	}
	if status == StatusSent {
		// The PDF stays; what Asterisk sent is no longer needed.
		if dir := s.folder(f.file); dir != "" {
			_ = os.Remove(filepath.Join(dir, tifName))
		}
	}
	f, err = GetFax(ctx, s.o.DB, f.ID)
	if err != nil {
		return err
	}
	s.publish("fax."+status, f)
	if status != StatusQueued {
		if err := s.mailReport(ctx, f); err != nil {
			logging.Logf("fax", "WARN: fax %d: report: %v", f.ID, err)
		}
	} else {
		s.Wake()
	}
	return nil
}

// Cancel stops a fax that waits to be sent. audit writes the person's
// entry in the same transaction.
func (s *Service) Cancel(ctx context.Context, f Fax, audit func(tx *store.Tx) error) (Fax, error) {
	err := s.o.DB.InTx(ctx, func(tx *store.Tx) error {
		res, err := tx.Exec(ctx, `UPDATE faxes SET status = 'cancelled', next_attempt_at = NULL, finished_at = ? WHERE id = ? AND status = 'queued'`,
			store.TimeValue(s.now()), f.ID)
		if err != nil {
			return err
		}
		if n, _ := res.RowsAffected(); n == 0 {
			return ErrNotCancellable
		}
		return audit(tx)
	})
	if err != nil {
		return Fax{}, err
	}
	f, err = GetFax(ctx, s.o.DB, f.ID)
	if err == nil {
		s.publish("fax.cancelled", f)
	}
	return f, err
}

// Retry queues a fax that failed or was cancelled again, with a fresh set
// of tries, while its pages are still there.
func (s *Service) Retry(ctx context.Context, f Fax, audit func(tx *store.Tx) error) (Fax, error) {
	if f.Direction != DirectionOut || (f.Status != StatusFailed && f.Status != StatusCancelled) {
		return Fax{}, ErrNotRetryable
	}
	dir := s.folder(f.file)
	if dir == "" {
		return Fax{}, ErrNotRetryable
	}
	if _, err := os.Stat(filepath.Join(dir, tifName)); err != nil {
		return Fax{}, ErrNotRetryable
	}
	now := s.now()
	err := s.o.DB.InTx(ctx, func(tx *store.Tx) error {
		res, err := tx.Exec(ctx, `UPDATE faxes SET status = 'queued', max_attempts = attempts + ?, next_attempt_at = ?, finished_at = NULL,
			error = '', detail = '' WHERE id = ? AND status IN ('failed', 'cancelled')`, s.Settings().Attempts, store.TimeValue(now), f.ID)
		if err != nil {
			return err
		}
		if n, _ := res.RowsAffected(); n == 0 {
			return ErrNotRetryable
		}
		return audit(tx)
	})
	if err != nil {
		return Fax{}, err
	}
	s.Wake()
	f, err = GetFax(ctx, s.o.DB, f.ID)
	if err == nil {
		s.publish("fax.queued", f)
	}
	return f, err
}

// Delete removes faxes and their files. audit writes the person's entry
// for each in the same transaction.
func (s *Service) Delete(ctx context.Context, faxes []Fax, audit func(tx *store.Tx, f Fax) error) error {
	var tokens []string
	err := s.o.DB.InTx(ctx, func(tx *store.Tx) error {
		tokens = nil
		for _, f := range faxes {
			token, err := DeleteFax(ctx, tx, f.ID)
			if err != nil {
				return err
			}
			tokens = append(tokens, token)
			if err := audit(tx, f); err != nil {
				return err
			}
		}
		return nil
	})
	if err != nil {
		return err
	}
	for _, t := range tokens {
		if err := s.removeFolder(t); err != nil {
			logging.Logf("fax", "WARN: %v", err)
		}
	}
	for _, f := range faxes {
		s.Notify(ctx, "deleted", f)
	}
	return nil
}

// RemoveFolders removes the files of faxes a box took with it.
func (s *Service) RemoveFolders(tokens []string) {
	for _, t := range tokens {
		if err := s.removeFolder(t); err != nil {
			logging.Logf("fax", "WARN: %v", err)
		}
	}
}
