package backup

import (
	"context"
	"database/sql"
	"encoding/json"
	"errors"
	"fmt"
	"strings"
	"time"

	"github.com/neodeskapp/neopbx/neopbx-server/backup/target"
	"github.com/neodeskapp/neopbx/neopbx-server/console/httpx"
	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// TargetRow is a target as the store keeps it, its secrets opened.
type TargetRow struct {
	ID           int64
	Name         string
	Enabled      bool
	Settings     target.Settings
	CreatedAt    time.Time
	UpdatedAt    time.Time
	LastUploadAt time.Time
	LastError    string
}

// Errors of the target store.
var (
	ErrTargetNotFound = errors.New("no such backup target")
	ErrTargetName     = errors.New("a target needs a name of at most 100 characters")
	ErrTargetNameUsed = errors.New("another target has this name")
	ErrTargetInUse    = errors.New("the schedule copies to this target")
)

const targetColumns = `id, name, kind, enabled, settings, secrets, created_at, updated_at, last_upload_at, last_error`

func (s *Service) scanTarget(sc interface{ Scan(...any) error }) (TargetRow, error) {
	var t TargetRow
	var kind, settings, secrets string
	var enabled int
	var created, updated httpx.Time
	var upload sql.Null[httpx.Time]
	if err := sc.Scan(&t.ID, &t.Name, &kind, &enabled, &settings, &secrets, &created, &updated, &upload, &t.LastError); err != nil {
		return t, err
	}
	t.Enabled = enabled == 1
	t.CreatedAt, t.UpdatedAt = created.Time, updated.Time
	if upload.Valid {
		t.LastUploadAt = upload.V.Time
	}
	if err := json.Unmarshal([]byte(settings), &t.Settings); err != nil {
		return t, fmt.Errorf("target %d: %w", t.ID, err)
	}
	t.Settings.Kind = kind
	if secrets != "" {
		plain, err := s.sealer.Open(secrets)
		if err != nil {
			// A database restored without its server secret: the target
			// stays listed and asks for its secrets again.
			t.LastError = "secrets_unreadable"
			return t, nil
		}
		var sec target.Secrets
		if err := json.Unmarshal([]byte(plain), &sec); err != nil {
			return t, err
		}
		t.Settings = t.Settings.WithSecrets(sec)
	}
	return t, nil
}

// Targets lists the targets by name.
func (s *Service) Targets(ctx context.Context) ([]TargetRow, error) {
	rows, err := s.env.Store.Query(ctx, `SELECT `+targetColumns+` FROM backup_targets ORDER BY name, id`)
	if err != nil {
		return nil, err
	}
	defer rows.Close()
	out := []TargetRow{}
	for rows.Next() {
		t, err := s.scanTarget(rows)
		if err != nil {
			return nil, err
		}
		out = append(out, t)
	}
	return out, rows.Err()
}

// Target is one target.
func (s *Service) Target(ctx context.Context, id int64) (TargetRow, error) {
	t, err := s.scanTarget(s.env.Store.QueryRow(ctx, `SELECT `+targetColumns+` FROM backup_targets WHERE id = ?`, id))
	if errors.Is(err, sql.ErrNoRows) {
		return t, ErrTargetNotFound
	}
	return t, err
}

func checkTargetName(name string) (string, error) {
	name = strings.TrimSpace(name)
	if name == "" || len([]rune(name)) > 100 {
		return "", ErrTargetName
	}
	return name, nil
}

func (s *Service) encode(st target.Settings) (settings, secrets string, err error) {
	raw, err := json.Marshal(st)
	if err != nil {
		return "", "", err
	}
	sec := target.SecretsOf(st)
	if sec != (target.Secrets{}) {
		plain, err := json.Marshal(sec)
		if err != nil {
			return "", "", err
		}
		if secrets, err = s.sealer.Seal(string(plain)); err != nil {
			return "", "", err
		}
	}
	return string(raw), secrets, nil
}

func (s *Service) nameTaken(ctx context.Context, name string, except int64) (bool, error) {
	var n int
	err := s.env.Store.QueryRow(ctx, `SELECT COUNT(*) FROM backup_targets WHERE LOWER(name) = LOWER(?) AND id <> ?`, name, except).Scan(&n)
	return n > 0, err
}

// CreateTarget checks and stores a new target.
func (s *Service) CreateTarget(ctx context.Context, name string, enabled bool, st target.Settings) (TargetRow, error) {
	name, err := checkTargetName(name)
	if err != nil {
		return TargetRow{}, err
	}
	if err := st.Check(s.env.Config.BackupDir); err != nil {
		return TargetRow{}, err
	}
	if taken, err := s.nameTaken(ctx, name, 0); err != nil || taken {
		if err == nil {
			err = ErrTargetNameUsed
		}
		return TargetRow{}, err
	}
	settings, secrets, err := s.encode(st)
	if err != nil {
		return TargetRow{}, err
	}
	now := store.TimeValue(s.clock.Now())
	id, err := s.env.Store.Insert(ctx, `INSERT INTO backup_targets (name, kind, enabled, settings, secrets, created_at, updated_at)
		VALUES (?, ?, ?, ?, ?, ?, ?)`, name, st.Kind, boolInt(enabled), settings, secrets, now, now)
	if err != nil {
		return TargetRow{}, err
	}
	return s.Target(ctx, id)
}

// UpdateTarget changes a target: its name, whether it is on, and its
// settings. A secret left empty in st keeps the stored one while it would
// still go to the same place: the same kind, and for SFTP the same host,
// port and user, for S3 the same endpoint and access key. Otherwise the
// secret has to be given again, so nobody can send a stored password to
// a server of their own.
func (s *Service) UpdateTarget(ctx context.Context, id int64, name string, enabled bool, st target.Settings) (TargetRow, error) {
	have, err := s.Target(ctx, id)
	if err != nil {
		return TargetRow{}, err
	}
	if name, err = checkTargetName(name); err != nil {
		return TargetRow{}, err
	}
	if samePlace(have.Settings, st) {
		old := target.SecretsOf(have.Settings)
		if st.Password == "" {
			st.Password = old.Password
		}
		if st.PrivateKey == "" {
			st.PrivateKey = old.PrivateKey
		}
		if st.SecretAccessKey == "" {
			st.SecretAccessKey = old.SecretAccessKey
		}
	}
	if err := st.Check(s.env.Config.BackupDir); err != nil {
		return TargetRow{}, err
	}
	if taken, err := s.nameTaken(ctx, name, id); err != nil || taken {
		if err == nil {
			err = ErrTargetNameUsed
		}
		return TargetRow{}, err
	}
	settings, secrets, err := s.encode(st)
	if err != nil {
		return TargetRow{}, err
	}
	if _, err := s.env.Store.Exec(ctx, `UPDATE backup_targets SET name = ?, kind = ?, enabled = ?, settings = ?, secrets = ?,
		updated_at = ?, last_error = '' WHERE id = ?`, name, st.Kind, boolInt(enabled), settings, secrets, store.TimeValue(s.clock.Now()), id); err != nil {
		return TargetRow{}, err
	}
	return s.Target(ctx, id)
}

// samePlace reports whether the stored secrets of have would go to the
// same server under next.
func samePlace(have, next target.Settings) bool {
	if have.Kind != next.Kind {
		return false
	}
	switch next.Kind {
	case target.KindSFTP:
		port := next.Port
		if port == 0 {
			port = 22
		}
		return strings.EqualFold(have.Host, next.Host) && have.Port == port && have.User == next.User
	case target.KindS3:
		return strings.TrimSuffix(have.Endpoint, "/") == strings.TrimSuffix(next.Endpoint, "/") && have.AccessKeyID == next.AccessKeyID
	}
	return true
}

// DeleteTarget removes a target; the files on it stay. A target the
// schedule copies to is refused.
func (s *Service) DeleteTarget(ctx context.Context, id int64) error {
	if _, err := s.Target(ctx, id); err != nil {
		return err
	}
	sch, err := s.Schedule(ctx)
	if err != nil {
		return err
	}
	for _, t := range sch.TargetIDs {
		if t == id {
			return ErrTargetInUse
		}
	}
	_, err = s.env.Store.Exec(ctx, `DELETE FROM backup_targets WHERE id = ?`, id)
	return err
}

// TestTarget connects to a target and lists its backups.
func (s *Service) TestTarget(ctx context.Context, id int64) ([]target.Object, error) {
	t, err := s.Target(ctx, id)
	if err != nil {
		return nil, err
	}
	return s.listOn(ctx, t.Settings)
}

// ProbeTarget connects with settings that are not stored yet, so the
// console can ask for a host key before saving.
func (s *Service) ProbeTarget(ctx context.Context, st target.Settings) ([]target.Object, error) {
	if err := st.Check(s.env.Config.BackupDir); err != nil {
		return nil, err
	}
	return s.listOn(ctx, st)
}

func (s *Service) listOn(ctx context.Context, st target.Settings) ([]target.Object, error) {
	tg, err := target.Open(ctx, st, s.targetOptions)
	if err != nil {
		return nil, err
	}
	defer tg.Close()
	return tg.List(ctx)
}

func (s *Service) noteUpload(ctx context.Context, id int64, err error) {
	if err != nil {
		_, _ = s.env.Store.Exec(ctx, `UPDATE backup_targets SET last_error = ? WHERE id = ?`, truncate(err.Error(), 500), id)
		return
	}
	_, _ = s.env.Store.Exec(ctx, `UPDATE backup_targets SET last_error = '', last_upload_at = ? WHERE id = ?`, store.TimeValue(s.clock.Now()), id)
}

func boolInt(b bool) int {
	if b {
		return 1
	}
	return 0
}

func truncate(s string, n int) string {
	if len(s) <= n {
		return s
	}
	return s[:n]
}
