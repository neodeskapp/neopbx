package store

import (
	"context"
	"io/fs"
	"time"
)

// SplitStatements exposes the migration file splitter.
func SplitStatements(text string) []string { return splitStatements(text) }

// ReadMigrations exposes the reader of a migrations folder.
func ReadMigrations(fsys fs.FS, dir string) ([]Migration, error) { return readMigrations(fsys, dir) }

// MigrateWith runs Migrate with the given migrations instead of the
// embedded ones.
func (d *DB) MigrateWith(ctx context.Context, all []Migration) (MigrateResult, error) {
	return d.migrate(ctx, all)
}

// SetHoldWarnAfter sets how long a hold of the write connection may last
// before it is logged, until the returned function puts it back.
func SetHoldWarnAfter(d time.Duration) func() {
	old := holdWarnAfter
	holdWarnAfter = d
	return func() { holdWarnAfter = old }
}
