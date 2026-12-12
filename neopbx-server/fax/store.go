package fax

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"net/mail"
	"regexp"
	"slices"
	"strconv"
	"strings"
	"time"
	"unicode"

	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/numbering"
)

func init() {
	// A fax box is a destination: DIDs, inbound rules and a trunk's
	// default destination can point at it.
	calling.RegisterDestinationKind(calling.DestinationKind{Name: NumberKind, Department: func(ctx context.Context, q store.Querier, id int64) (int64, error) {
		var dept int64
		err := q.QueryRow(ctx, `SELECT department_id FROM fax_boxes WHERE id = ?`, id).Scan(&dept)
		if isNoRows(err) {
			return 0, calling.ErrDestinationInvalid
		}
		return dept, err
	}, Departments: calling.DepartmentsIn("fax_boxes")})
	// The number space and the destination lists name a box by its name.
	calling.RegisterNumberNames(NumberKind, "fax_boxes")
}

func isNoRows(err error) bool { return errors.Is(err, sql.ErrNoRows) }

func idText(id int64) string { return strconv.FormatInt(id, 10) }

func parseID(s string) (int64, bool) {
	id, err := strconv.ParseInt(s, 10, 64)
	return id, err == nil && id > 0
}

func boolInt(b bool) int {
	if b {
		return 1
	}
	return 0
}

var reStationID = regexp.MustCompile(`^[0-9+ ]{0,20}$`)

// checkText refuses empty or over-long text and control characters.
func checkText(s string, max int, required bool) bool {
	if required && strings.TrimSpace(s) == "" {
		return false
	}
	if len([]rune(s)) > max || s != strings.TrimSpace(s) {
		return false
	}
	for _, r := range s {
		if unicode.IsControl(r) {
			return false
		}
	}
	return true
}

// checkMail reads a list of addresses: each one plain, at most ten.
func checkMail(list []string) ([]string, error) {
	var out []string
	for _, a := range list {
		a = strings.TrimSpace(a)
		if a == "" {
			continue
		}
		p, err := mail.ParseAddress(a)
		if err != nil || p.Address != a {
			return nil, ErrMailInvalid
		}
		out = append(out, a)
	}
	if len(out) > 10 {
		return nil, ErrMailInvalid
	}
	return out, nil
}

// readable is the condition on fax_boxes b for the boxes an account reads
// itself: its own user box, the department boxes of its departments and
// the shared boxes it is a member of.
func readable(accountID int64) (string, []any) {
	return `((b.kind = 'user' AND b.extension_id IN (SELECT id FROM extensions WHERE account_id = ?))
		OR (b.kind = 'department' AND b.department_id IN (SELECT department_id FROM memberships WHERE account_id = ?))
		OR (b.kind = 'shared' AND b.id IN (SELECT box_id FROM fax_box_members WHERE account_id = ?)))`,
		[]any{accountID, accountID, accountID}
}

