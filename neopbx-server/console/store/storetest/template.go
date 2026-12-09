package storetest

import (
	"context"
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"sync"
	"testing"
	"time"

	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
)

// A migrated database is a copy of a template that has every migration:
// migrating takes the time of 48 transactions, which a few hundred tests
// paid each, while a copy takes milliseconds. A template is made once per
// set of migrations and kept: a file in the temporary directory for SQLite,
// a template database on the PostgreSQL server. Its name holds a hash of
// the migrations, so a new or changed migration makes a new one.

// templateVersion is part of the hash: change it when the way a template
// is made changes.
const templateVersion = "1"

func migrationsHash(d store.Dialect) (string, error) {
	all, err := store.Migrations(d)
	if err != nil {
		return "", err
	}
	h := sha256.New()
	fmt.Fprintf(h, "%s\n%s\n", templateVersion, d)
	for _, m := range all {
		fmt.Fprintf(h, "%d %s %d\n%s\n", m.Version, m.Name, len(m.SQL), m.SQL)
	}
	return hex.EncodeToString(h.Sum(nil))[:16], nil
}

var sqliteTemplate struct {
	once sync.Once
	path string
	err  error
}

// sqliteTemplatePath makes the migrated SQLite file once, under a name no
// other set of migrations has, and returns its path. A process that finds
// it made by another process takes it; the rename makes it whole or absent.
func sqliteTemplatePath() (string, error) {
	sqliteTemplate.once.Do(func() {
		sqliteTemplate.path, sqliteTemplate.err = makeSQLiteTemplate()
	})
	return sqliteTemplate.path, sqliteTemplate.err
}

func makeSQLiteTemplate() (string, error) {
	hash, err := migrationsHash(store.SQLite)
	if err != nil {
		return "", err
	}
	path := filepath.Join(os.TempDir(), "neopbx-storetest-"+hash+".db")
	if _, err := os.Stat(path); err == nil {
		return path, nil
	}
	dir, err := os.MkdirTemp("", "neopbx-storetest-")
	if err != nil {
		return "", err
	}
	defer os.RemoveAll(dir)
	tmp := filepath.Join(dir, "neopbx.db")
	db, err := store.OpenSQLite(tmp)
	if err != nil {
		return "", err
	}
	if _, err := db.Migrate(context.Background()); err != nil {
		_ = db.Close()
		return "", fmt.Errorf("migrate the template: %w", err)
	}
	// The last connection to close writes the WAL into the file
	if _, err := db.Exec(context.Background(), "PRAGMA wal_checkpoint(TRUNCATE)"); err != nil {
		_ = db.Close()
		return "", err
	}
	if err := db.Close(); err != nil {
		return "", err
	}
	if fi, err := os.Stat(tmp + "-wal"); err == nil && fi.Size() > 0 {
		return "", errors.New("the template's WAL was not written into it")
	}
	if err := os.Rename(tmp, path); err != nil {
		return "", err
	}
	return path, nil
}

// sqliteMigrated is a copy of the migrated template in the test's temp
// directory.
func sqliteMigrated(t testing.TB) *store.DB {
	t.Helper()
	src, err := sqliteTemplatePath()
	if err != nil {
		t.Fatalf("the migrated SQLite template: %v", err)
	}
	dst := filepath.Join(t.TempDir(), "neopbx.db")
	if err := copyFile(src, dst); err != nil {
		t.Fatalf("copy the migrated SQLite template: %v", err)
	}
	db, err := store.OpenSQLite(dst)
	if err != nil {
		t.Fatalf("open sqlite: %v", err)
	}
	t.Cleanup(func() { _ = db.Close() })
	return db
}

func copyFile(src, dst string) error {
	in, err := os.Open(src)
	if err != nil {
		return err
	}
	defer in.Close()
	out, err := os.OpenFile(dst, os.O_WRONLY|os.O_CREATE|os.O_EXCL, 0o600)
	if err != nil {
		return err
	}
	if _, err := io.Copy(out, in); err != nil {
		_ = out.Close()
		return err
	}
	return out.Close()
}

var pgTemplate struct {
	once sync.Once
	name string
	err  error
}

