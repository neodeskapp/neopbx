package store

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"time"
)

// The server_config table holds settings as text, one value per key. A
// key is a dotted name in lower case ("timesync.servers"); the part that
// owns a setting documents its key and how it reads the text.

// GetConfig reads a saved setting. ok is false when it was never saved.
func (d *DB) GetConfig(ctx context.Context, key string) (value string, ok bool, err error) {
	err = d.QueryRow(ctx, `SELECT value FROM server_config WHERE key = ?`, key).Scan(&value)
	if errors.Is(err, sql.ErrNoRows) {
		return "", false, nil
	}
	if err != nil {
		return "", false, fmt.Errorf("read setting %s: %w", key, err)
	}
	return value, true, nil
}

// SetConfig saves a setting, replacing what was saved.
func (d *DB) SetConfig(ctx context.Context, key, value string) error {
	_, err := d.Exec(ctx, `INSERT INTO server_config (key, value, updated_at) VALUES (?, ?, ?)
		ON CONFLICT (key) DO UPDATE SET value = excluded.value, updated_at = excluded.updated_at`,
		key, value, TimeValue(time.Now()))
	if err != nil {
		return fmt.Errorf("save setting %s: %w", key, err)
	}
	return nil
}

// DeleteConfig removes a saved setting, so the environment or the default
// applies again. Removing one that was never saved is no error.
func (d *DB) DeleteConfig(ctx context.Context, key string) error {
	if _, err := d.Exec(ctx, `DELETE FROM server_config WHERE key = ?`, key); err != nil {
		return fmt.Errorf("remove setting %s: %w", key, err)
	}
	return nil
}

// AllConfig reads every saved setting.
func (d *DB) AllConfig(ctx context.Context) (map[string]string, error) {
	rows, err := d.Query(ctx, `SELECT key, value FROM server_config`)
	if err != nil {
		return nil, fmt.Errorf("read settings: %w", err)
	}
	defer rows.Close()
	out := map[string]string{}
	for rows.Next() {
		var k, v string
		if err := rows.Scan(&k, &v); err != nil {
			return nil, fmt.Errorf("read settings: %w", err)
		}
		out[k] = v
	}
	return out, rows.Err()
}
