package callflows

import (
	"bytes"
	"context"
	"database/sql"
	"encoding/json"
	"errors"
	"fmt"
	"regexp"
	"strconv"
	"strings"
	"sync"
	"time"
	"unicode"
	"unicode/utf8"

	"github.com/neodeskapp/neopbx/neopbx-server/auth"
	"github.com/neodeskapp/neopbx/neopbx-server/calling"
	"github.com/neodeskapp/neopbx/neopbx-server/console/access"
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

func init() {
	calling.RegisterDestinationKind(calling.DestinationKind{Name: Kind,
		Department: func(ctx context.Context, q store.Querier, id int64) (int64, error) {
			f, err := Get(ctx, q, id)
			if errors.Is(err, ErrNotFound) {
				return 0, calling.ErrDestinationInvalid
			}
			return f.DepartmentID, err
		}})
	// The number space names a call flow's number by the flow.
	calling.RegisterNumberNames(Kind, "call_flows")
}

// Flow is a row of call_flows: the flow's number and name, and which
// version is published.
type Flow struct {
	ID           int64  `json:"id,string"`
	Number       string `json:"number"`
	DepartmentID int64  `json:"department_id,string"`
	Name         string `json:"name"`
	Description  string `json:"description"`
	// PublishedVersion is the version calls run; 0 while none is
	// published, and calls to the number then hear that the service is
	// not available.
	PublishedVersion int `json:"published_version"`
	// DraftChanged is true while the draft differs from the published
	// version.
	DraftChanged   bool       `json:"draft_changed"`
	DraftUpdatedAt httpx.Time `json:"draft_updated_at"`
	DraftUpdatedBy string     `json:"draft_updated_by"`
	CreatedAt      httpx.Time `json:"created_at"`
	UpdatedAt      httpx.Time `json:"updated_at"`
}

// Version is a published version of a flow.
type Version struct {
	Version     int        `json:"version"`
	Note        string     `json:"note"`
	PublishedAt httpx.Time `json:"published_at"`
	PublishedBy string     `json:"published_by"`
}

// SealPurpose is the purpose of the key the flows' secrets are sealed
// with.
const SealPurpose = "neopbx call flow secrets"

// MaxSecrets is how many secrets one flow may keep.
const MaxSecrets = 20

var reSecretName = regexp.MustCompile(`^[a-z][a-z0-9_]{0,39}$`)

// Store reads and writes call flows. Writes take the route's transaction;
// after the commit the route calls calling.Store.Changed, which empties
// the programs the engine keeps (Invalidate).
type Store struct {
	db     *store.DB
	sealer *auth.Sealer
	now    func() time.Time

	mu    sync.Mutex
	cache map[int64]*Running
	dirty bool
}

// Running is what the engine runs for a flow: its published version,
// compiled, and the flow's secrets in the clear.
type Running struct {
	Flow    Flow
	Program *Program
	Secrets map[string]string
}

// New returns the store of call flows. serverSecret seals their secrets.
func New(db *store.DB, serverSecret string) (*Store, error) {
	sealer, err := auth.NewSealerFor(serverSecret, SealPurpose)
	if err != nil {
		return nil, err
	}
	return &Store{db: db, sealer: sealer, now: time.Now, dirty: true}, nil
}

// DB is the database.
func (s *Store) DB() *store.DB { return s.db }

// Invalidate makes the engine's next question read the tables again.
func (s *Store) Invalidate() {
	s.mu.Lock()
	s.dirty = true
	s.mu.Unlock()
}

// Running returns a flow's published version for the engine, compiled,
// from memory. ErrNotPublished when the flow has none.
func (s *Store) Running(ctx context.Context, id int64) (*Running, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.dirty || s.cache == nil {
		ctx, cancel := context.WithTimeout(ctx, 5*time.Second)
		defer cancel()
		cache, err := s.load(ctx)
		if err != nil {
			return nil, err
		}
		s.cache, s.dirty = cache, false
	}
	r, ok := s.cache[id]
	if !ok {
		return nil, ErrNotFound
	}
	if r.Program == nil {
		return r, ErrNotPublished
	}
	return r, nil
}

func (s *Store) load(ctx context.Context) (map[int64]*Running, error) {
	flows, _, err := List(ctx, s.db, access.Scope{All: true}, 1000000, 0)
	if err != nil {
		return nil, err
	}
	out := make(map[int64]*Running, len(flows))
	for _, f := range flows {
		r := &Running{Flow: f, Secrets: map[string]string{}}
		out[f.ID] = r
		if f.PublishedVersion == 0 {
			continue
		}
		doc, _, err := GetVersion(ctx, s.db, f.ID, f.PublishedVersion)
		if err != nil {
			return nil, err
		}
		secrets, err := s.secretValues(ctx, s.db, f.ID)
		if err != nil {
			return nil, err
		}
		names := make([]string, 0, len(secrets))
		for n := range secrets {
			names = append(names, n)
		}
		prog, _ := Check(doc, Env{Secrets: names, Providers: []string{"phonebook"}, TextToSpeech: true, SpeechToText: true})
		r.Program, r.Secrets = prog, secrets
	}
	return out, nil
}

const columns = `f.id, f.number, f.department_id, f.name, f.description, f.published_version, f.draft_changed,
	f.draft_updated_at, f.draft_updated_by, f.created_at, f.updated_at`

func scan(row interface{ Scan(...any) error }) (Flow, error) {
	var f Flow
	var changed int
	err := row.Scan(&f.ID, &f.Number, &f.DepartmentID, &f.Name, &f.Description, &f.PublishedVersion, &changed,
		&f.DraftUpdatedAt, &f.DraftUpdatedBy, &f.CreatedAt, &f.UpdatedAt)
	f.DraftChanged = changed == 1
	return f, err
}

// List lists the flows in scope by number, with the total. search, when
// not empty, keeps those whose number or name holds it.
func List(ctx context.Context, q store.Querier, scope access.Scope, limit, offset int, search ...string) ([]Flow, int, error) {
	cond, args := scope.SQL("f.department_id")
	if len(search) > 0 && strings.TrimSpace(search[0]) != "" {
		like := "%" + strings.NewReplacer(`\`, `\\`, "%", `\%`, "_", `\_`).Replace(strings.ToLower(strings.TrimSpace(search[0]))) + "%"
		cond += ` AND (LOWER(f.name) LIKE ? ESCAPE '\' OR f.number LIKE ? ESCAPE '\')`
		args = append(args, like, like)
	}
	var total int
	if err := q.QueryRow(ctx, `SELECT COUNT(*) FROM call_flows f WHERE `+cond, args...).Scan(&total); err != nil {
		return nil, 0, fmt.Errorf("count call flows: %w", err)
	}
	rows, err := q.Query(ctx, `SELECT `+columns+` FROM call_flows f WHERE `+cond+
		` ORDER BY length(f.number), f.number LIMIT ? OFFSET ?`, append(args, limit, offset)...)
	if err != nil {
		return nil, 0, fmt.Errorf("list call flows: %w", err)
	}
	defer rows.Close()
	out := []Flow{}
	for rows.Next() {
		f, err := scan(rows)
		if err != nil {
			return nil, 0, err
		}
		out = append(out, f)
	}
	return out, total, rows.Err()
}

// Get reads one flow.
func Get(ctx context.Context, q store.Querier, id int64) (Flow, error) {
	f, err := scan(q.QueryRow(ctx, `SELECT `+columns+` FROM call_flows f WHERE f.id = ?`, id))
	if errors.Is(err, sql.ErrNoRows) {
		return f, ErrNotFound
	}
	return f, err
}

// Draft reads a flow's draft.
func Draft(ctx context.Context, q store.Querier, id int64) (Document, error) {
	var raw string
	err := q.QueryRow(ctx, `SELECT draft FROM call_flows WHERE id = ?`, id).Scan(&raw)
	if errors.Is(err, sql.ErrNoRows) {
		return Document{}, ErrNotFound
	}
	if err != nil {
		return Document{}, err
	}
	return readStored(raw)
}

// readStored reads a document the server wrote. It was checked against
// the format when it was saved, so it reads without the strict rules.
func readStored(raw string) (Document, error) {
	var d Document
	if err := json.Unmarshal([]byte(raw), &d); err != nil {
		return d, fmt.Errorf("call flow document: %w", err)
	}
	d.normalize()
	return d, nil
}

// Versions lists a flow's published versions, newest first.
func Versions(ctx context.Context, q store.Querier, id int64, limit, offset int) ([]Version, int, error) {
	var total int
	if err := q.QueryRow(ctx, `SELECT COUNT(*) FROM call_flow_versions WHERE flow_id = ?`, id).Scan(&total); err != nil {
		return nil, 0, err
	}
	rows, err := q.Query(ctx, `SELECT version, note, published_at, published_by FROM call_flow_versions WHERE flow_id = ?
		ORDER BY version DESC LIMIT ? OFFSET ?`, id, limit, offset)
	if err != nil {
		return nil, 0, err
	}
	defer rows.Close()
	out := []Version{}
	for rows.Next() {
		var v Version
		if err := rows.Scan(&v.Version, &v.Note, &v.PublishedAt, &v.PublishedBy); err != nil {
			return nil, 0, err
		}
		out = append(out, v)
	}
	return out, total, rows.Err()
}

// GetVersion reads one published version with its document.
func GetVersion(ctx context.Context, q store.Querier, id int64, version int) (Document, Version, error) {
	var raw string
	v := Version{Version: version}
	err := q.QueryRow(ctx, `SELECT document, note, published_at, published_by FROM call_flow_versions WHERE flow_id = ? AND version = ?`,
		id, version).Scan(&raw, &v.Note, &v.PublishedAt, &v.PublishedBy)
	if errors.Is(err, sql.ErrNoRows) {
		return Document{}, v, ErrVersionNotFound
	}
	if err != nil {
		return Document{}, v, err
	}
	d, err := readStored(raw)
	return d, v, err
}

// ErrNameInvalid and the other checks of a flow's fields come from core
// calling, so they read the same as for every other numbered thing.

func checkFlow(ctx context.Context, q store.Querier, f *Flow) error {
	f.Name = strings.TrimSpace(f.Name)
	if f.Name == "" || utf8.RuneCountInString(f.Name) > 80 || strings.ContainsAny(f.Name, "\"<>\\;") ||
		strings.IndexFunc(f.Name, unicode.IsControl) >= 0 {
		return calling.ErrNameInvalid
	}
	f.Description = strings.TrimSpace(f.Description)
	if utf8.RuneCountInString(f.Description) > 500 || strings.IndexFunc(f.Description, func(r rune) bool {
		return unicode.IsControl(r) && r != '\n'
	}) >= 0 {
		return ErrDescriptionInvalid
	}
	if _, ok, err := access.GetDepartment(ctx, q, f.DepartmentID); err != nil {
		return err
	} else if !ok {
		return calling.ErrDepartmentInvalid
	}
	return calling.CheckInternalNumber(ctx, q, f.Number, f.DepartmentID)
}

// ErrDescriptionInvalid refuses a description that is too long or holds
// control characters.
var ErrDescriptionInvalid = &Problem{Status: 400, Code: "call_flow_description_invalid"}

func init() { Refusals = append(Refusals, ErrDescriptionInvalid) }

// Create adds a flow with a draft and reserves its number.
func (s *Store) Create(ctx context.Context, tx *store.Tx, f Flow, draft Document, by string) (int64, error) {
	if err := checkFlow(ctx, tx, &f); err != nil {
		return 0, err
	}
	if _, taken, err := calling.Lookup(ctx, tx, f.Number); err != nil {
		return 0, err
	} else if taken {
		return 0, calling.ErrNumberTaken
	}
	now := store.TimeValue(s.now())
	id, err := tx.Insert(ctx, `INSERT INTO call_flows (number, department_id, name, description, draft, published_version,
		draft_changed, draft_updated_at, draft_updated_by, created_at, updated_at) VALUES (?, ?, ?, ?, ?, 0, 1, ?, ?, ?, ?)`,
		f.Number, f.DepartmentID, f.Name, f.Description, string(draft.JSON()), now, by, now, now)
	if err != nil {
		return 0, err
	}
	if err := calling.Reserve(ctx, tx, f.Number, Kind, id, f.DepartmentID, s.now); err != nil {
		return 0, err
	}
	return id, nil
}

// Update saves a flow's number, name, description and department, and
// moves its number.
func (s *Store) Update(ctx context.Context, tx *store.Tx, f Flow) error {
	if _, err := Get(ctx, tx, f.ID); err != nil {
		return err
	}
	if err := checkFlow(ctx, tx, &f); err != nil {
		return err
	}
	if err := calling.Move(ctx, tx, Kind, f.ID, f.Number, f.DepartmentID); err != nil {
		return err
	}
	_, err := tx.Exec(ctx, `UPDATE call_flows SET number = ?, department_id = ?, name = ?, description = ?, updated_at = ? WHERE id = ?`,
		f.Number, f.DepartmentID, f.Name, f.Description, store.TimeValue(s.now()), f.ID)
	return err
}

// SaveDraft replaces a flow's draft. A draft with problems is saved too;
// only publishing needs a clean one.
func (s *Store) SaveDraft(ctx context.Context, tx *store.Tx, id int64, d Document, by string) error {
	f, err := Get(ctx, tx, id)
	if err != nil {
		return err
	}
	raw := d.JSON()
	changed, err := s.differs(ctx, tx, f, raw)
	if err != nil {
		return err
	}
	now := store.TimeValue(s.now())
	_, err = tx.Exec(ctx, `UPDATE call_flows SET draft = ?, draft_changed = ?, draft_updated_at = ?, draft_updated_by = ?, updated_at = ?
		WHERE id = ?`, string(raw), boolInt(changed), now, by, now, id)
	return err
}

// differs reports whether a draft differs from the published version.
func (s *Store) differs(ctx context.Context, q store.Querier, f Flow, draft []byte) (bool, error) {
	if f.PublishedVersion == 0 {
		return true, nil
	}
	var raw string
	if err := q.QueryRow(ctx, `SELECT document FROM call_flow_versions WHERE flow_id = ? AND version = ?`, f.ID,
		f.PublishedVersion).Scan(&raw); err != nil {
		return false, err
	}
	return !bytes.Equal([]byte(raw), draft), nil
}

func boolInt(b bool) int {
	if b {
		return 1
	}
	return 0
}

// Publish makes a document the flow's next version, which calls run from
// the commit on. The caller checked it.
func (s *Store) Publish(ctx context.Context, tx *store.Tx, id int64, d Document, note, by string) (int, error) {
	f, err := Get(ctx, tx, id)
	if err != nil {
		return 0, err
	}
	var last int
	if err := tx.QueryRow(ctx, `SELECT COALESCE(MAX(version), 0) FROM call_flow_versions WHERE flow_id = ?`, id).Scan(&last); err != nil {
		return 0, err
	}
	version := last + 1
	now := store.TimeValue(s.now())
	raw := d.JSON()
	if _, err := tx.Insert(ctx, `INSERT INTO call_flow_versions (flow_id, version, document, note, published_at, published_by)
		VALUES (?, ?, ?, ?, ?, ?)`, id, version, string(raw), strings.TrimSpace(note), now, by); err != nil {
		return 0, err
	}
	var draft string
	if err := tx.QueryRow(ctx, `SELECT draft FROM call_flows WHERE id = ?`, id).Scan(&draft); err != nil {
		return 0, err
	}
	_, err = tx.Exec(ctx, `UPDATE call_flows SET published_version = ?, draft_changed = ?, updated_at = ? WHERE id = ?`,
		version, boolInt(!bytes.Equal([]byte(draft), raw)), now, f.ID)
	return version, err
}

// LoadVersion puts a published version into the draft, for editing it
// again.
func (s *Store) LoadVersion(ctx context.Context, tx *store.Tx, id int64, version int, by string) error {
	d, _, err := GetVersion(ctx, tx, id, version)
	if err != nil {
		return err
	}
	return s.SaveDraft(ctx, tx, id, d, by)
}

// Delete removes a flow with its versions and secrets, frees its number,
// and lets go of what sent calls to it.
func (s *Store) Delete(ctx context.Context, tx *store.Tx, id int64) error {
	for _, q := range []string{`DELETE FROM call_flow_secrets WHERE flow_id = ?`, `DELETE FROM call_flow_versions WHERE flow_id = ?`} {
		if _, err := tx.Exec(ctx, q, id); err != nil {
			return err
		}
	}
	res, err := tx.Exec(ctx, `DELETE FROM call_flows WHERE id = ?`, id)
	if err != nil {
		return err
	}
	if n, _ := res.RowsAffected(); n == 0 {
		return ErrNotFound
	}
	if _, err := calling.ReleaseDestination(ctx, tx, calling.Destination{Kind: Kind, ID: strconv.FormatInt(id, 10)}); err != nil {
		return err
	}
	return calling.Release(ctx, tx, Kind, id)
}

// SecretNames lists the names of a flow's secrets, sorted. Their values
// never leave the server except in the requests the flow sends.
func SecretNames(ctx context.Context, q store.Querier, id int64) ([]string, error) {
	rows, err := q.Query(ctx, `SELECT name FROM call_flow_secrets WHERE flow_id = ? ORDER BY name`, id)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := []string{}
	for rows.Next() {
		var n string
		if err := rows.Scan(&n); err != nil {
			return nil, err
		}
		out = append(out, n)
	}
	return out, rows.Err()
}

func (s *Store) secretValues(ctx context.Context, q store.Querier, id int64) (map[string]string, error) {
	rows, err := q.Query(ctx, `SELECT name, value FROM call_flow_secrets WHERE flow_id = ?`, id)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := map[string]string{}
	for rows.Next() {
		var n, sealed string
		if err := rows.Scan(&n, &sealed); err != nil {
			return nil, err
		}
		plain, err := s.sealer.Open(sealed)
		if err != nil {
			return nil, fmt.Errorf("call flow %d secret %s: %w", id, n, err)
		}
		out[n] = plain
	}
	return out, rows.Err()
}

// SecretValues returns a flow's secrets in the clear, for a test run.
func (s *Store) SecretValues(ctx context.Context, id int64) (map[string]string, error) {
	return s.secretValues(ctx, s.db, id)
}

// SetSecret keeps a secret of a flow, sealed. created is true for a new
// name.
func (s *Store) SetSecret(ctx context.Context, tx *store.Tx, id int64, name, value string) (bool, error) {
	if !reSecretName.MatchString(name) || value == "" || len(value) > 4096 || strings.ContainsAny(value, "\r\n") {
		return false, ErrSecretInvalid
	}
	if _, err := Get(ctx, tx, id); err != nil {
		return false, err
	}
	sealed, err := s.sealer.Seal(value)
	if err != nil {
		return false, err
	}
	now := store.TimeValue(s.now())
	res, err := tx.Exec(ctx, `UPDATE call_flow_secrets SET value = ?, updated_at = ? WHERE flow_id = ? AND name = ?`, sealed, now, id, name)
	if err != nil {
		return false, err
	}
	if n, _ := res.RowsAffected(); n > 0 {
		return false, nil
	}
	var count int
	if err := tx.QueryRow(ctx, `SELECT COUNT(*) FROM call_flow_secrets WHERE flow_id = ?`, id).Scan(&count); err != nil {
		return false, err
	}
	if count >= MaxSecrets {
		return false, ErrTooManySecrets
	}
	_, err = tx.Insert(ctx, `INSERT INTO call_flow_secrets (flow_id, name, value, updated_at) VALUES (?, ?, ?, ?)`, id, name, sealed, now)
	return true, err
}

// DeleteSecret removes a secret of a flow.
func (s *Store) DeleteSecret(ctx context.Context, tx *store.Tx, id int64, name string) error {
	res, err := tx.Exec(ctx, `DELETE FROM call_flow_secrets WHERE flow_id = ? AND name = ?`, id, name)
	if err != nil {
		return err
	}
	if n, _ := res.RowsAffected(); n == 0 {
		return ErrSecretNotFound
	}
	return nil
}