// pgTemplateName makes the migrated template database once and returns
// its name. Processes that start together wait on an advisory lock; a
// database of the name that is no template yet was left by a process that
// stopped halfway, and is made again.
func pgTemplateName(ctx context.Context, admin *pgxpool.Pool, dsn string) (string, error) {
	pgTemplate.once.Do(func() {
		pgTemplate.name, pgTemplate.err = makePostgresTemplate(ctx, admin, dsn)
	})
	return pgTemplate.name, pgTemplate.err
}

func makePostgresTemplate(ctx context.Context, admin *pgxpool.Pool, dsn string) (string, error) {
	hash, err := migrationsHash(store.Postgres)
	if err != nil {
		return "", err
	}
	name := "neopbx_tpl_" + hash
	conn, err := admin.Acquire(ctx)
	if err != nil {
		return "", err
	}
	defer conn.Release()
	if _, err := conn.Exec(ctx, "SELECT pg_advisory_lock(hashtext($1))", name); err != nil {
		return "", err
	}
	defer func() {
		_, _ = conn.Exec(context.WithoutCancel(ctx), "SELECT pg_advisory_unlock(hashtext($1))", name)
	}()
	var isTemplate *bool
	err = conn.QueryRow(ctx, "SELECT datistemplate FROM pg_database WHERE datname = $1", name).Scan(&isTemplate)
	if err == nil && isTemplate != nil && *isTemplate {
		return name, nil
	}
	if err == nil {
		if _, err := conn.Exec(ctx, "DROP DATABASE "+name+" WITH (FORCE)"); err != nil {
			return "", err
		}
	}
	if _, err := conn.Exec(ctx, "CREATE DATABASE "+name); err != nil {
		return "", err
	}
	cfg, err := pgxpool.ParseConfig(dsn)
	if err != nil {
		return "", err
	}
	cfg.ConnConfig.Database = name
	db, err := store.OpenPostgresConfig(ctx, cfg)
	if err != nil {
		return "", err
	}
	if _, err := db.Migrate(ctx); err != nil {
		_ = db.Close()
		return "", fmt.Errorf("migrate the template: %w", err)
	}
	if err := db.Close(); err != nil {
		return "", err
	}
	if _, err := conn.Exec(ctx, "ALTER DATABASE "+name+" WITH IS_TEMPLATE true ALLOW_CONNECTIONS false"); err != nil {
		return "", err
	}
	return name, nil
}

// postgresMigrated is a database of its own, copied from the migrated
// template, dropped when the test ends. It returns nil when the server
// does not let this account make databases; the caller migrates then.
func postgresMigrated(t testing.TB, dsn string) *store.DB {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 60*time.Second)
	defer cancel()
	admin, err := pgxpool.New(ctx, dsn)
	if err != nil {
		t.Fatalf("connect to postgres: %v", err)
	}
	tpl, err := pgTemplateName(ctx, admin, dsn)
	if err != nil {
		admin.Close()
		var pgErr *pgconn.PgError
		if errors.As(err, &pgErr) && pgErr.Code == "42501" {
			t.Logf("no migrated template (%v); migrating", err)
			return nil
		}
		t.Fatalf("the migrated PostgreSQL template: %v", err)
	}
	suffix := make([]byte, 6)
	if _, err := rand.Read(suffix); err != nil {
		t.Fatal(err)
	}
	name := "t_" + hex.EncodeToString(suffix)
	if _, err := admin.Exec(ctx, "CREATE DATABASE "+name+" TEMPLATE "+tpl); err != nil {
		admin.Close()
		t.Fatalf("copy the migrated template: %v", err)
	}
	cfg, err := pgxpool.ParseConfig(dsn)
	if err != nil {
		admin.Close()
		t.Fatal(err)
	}
	cfg.ConnConfig.Database = name
	db, err := store.OpenPostgresConfig(ctx, cfg)
	if err != nil {
		admin.Close()
		t.Fatalf("open postgres: %v", err)
	}
	t.Cleanup(func() {
		_ = db.Close()
		dropCtx, dropCancel := context.WithTimeout(context.Background(), 30*time.Second)
		defer dropCancel()
		_, _ = admin.Exec(dropCtx, "DROP DATABASE "+name+" WITH (FORCE)")
		admin.Close()
	})
	return db
}