// Readers are the accounts that read box b themselves: readable, asked
// for every account at once (each of its placeholders is the account).
func Readers(ctx context.Context, q store.Querier, b Box) ([]int64, error) {
	const probe = -1
	cond, args := readable(probe)
	for _, a := range args {
		if a != any(int64(probe)) {
			return nil, fmt.Errorf("fax: readable takes more than the account")
		}
	}
	rows, err := q.Query(ctx, `SELECT a.id FROM accounts a JOIN fax_boxes b ON b.id = ? WHERE `+strings.ReplaceAll(cond, "?", "a.id")+` ORDER BY a.id`, b.ID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []int64
	for rows.Next() {
		var id int64
		if err := rows.Scan(&id); err != nil {
			return nil, err
		}
		out = append(out, id)
	}
	return out, rows.Err()
}

// Granter is what Reaches asks of an account's grants (*access.Grants).
type Granter interface {
	HasIn(permission string, department int64) bool
}

// Reaches reports whether an account's permissions reach box b, besides
// reading it itself (Readers): fax.view or fax.edit in its department.
// The routes that read a box or a fax and the live audience of its
// faxes ask this one rule.
func Reaches(g Granter, b Box) bool {
	return g.HasIn("fax.view", b.DepartmentID) || g.HasIn("fax.edit", b.DepartmentID)
}

// visible is the condition for boxes an account sees: those it reads, and
// those of the departments scope reaches.
func visible(scope access.Scope, accountID int64) (string, []any) {
	sc, sargs := scope.SQL("b.department_id")
	rc, rargs := readable(accountID)
	return "(" + sc + " OR " + rc + ")", append(sargs, rargs...)
}

// Reads reports whether the account reads the box itself.
func Reads(ctx context.Context, q store.Querier, accountID int64, box Box) (bool, error) {
	cond, args := readable(accountID)
	var n int
	err := q.QueryRow(ctx, `SELECT COUNT(*) FROM fax_boxes b WHERE b.id = ? AND `+cond, append([]any{box.ID}, args...)...).Scan(&n)
	return n > 0, err
}

const boxColumns = `b.id, b.department_id, b.name, b.kind, b.extension_id, b.number, b.fax_number, b.station_id, b.header,
	b.mail_to, b.mail_members, b.created_at, b.updated_at,
	(SELECT COUNT(*) FROM faxes f WHERE f.box_id = b.id AND f.direction = 'in' AND f.status = 'received' AND f.read_at IS NULL)`

func scanBox(s interface{ Scan(...any) error }) (Box, error) {
	var b Box
	var ext sql.NullInt64
	var mailTo string
	var members int
	err := s.Scan(&b.ID, &b.DepartmentID, &b.Name, &b.Kind, &ext, &b.Number, &b.FaxNumber, &b.StationID, &b.Header,
		&mailTo, &members, &b.CreatedAt, &b.UpdatedAt, &b.Unread)
	if ext.Valid {
		v := ext.Int64
		b.ExtensionID = &v
	}
	b.MailMembers = members != 0
	b.MailTo = []string{}
	for _, a := range strings.Split(mailTo, ",") {
		if a = strings.TrimSpace(a); a != "" {
			b.MailTo = append(b.MailTo, a)
		}
	}
	b.MemberIDs = []string{}
	return b, err
}

func loadMembers(ctx context.Context, q store.Querier, b *Box) error {
	if b.Kind != KindShared {
		return nil
	}
	rows, err := q.Query(ctx, `SELECT account_id FROM fax_box_members WHERE box_id = ? ORDER BY account_id`, b.ID)
	if err != nil {
		return err
	}
	defer rows.Close()
	for rows.Next() {
		var id int64
		if err := rows.Scan(&id); err != nil {
			return err
		}
		b.MemberIDs = append(b.MemberIDs, idText(id))
	}
	return rows.Err()
}

// BoxFilter narrows a list of boxes.
type BoxFilter struct {
	// Scope is where fax.view reaches; AccountID adds the boxes the
	// account reads itself.
	Scope     access.Scope
	AccountID int64
	// Kind and DepartmentID filter when set.
	Kind         string
	DepartmentID int64
}

// ListBoxes lists the boxes an account sees, by name.
func ListBoxes(ctx context.Context, q store.Querier, f BoxFilter, limit, offset int) ([]Box, int, error) {
	cond, args := visible(f.Scope, f.AccountID)
	if f.Kind != "" {
		cond += ` AND b.kind = ?`
		args = append(args, f.Kind)
	}
	if f.DepartmentID != 0 {
		cond += ` AND b.department_id = ?`
		args = append(args, f.DepartmentID)
	}
	var total int
	if err := q.QueryRow(ctx, `SELECT COUNT(*) FROM fax_boxes b WHERE `+cond, args...).Scan(&total); err != nil {
		return nil, 0, fmt.Errorf("count fax boxes: %w", err)
	}
	rows, err := q.Query(ctx, `SELECT `+boxColumns+` FROM fax_boxes b WHERE `+cond+` ORDER BY b.name, b.id LIMIT ? OFFSET ?`, append(args, limit, offset)...)
	if err != nil {
		return nil, 0, fmt.Errorf("list fax boxes: %w", err)
	}
	out := []Box{}
	for rows.Next() {
		b, err := scanBox(rows)
		if err != nil {
			rows.Close()
			return nil, 0, err
		}
		out = append(out, b)
	}
	rows.Close()
	if err := rows.Err(); err != nil {
		return nil, 0, err
	}
	for i := range out {
		if err := loadMembers(ctx, q, &out[i]); err != nil {
			return nil, 0, err
		}
	}
	return out, total, nil
}

// GetBox reads a box.
func GetBox(ctx context.Context, q store.Querier, id int64) (Box, error) {
	b, err := scanBox(q.QueryRow(ctx, `SELECT `+boxColumns+` FROM fax_boxes b WHERE b.id = ?`, id))
	if isNoRows(err) {
		return b, ErrBoxNotFound
	}
	if err != nil {
		return b, err
	}
	return b, loadMembers(ctx, q, &b)
}

// checkBox checks a box before it is written.
func checkBox(ctx context.Context, q store.Querier, b *Box) error {
	if !checkText(b.Name, 80, true) || !checkText(b.Header, 50, false) {
		return ErrBoxInvalid
	}
	for _, r := range b.Header {
		if r < 0x20 || r > 0x7e {
			return ErrBoxInvalid
		}
	}
	if !reStationID.MatchString(b.StationID) {
		return ErrStationIDInvalid
	}
	if b.FaxNumber != "" && !numbering.ValidE164(b.FaxNumber) {
		return ErrNumberInvalid
	}
	list, err := checkMail(b.MailTo)
	if err != nil {
		return err
	}
	b.MailTo = list
	if _, found, err := access.GetDepartment(ctx, q, b.DepartmentID); err != nil {
		return err
	} else if !found {
		return calling.ErrDepartmentInvalid
	}
	switch b.Kind {
	case KindUser:
		if b.ExtensionID == nil {
			return ErrExtensionInvalid
		}
		x, err := calling.GetExtension(ctx, q, *b.ExtensionID)
		if errors.Is(err, calling.ErrExtensionNotFound) || (err == nil && x.DepartmentID != b.DepartmentID) {
			return ErrExtensionInvalid
		}
		if err != nil {
			return err
		}
	case KindDepartment, KindShared:
		b.ExtensionID = nil
	default:
		return ErrKindInvalid
	}
	if b.Kind != KindShared {
		b.MemberIDs = nil
	}
	if len(b.MemberIDs) > 200 {
		return ErrMembersInvalid
	}
	// In multi-company mode the members are of the box's own company.
	multi, err := access.MultiCompany(ctx, q)
	if err != nil {
		return err
	}
	for _, m := range b.MemberIDs {
		id, ok := parseID(m)
		if !ok {
			return ErrMembersInvalid
		}
		var n int
		query, args := `SELECT COUNT(*) FROM accounts WHERE id = ?`, []any{id}
		if multi {
			query, args = `SELECT COUNT(*) FROM memberships WHERE account_id = ? AND department_id = ?`, []any{id, b.DepartmentID}
		}
		if err := q.QueryRow(ctx, query, args...).Scan(&n); err != nil {
			return err
		}
		if n == 0 {
			return ErrMembersInvalid
		}
	}
	if b.Number != "" {
		if err := calling.CheckInternalNumber(ctx, q, b.Number, b.DepartmentID); err != nil {
			return err
		}
	}
	return nil
}

func writeMembers(ctx context.Context, tx *store.Tx, b Box) error {
	if _, err := tx.Exec(ctx, `DELETE FROM fax_box_members WHERE box_id = ?`, b.ID); err != nil {
		return err
	}
	seen := map[string]bool{}
	for _, m := range b.MemberIDs {
		if seen[m] {
			continue
		}
		seen[m] = true
		id, _ := parseID(m)
		if _, err := tx.Exec(ctx, `INSERT INTO fax_box_members (box_id, account_id) VALUES (?, ?)`, b.ID, id); err != nil {
			return err
		}
	}
	return nil
}

func extensionValue(id *int64) any {
	if id == nil {
		return nil
	}
	return *id
}

// CreateBox adds a box and reserves its internal number.
func CreateBox(ctx context.Context, tx *store.Tx, b Box, now time.Time) (int64, error) {
	if err := checkBox(ctx, tx, &b); err != nil {
		return 0, err
	}
	id, err := tx.Insert(ctx, `INSERT INTO fax_boxes (department_id, name, kind, extension_id, number, fax_number, station_id, header,
		mail_to, mail_members, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
		b.DepartmentID, b.Name, b.Kind, extensionValue(b.ExtensionID), b.Number, b.FaxNumber, b.StationID, b.Header,
		strings.Join(b.MailTo, ","), boolInt(b.MailMembers), store.TimeValue(now), store.TimeValue(now))
	if err != nil {
		return 0, err
	}
	b.ID = id
	if b.Number != "" {
		if err := calling.Reserve(ctx, tx, b.Number, NumberKind, id, b.DepartmentID, func() time.Time { return now }); err != nil {
			return 0, err
		}
	}
	return id, writeMembers(ctx, tx, b)
}

// UpdateBox writes a changed box and moves its internal number.
func UpdateBox(ctx context.Context, tx *store.Tx, b Box, now time.Time) error {
	old, err := GetBox(ctx, tx, b.ID)
	if err != nil {
		return err
	}
	if err := checkBox(ctx, tx, &b); err != nil {
		return err
	}
	switch {
	case b.Number == "" && old.Number != "":
		err = calling.Release(ctx, tx, NumberKind, b.ID)
	case b.Number != "" && old.Number == "":
		err = calling.Reserve(ctx, tx, b.Number, NumberKind, b.ID, b.DepartmentID, func() time.Time { return now })
	case b.Number != "":
		err = calling.Move(ctx, tx, NumberKind, b.ID, b.Number, b.DepartmentID)
	}
	if err != nil {
		return err
	}
	if _, err := tx.Exec(ctx, `UPDATE fax_boxes SET department_id = ?, name = ?, kind = ?, extension_id = ?, number = ?, fax_number = ?,
		station_id = ?, header = ?, mail_to = ?, mail_members = ?, updated_at = ? WHERE id = ?`,
		b.DepartmentID, b.Name, b.Kind, extensionValue(b.ExtensionID), b.Number, b.FaxNumber, b.StationID, b.Header,
		strings.Join(b.MailTo, ","), boolInt(b.MailMembers), store.TimeValue(now), b.ID); err != nil {
		return err
	}
	if b.DepartmentID != old.DepartmentID {
		// The box's faxes follow it, so the department scope stays right.
		if _, err := tx.Exec(ctx, `UPDATE faxes SET department_id = ? WHERE box_id = ?`, b.DepartmentID, b.ID); err != nil {
			return err
		}
	}
	return writeMembers(ctx, tx, b)
}

// DeleteBox removes a box with its faxes, frees its number and lets go of
// every reference to it. It returns the folders of the faxes, which the
// caller removes after the commit.
func DeleteBox(ctx context.Context, tx *store.Tx, id int64) ([]string, calling.Released, error) {
	rel, err := calling.ReleaseDestination(ctx, tx, calling.Destination{Kind: NumberKind, ID: idText(id)})
	if err != nil {
		return nil, rel, err
	}
	var queued int
	if err := tx.QueryRow(ctx, `SELECT COUNT(*) FROM faxes WHERE box_id = ? AND status IN ('sending', 'receiving')`, id).Scan(&queued); err != nil {
		return nil, rel, err
	}
	if queued > 0 {
		return nil, rel, ErrBoxInUse
	}
	files, err := folders(ctx, tx, `SELECT file FROM faxes WHERE box_id = ?`, id)
	if err != nil {
		return nil, rel, err
	}
	if err := calling.Release(ctx, tx, NumberKind, id); err != nil {
		return nil, rel, err
	}
	if _, err := tx.Exec(ctx, `DELETE FROM faxes WHERE box_id = ?`, id); err != nil {
		return nil, rel, err
	}
	res, err := tx.Exec(ctx, `DELETE FROM fax_boxes WHERE id = ?`, id)
	if err != nil {
		return nil, rel, err
	}
	if n, _ := res.RowsAffected(); n == 0 {
		return nil, rel, ErrBoxNotFound
	}
	return files, rel, nil
}

func folders(ctx context.Context, q store.Querier, query string, args ...any) ([]string, error) {
	rows, err := q.Query(ctx, query, args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	var out []string
	for rows.Next() {
		var f string
		if err := rows.Scan(&f); err != nil {
			return nil, err
		}
		if f != "" {
			out = append(out, f)
		}
	}
	return out, rows.Err()
}

const faxColumns = `f.id, f.box_id, b.name, f.department_id, f.direction, f.status, f.remote_number, f.remote_name, f.remote_station_id,
	f.subject, f.pages, f.pages_done, f.rate_bps, f.ecm, f.t38, f.error, f.detail, f.call_id, f.file, f.file_bytes, f.cover, f.attempts,
	f.max_attempts, f.next_attempt_at, f.sent_by, f.read_at, f.created_at, f.started_at, f.finished_at`

func scanFax(s interface{ Scan(...any) error }) (Fax, error) {
	var f Fax
	var ecm, t38, cover int
	var sentBy sql.NullInt64
	err := s.Scan(&f.ID, &f.BoxID, &f.BoxName, &f.DepartmentID, &f.Direction, &f.Status, &f.RemoteNumber, &f.RemoteName,
		&f.RemoteStationID, &f.Subject, &f.Pages, &f.PagesDone, &f.RateBPS, &ecm, &t38, &f.Error, &f.Detail, &f.CallID, &f.file,
		&f.FileBytes, &cover, &f.Attempts, &f.MaxAttempts, &f.NextAttemptAt, &sentBy, &f.ReadAt, &f.CreatedAt,
		&f.StartedAt, &f.FinishedAt)
	f.ECM, f.T38, f.Cover = ecm != 0, t38 != 0, cover != 0
	f.HasDocument = f.file != "" && f.FileBytes > 0
	if sentBy.Valid {
		v := sentBy.Int64
		f.SentBy = &v
	}
	return f, err
}

// FaxFilter narrows a list of faxes.
type FaxFilter struct {
	Scope     access.Scope
	AccountID int64
	BoxID     int64
	Direction string
	Status    string
	Unread    bool
}

// ListFaxes lists the faxes of the boxes an account sees, newest first.
func ListFaxes(ctx context.Context, q store.Querier, f FaxFilter, limit, offset int) ([]Fax, int, error) {
	cond, args := visible(f.Scope, f.AccountID)
	if f.BoxID != 0 {
		cond += ` AND f.box_id = ?`
		args = append(args, f.BoxID)
	}
	if f.Direction != "" {
		cond += ` AND f.direction = ?`
		args = append(args, f.Direction)
	}
	if f.Status != "" {
		cond += ` AND f.status = ?`
		args = append(args, f.Status)
	}
	if f.Unread {
		cond += ` AND f.direction = 'in' AND f.status = 'received' AND f.read_at IS NULL`
	}
	from := ` FROM faxes f JOIN fax_boxes b ON b.id = f.box_id WHERE `
	var total int
	if err := q.QueryRow(ctx, `SELECT COUNT(*)`+from+cond, args...).Scan(&total); err != nil {
		return nil, 0, fmt.Errorf("count faxes: %w", err)
	}
	rows, err := q.Query(ctx, `SELECT `+faxColumns+from+cond+` ORDER BY f.created_at DESC, f.id DESC LIMIT ? OFFSET ?`, append(args, limit, offset)...)
	if err != nil {
		return nil, 0, fmt.Errorf("list faxes: %w", err)
	}
	defer rows.Close()
	out := []Fax{}
	for rows.Next() {
		x, err := scanFax(rows)
		if err != nil {
			return nil, 0, err
		}
		out = append(out, x)
	}
	return out, total, rows.Err()
}

// GetFax reads a fax.
func GetFax(ctx context.Context, q store.Querier, id int64) (Fax, error) {
	f, err := scanFax(q.QueryRow(ctx, `SELECT `+faxColumns+` FROM faxes f JOIN fax_boxes b ON b.id = f.box_id WHERE f.id = ?`, id))
	if isNoRows(err) {
		return f, ErrFaxNotFound
	}
	return f, err
}

func timeOrNil(t time.Time) any {
	if t.IsZero() {
		return nil
	}
	return store.TimeValue(t)
}

// insertFax writes a new fax.
func insertFax(ctx context.Context, q store.Querier, f Fax) (int64, error) {
	return q.Insert(ctx, `INSERT INTO faxes (box_id, department_id, direction, status, remote_number, remote_name, subject, call_id, file,
		file_bytes, pages, pages_done, cover, attempts, max_attempts, next_attempt_at, sent_by, created_at, started_at)
		VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
		f.BoxID, f.DepartmentID, f.Direction, f.Status, f.RemoteNumber, f.RemoteName, f.Subject, f.CallID, f.file, f.FileBytes,
		f.Pages, f.PagesDone, boolInt(f.Cover), f.Attempts, f.MaxAttempts, timeOrNil(f.NextAttemptAt.Time), extensionValue(f.SentBy),
		store.TimeValue(f.CreatedAt.Time), timeOrNil(f.StartedAt.Time))
}

// MarkRead marks a received fax as opened.
func MarkRead(ctx context.Context, q store.Querier, id int64, now time.Time) error {
	_, err := q.Exec(ctx, `UPDATE faxes SET read_at = ? WHERE id = ? AND read_at IS NULL`, store.TimeValue(now), id)
	return err
}

// MarkUnread makes a received fax unread again.
func MarkUnread(ctx context.Context, q store.Querier, id int64) error {
	_, err := q.Exec(ctx, `UPDATE faxes SET read_at = NULL WHERE id = ? AND direction = 'in'`, id)
	return err
}

// DeleteFax removes a fax that is not being sent or received and returns
// its folder.
func DeleteFax(ctx context.Context, tx *store.Tx, id int64) (string, error) {
	f, err := GetFax(ctx, tx, id)
	if err != nil {
		return "", err
	}
	if f.Status == StatusSending || f.Status == StatusReceiving {
		return "", ErrBoxInUse
	}
	if _, err := tx.Exec(ctx, `DELETE FROM faxes WHERE id = ?`, id); err != nil {
		return "", err
	}
	return f.file, nil
}

const detectionColumns = `x.did_id, d.number, d.department_id, x.box_id, b.name, x.updated_at`

// ListDetection lists the DIDs that listen for fax machines, of the
// departments scope reaches.
func ListDetection(ctx context.Context, q store.Querier, scope access.Scope, limit, offset int) ([]Detection, int, error) {
	cond, args := scope.SQL("d.department_id")
	from := ` FROM fax_detection x JOIN dids d ON d.id = x.did_id JOIN fax_boxes b ON b.id = x.box_id WHERE `
	var total int
	if err := q.QueryRow(ctx, `SELECT COUNT(*)`+from+cond, args...).Scan(&total); err != nil {
		return nil, 0, err
	}
	rows, err := q.Query(ctx, `SELECT `+detectionColumns+from+cond+` ORDER BY d.number LIMIT ? OFFSET ?`, append(args, limit, offset)...)
	if err != nil {
		return nil, 0, err
	}
	defer rows.Close()
	out := []Detection{}
	for rows.Next() {
		var x Detection
		if err := rows.Scan(&x.DIDID, &x.DIDNumber, &x.DepartmentID, &x.BoxID, &x.BoxName, &x.UpdatedAt); err != nil {
			return nil, 0, err
		}
		out = append(out, x)
	}
	if err := rows.Err(); err != nil {
		return nil, 0, err
	}
	rows.Close()
	for i := range out {
		if err := fillNumberCalls(ctx, q, &out[i]); err != nil {
			return nil, 0, err
		}
	}
	return out, total, nil
}

// GetDetection reads the detection of a DID; found is false when it has
// none.
func GetDetection(ctx context.Context, q store.Querier, didID int64) (Detection, bool, error) {
	var x Detection
	err := q.QueryRow(ctx, `SELECT `+detectionColumns+` FROM fax_detection x JOIN dids d ON d.id = x.did_id JOIN fax_boxes b ON b.id = x.box_id WHERE x.did_id = ?`, didID).
		Scan(&x.DIDID, &x.DIDNumber, &x.DepartmentID, &x.BoxID, &x.BoxName, &x.UpdatedAt)
	if isNoRows(err) {
		return x, false, nil
	}
	if err != nil {
		return x, false, err
	}
	return x, true, fillNumberCalls(ctx, q, &x)
}

// lastCallsQuery reads a line's last inbound calls along the index
// calls_trunk (migration 0062), so a line with few calls does not walk the
// whole call history.
const lastCallsQuery = `SELECT did FROM calls WHERE direction = 'inbound' AND trunk_id = ? ORDER BY started_at DESC, id DESC LIMIT ?`

// lastCalls reads the called numbers of a trunk's last inbound calls and
// the numbers entered for the trunk.
func lastCalls(ctx context.Context, q store.Querier, trunkID int64) (called []string, entered map[string]bool, err error) {
	rows, err := q.Query(ctx, lastCallsQuery,
		strconv.FormatInt(trunkID, 10), LastCallsLimit)
	if err != nil {
		return nil, nil, err
	}
	for rows.Next() {
		var did string
		if err := rows.Scan(&did); err != nil {
			rows.Close()
			return nil, nil, err
		}
		called = append(called, did)
	}
	rows.Close()
	if err := rows.Err(); err != nil {
		return nil, nil, err
	}
	entered = map[string]bool{}
	drows, err := q.Query(ctx, `SELECT number FROM dids WHERE trunk_id = ?`, trunkID)
	if err != nil {
		return nil, nil, err
	}
	for drows.Next() {
		var n string
		if err := drows.Scan(&n); err != nil {
			drows.Close()
			return nil, nil, err
		}
		entered[n] = true
	}
	drows.Close()
	return called, entered, drows.Err()
}

func fillNumberCalls(ctx context.Context, q store.Querier, x *Detection) error {
	var trunk int64
	if err := q.QueryRow(ctx, `SELECT trunk_id FROM dids WHERE id = ?`, x.DIDID).Scan(&trunk); err != nil {
		return err
	}
	called, entered, err := lastCalls(ctx, q, trunk)
	if err != nil {
		return err
	}
	x.LastCalls = LastCalls{Count: len(called)}
	for _, n := range called {
		switch {
		case n == x.DIDNumber:
			x.Matched++
		case !entered[n]:
			x.Unmatched++
		}
	}
	return nil
}

func fillLineCalls(ctx context.Context, q store.Querier, x *LineDetection) error {
	called, entered, err := lastCalls(ctx, q, x.TrunkID)
	if err != nil {
		return err
	}
	x.LastCalls = LastCalls{Count: len(called)}
	for _, n := range called {
		if entered[n] {
			x.Matched++
		} else {
			x.Unmatched++
		}
	}
	return nil
}

// SetDetection makes a DID listen for fax machines and send them to box.
// In multi-company mode the box must be of the DID's department.
func SetDetection(ctx context.Context, tx *store.Tx, did calling.DID, box Box, now time.Time) error {
	multi, err := access.MultiCompany(ctx, tx)
	if err != nil {
		return err
	}
	if multi && box.DepartmentID != did.DepartmentID {
		return calling.ErrDestinationInvalid
	}
	_, err = tx.Exec(ctx, `INSERT INTO fax_detection (did_id, box_id, updated_at) VALUES (?, ?, ?)
		ON CONFLICT (did_id) DO UPDATE SET box_id = excluded.box_id, updated_at = excluded.updated_at`,
		did.ID, box.ID, store.TimeValue(now))
	return err
}

// DeleteDetection stops a DID listening; false when it did not.
func DeleteDetection(ctx context.Context, tx *store.Tx, didID int64) (bool, error) {
	res, err := tx.Exec(ctx, `DELETE FROM fax_detection WHERE did_id = ?`, didID)
	if err != nil {
		return false, err
	}
	n, _ := res.RowsAffected()
	return n > 0, nil
}

// LineCovered reports whether scope reaches every department that may use
// trunk t: a trunk carries the calls of all of them, so its fax detection
// is seen and changed only where all of them are reached. A trunk without
// a department (open to every department in single-company mode, to none
// in multi-company mode) needs a scope of all.
func LineCovered(scope access.Scope, t calling.Trunk) bool {
	if scope.All {
		return true
	}
	if len(t.Departments) == 0 {
		return false
	}
	for _, d := range t.Departments {
		if !scope.Contains(d.DepartmentID) {
			return false
		}
	}
	return true
}

const lineDetectionColumns = `x.trunk_id, t.name, b.department_id, x.box_id, b.name, x.updated_at`

const lineDetectionFrom = ` FROM fax_line_detection x JOIN trunks t ON t.id = x.trunk_id JOIN fax_boxes b ON b.id = x.box_id`

func scanLineDetection(row interface{ Scan(...any) error }) (LineDetection, error) {
	var x LineDetection
	err := row.Scan(&x.TrunkID, &x.TrunkName, &x.DepartmentID, &x.BoxID, &x.BoxName, &x.UpdatedAt)
	return x, err
}

// ListLineDetection lists the trunks that listen for fax machines on calls
// that match no DID, of those whose departments scope all reaches
// (LineCovered).
func ListLineDetection(ctx context.Context, q store.Querier, scope access.Scope, limit, offset int) ([]LineDetection, int, error) {
	rows, err := q.Query(ctx, `SELECT `+lineDetectionColumns+lineDetectionFrom+` ORDER BY lower(t.name), t.id`)
	if err != nil {
		return nil, 0, err
	}
	var all []LineDetection
	for rows.Next() {
		x, err := scanLineDetection(rows)
		if err != nil {
			rows.Close()
			return nil, 0, err
		}
		all = append(all, x)
	}
	rows.Close()
	if err := rows.Err(); err != nil {
		return nil, 0, err
	}
	out := []LineDetection{}
	total := 0
	for _, x := range all {
		if !scope.All {
			t, err := calling.GetTrunk(ctx, q, x.TrunkID)
			if err != nil {
				return nil, 0, err
			}
			if !LineCovered(scope, t) {
				continue
			}
		}
		if total >= offset && len(out) < limit {
			if err := fillLineCalls(ctx, q, &x); err != nil {
				return nil, 0, err
			}
			out = append(out, x)
		}
		total++
	}
	return out, total, nil
}

// GetLineDetection reads the detection of a trunk; found is false when it
// has none.
func GetLineDetection(ctx context.Context, q store.Querier, trunkID int64) (LineDetection, bool, error) {
	x, err := scanLineDetection(q.QueryRow(ctx, `SELECT `+lineDetectionColumns+lineDetectionFrom+` WHERE x.trunk_id = ?`, trunkID))
	if isNoRows(err) {
		return x, false, nil
	}
	if err != nil {
		return x, false, err
	}
	return x, true, fillLineCalls(ctx, q, &x)
}

// SetLineDetection makes a trunk listen for fax machines on its calls that
// match no DID and send them to box. In multi-company mode the box must be
// of a department the trunk is assigned to; the engine checks that again
// on every call (lineMayUse).
func SetLineDetection(ctx context.Context, tx *store.Tx, t calling.Trunk, box Box, now time.Time) error {
	multi, err := access.MultiCompany(ctx, tx)
	if err != nil {
		return err
	}
	if multi && !slices.ContainsFunc(t.Departments, func(d calling.TrunkDepartment) bool { return d.DepartmentID == box.DepartmentID }) {
		return calling.ErrDestinationInvalid
	}
	_, err = tx.Exec(ctx, `INSERT INTO fax_line_detection (trunk_id, box_id, updated_at) VALUES (?, ?, ?)
		ON CONFLICT (trunk_id) DO UPDATE SET box_id = excluded.box_id, updated_at = excluded.updated_at`,
		t.ID, box.ID, store.TimeValue(now))
	return err
}

// DeleteLineDetection stops a trunk listening; false when it did not.
func DeleteLineDetection(ctx context.Context, tx *store.Tx, trunkID int64) (bool, error) {
	res, err := tx.Exec(ctx, `DELETE FROM fax_line_detection WHERE trunk_id = ?`, trunkID)
	if err != nil {
		return false, err
	}
	n, _ := res.RowsAffected()
	return n > 0, nil
}
