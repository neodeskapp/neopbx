package backup

import (
	"bufio"
	"bytes"
	"context"
	"crypto/rand"
	"database/sql"
	"encoding/hex"
	"errors"
	"fmt"
	"io"
	"net/url"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"strconv"
	"strings"

	_ "modernc.org/sqlite" // the driver of the staged copy's check

	"github.com/neodeskapp/neopbx/neopbx-server/console/store"
	"github.com/neodeskapp/neopbx/neopbx-server/internal/sqliteuri"
)

// Payload paths of the database.
const (
	sqliteFile   = "database/neopbx.db"
	postgresFile = "database/neopbx.sql"
)

// ErrPostgresTools is the error when pg_dump or psql is missing or older
// than the database server. Its text says what to install.
var ErrPostgresTools = errors.New("the PostgreSQL client tools are missing or too old")

// PostgresTools finds pg_dump and psql: in binDir when it is set
// (NEOPBX_POSTGRES_BIN_DIR), else on PATH.
type PostgresTools struct {
	BinDir string
}

func (t PostgresTools) path(name string) (string, error) {
	if t.BinDir != "" {
		p := filepath.Join(t.BinDir, name)
		if _, err := os.Stat(p); err != nil {
			return "", fmt.Errorf("%w: %s is not in %s (NEOPBX_POSTGRES_BIN_DIR)", ErrPostgresTools, name, t.BinDir)
		}
		return p, nil
	}
	p, err := exec.LookPath(name)
	if err != nil {
		return "", fmt.Errorf("%w: %s is not on PATH; install the PostgreSQL client or set NEOPBX_POSTGRES_BIN_DIR", ErrPostgresTools, name)
	}
	return p, nil
}

var toolVersion = regexp.MustCompile(`\(PostgreSQL\) ([0-9]+)(?:\.([0-9]+))?`)

// check runs "<tool> --version" and refuses a client older than the
// server: pg_dump refuses to dump a newer server, and a dump of a newer
// server may not load through an older psql. It returns the version line.
func (t PostgresTools) check(ctx context.Context, name string, serverMajor int) (string, string, error) {
	p, err := t.path(name)
	if err != nil {
		return "", "", err
	}
	out, err := exec.CommandContext(ctx, p, "--version").Output()
	if err != nil {
		return "", "", fmt.Errorf("%w: %s --version: %v", ErrPostgresTools, p, err)
	}
	line := strings.TrimSpace(string(out))
	m := toolVersion.FindStringSubmatch(line)
	if m == nil {
		return "", "", fmt.Errorf("%w: %s says %q", ErrPostgresTools, p, line)
	}
	major, _ := strconv.Atoi(m[1])
	if major < serverMajor {
		return "", "", fmt.Errorf("%w: %s is version %d and the database server %d; install the client of version %d or newer",
			ErrPostgresTools, name, major, serverMajor, serverMajor)
	}
	return p, line, nil
}

// pgConn is a PostgreSQL address split for the client tools: the address
// without its password, and the password for PGPASSWORD, so neither the
// process list nor an error shows it.
type pgConn struct {
	dsn      string
	password string
}

func splitPostgresDSN(dsn string) (pgConn, error) {
	u, err := url.Parse(dsn)
	if err != nil || (u.Scheme != "postgres" && u.Scheme != "postgresql") {
		return pgConn{}, errors.New("the database address is not a postgres:// URL")
	}
	c := pgConn{}
	if u.User != nil {
		if pw, ok := u.User.Password(); ok {
			c.password = pw
			u.User = url.User(u.User.Username())
		}
	}
	// pgx takes search_path as a parameter of its own; libpq knows it
	// only through options.
	q := u.Query()
	if sp := q.Get("search_path"); sp != "" {
		q.Del("search_path")
		opt := strings.TrimSpace(q.Get("options") + " -c search_path=" + sp)
		q.Set("options", opt)
	}
	u.RawQuery = strings.ReplaceAll(q.Encode(), "+", "%20")
	c.dsn = u.String()
	return c, nil
}

func (c pgConn) env() []string {
	env := append(os.Environ(), "PGCONNECT_TIMEOUT=15", "PGAPPNAME=neopbx-backup")
	if c.password != "" {
		env = append(env, "PGPASSWORD="+c.password)
	}
	return env
}

// serverMajor is the PostgreSQL server's major version.
func serverMajor(ctx context.Context, db *store.DB) (int, error) {
	var num int
	if err := db.QueryRow(ctx, `SELECT current_setting('server_version_num')::int`).Scan(&num); err != nil {
		return 0, fmt.Errorf("ask the database server for its version: %w", err)
	}
	return num / 10000, nil
}

// currentSchema is the schema the server's tables are in.
func currentSchema(ctx context.Context, db *store.DB) (string, error) {
	var s string
	if err := db.QueryRow(ctx, `SELECT current_schema()`).Scan(&s); err != nil {
		return "", fmt.Errorf("ask the database for its schema: %w", err)
	}
	return s, nil
}

// dumpPostgres writes the server's schema with pg_dump into path, plain
// SQL without owners and grants, so it loads into any database.
func dumpPostgres(ctx context.Context, db *store.DB, dsn string, tools PostgresTools, path string) (schema, tool string, err error) {
	major, err := serverMajor(ctx, db)
	if err != nil {
		return "", "", err
	}
	pgDump, line, err := tools.check(ctx, "pg_dump", major)
	if err != nil {
		return "", "", err
	}
	if schema, err = currentSchema(ctx, db); err != nil {
		return "", "", err
	}
	conn, err := splitPostgresDSN(dsn)
	if err != nil {
		return "", "", err
	}
	out, err := os.OpenFile(path, os.O_WRONLY|os.O_CREATE|os.O_TRUNC, 0o600)
	if err != nil {
		return "", "", err
	}
	defer out.Close()
	var stderr bytes.Buffer
	cmd := exec.CommandContext(ctx, pgDump, "--format=plain", "--no-owner", "--no-privileges", "--encoding=UTF8",
		"--schema="+schema, "--dbname="+conn.dsn)
	cmd.Env = conn.env()
	cmd.Stdout = out
	cmd.Stderr = &limitedWriter{w: &stderr, n: 4096}
	if err := cmd.Run(); err != nil {
		return "", "", fmt.Errorf("pg_dump: %v: %s", err, strings.TrimSpace(stderr.String()))
	}
	return schema, line, out.Close()
}

// limitedWriter keeps the first n bytes.
type limitedWriter struct {
	w io.Writer
	n int
}

func (l *limitedWriter) Write(p []byte) (int, error) {
	if l.n > 0 {
		k := min(len(p), l.n)
		_, _ = l.w.Write(p[:k])
		l.n -= k
	}
	return len(p), nil
}

// quoteIdent quotes a PostgreSQL identifier.
func quoteIdent(s string) string { return `"` + strings.ReplaceAll(s, `"`, `""`) + `"` }

var createSchemaLine = regexp.MustCompile(`(?m)^CREATE SCHEMA [^;]+;`)

// dumpCreatesSchema reports whether a dump makes its schema itself (it
// does for every schema but public).
func dumpCreatesSchema(path string) (bool, error) {
	f, err := os.Open(path)
	if err != nil {
		return false, err
	}
	defer f.Close()
	sc := bufio.NewScanner(f)
	sc.Buffer(make([]byte, 64*1024), 16*1024*1024)
	for sc.Scan() {
		line := sc.Bytes()
		if bytes.HasPrefix(line, []byte("COPY ")) || bytes.HasPrefix(line, []byte("CREATE TABLE ")) {
			return false, nil
		}
		if createSchemaLine.Match(line) {
			return true, nil
		}
	}
	return false, sc.Err()
}

// restorePostgres loads a dump of schema from into the install's current
// schema, in one transaction of psql: the current schema is renamed
// aside, the dump makes from, from is renamed to the current schema's
// name, the old one is dropped, and the schema gets the restore's id as
// its comment. Either all of it happens or nothing does. A schema named
// like from that is not the current one (two installs in one database)
// is renamed aside and back around it.
func restorePostgres(ctx context.Context, dsn string, tools PostgresTools, target, from, dumpPath, restoreID string) error {
	conn, err := splitPostgresDSN(dsn)
	if err != nil {
		return err
	}
	// The server's major version is not known without a connection of
	// our own; psql refuses to talk to a server it cannot, and the dump
	// came from a pg_dump at least as new as the source.
	psql, line, err := tools.check(ctx, "psql", 0)
	if err != nil {
		return err
	}
	// A backup file may come from anywhere (an upload), and psql runs
	// its backslash commands, \! among them, as this server's user. The
	// dump therefore runs in psql's restricted mode, which allows none.
	if !psqlRestricts(line) {
		return fmt.Errorf("%w: %s cannot run a dump in restricted mode; install psql 17.6, 16.10, 15.14, 14.19, 13.22 or newer",
			ErrPostgresTools, line)
	}
	creates, err := dumpCreatesSchema(dumpPath)
	if err != nil {
		return err
	}
	dumpKey, err := dumpRestrictKey(dumpPath)
	if err != nil {
		return err
	}
	dump, err := os.Open(dumpPath)
	if err != nil {
		return err
	}
	defer dump.Close()
	key := make([]byte, 24)
	if _, err := rand.Read(key); err != nil {
		return err
	}

	suffix := strings.ToLower(restoreID[len(restoreID)-6:])
	old := "neopbx_before_restore_" + suffix
	hold := "neopbx_hold_" + suffix
	var pre, post strings.Builder
	fmt.Fprintf(&pre, "\\restrict %s\n", hex.EncodeToString(key))
	fmt.Fprintf(&pre, "ALTER SCHEMA %s RENAME TO %s;\n", quoteIdent(target), quoteIdent(old))
	if from != target {
		fmt.Fprintf(&pre, "DO $$ BEGIN IF EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = %s) THEN EXECUTE 'ALTER SCHEMA %s RENAME TO %s'; END IF; END $$;\n",
			quoteLiteral(from), strings.ReplaceAll(quoteIdent(from), "'", "''"), quoteIdent(hold))
	}
	if !creates {
		fmt.Fprintf(&pre, "CREATE SCHEMA %s;\n", quoteIdent(from))
	}
	post.WriteString("\n")
	if from != target {
		fmt.Fprintf(&post, "ALTER SCHEMA %s RENAME TO %s;\n", quoteIdent(from), quoteIdent(target))
		fmt.Fprintf(&post, "DO $$ BEGIN IF EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = %s) THEN EXECUTE 'ALTER SCHEMA %s RENAME TO %s'; END IF; END $$;\n",
			quoteLiteral(hold), quoteIdent(hold), strings.ReplaceAll(quoteIdent(from), "'", "''"))
	}
	fmt.Fprintf(&post, "DROP SCHEMA %s CASCADE;\n", quoteIdent(old))
	fmt.Fprintf(&post, "COMMENT ON SCHEMA %s IS %s;\n", quoteIdent(target), quoteLiteral(restoreMarker(restoreID)))

	var stderr bytes.Buffer
	cmd := exec.CommandContext(ctx, psql, "--no-psqlrc", "--quiet", "--single-transaction", "--set=ON_ERROR_STOP=1",
		"--file=-", "--dbname="+conn.dsn)
	cmd.Env = conn.env()
	cmd.Stdin = io.MultiReader(strings.NewReader(pre.String()), withoutRestrictLines(dump, dumpKey), strings.NewReader(post.String()))
	cmd.Stdout = io.Discard
	cmd.Stderr = &limitedWriter{w: &stderr, n: 4096}
	if err := cmd.Run(); err != nil {
		return fmt.Errorf("psql: %v: %s", err, strings.TrimSpace(stderr.String()))
	}
	return nil
}

func quoteLiteral(s string) string { return "'" + strings.ReplaceAll(s, "'", "''") + "'" }

// psqlRestricts reports whether the psql of a version line knows
// \restrict: 18 and later, and the point releases of August 2025.
func psqlRestricts(line string) bool {
	m := toolVersion.FindStringSubmatch(line)
	if m == nil {
		return false
	}
	major, _ := strconv.Atoi(m[1])
	minor, _ := strconv.Atoi(m[2])
	first := map[int]int{17: 6, 16: 10, 15: 14, 14: 19, 13: 22}
	if major >= 18 {
		return true
	}
	want, ok := first[major]
	return ok && minor >= want
}

var restrictLine = regexp.MustCompile(`^\\restrict ([A-Za-z0-9]+)$`)

// dumpRestrictKey is the key of the \restrict line pg_dump 17.6 and later
// write before the first statement, "" for none.
func dumpRestrictKey(path string) (string, error) {
	f, err := os.Open(path)
	if err != nil {
		return "", err
	}
	defer f.Close()
	sc := bufio.NewScanner(f)
	sc.Buffer(make([]byte, 64*1024), 16*1024*1024)
	for sc.Scan() {
		line := strings.TrimSpace(sc.Text())
		if line == "" || strings.HasPrefix(line, "--") {
			continue
		}
		if m := restrictLine.FindStringSubmatch(line); m != nil {
			return m[1], nil
		}
		return "", nil
	}
	return "", sc.Err()
}

// withoutRestrictLines drops the dump's own \restrict and \unrestrict
// lines with its key, since the restore's restricted mode has a key of
// its own and refuses every other backslash command.
func withoutRestrictLines(r io.Reader, key string) io.Reader {
	if key == "" {
		return r
	}
	return &lineFilter{r: bufio.NewReaderSize(r, 64*1024),
		drop: map[string]bool{`\restrict ` + key: true, `\unrestrict ` + key: true}}
}

// lineFilter reads r without the lines in drop.
type lineFilter struct {
	r    *bufio.Reader
	drop map[string]bool
	buf  []byte
	err  error
}

func (f *lineFilter) Read(p []byte) (int, error) {
	for len(f.buf) == 0 {
		if f.err != nil {
			return 0, f.err
		}
		line, err := f.r.ReadBytes('\n')
		f.err = err
		if len(line) > 0 && !f.drop[strings.TrimRight(string(line), "\r\n")] {
			f.buf = line
		}
	}
	n := copy(p, f.buf)
	f.buf = f.buf[n:]
	return n, nil
}

// restoreMarker is the schema comment a committed restore leaves.
func restoreMarker(id string) string { return "neopbx restore " + id }

// postgresRestored reports whether the restore with id committed: the
// schema carries its marker.
func postgresRestored(ctx context.Context, db *store.DB, id string) (bool, error) {
	var comment sql.NullString
	err := db.QueryRow(ctx, `SELECT obj_description(oid, 'pg_namespace') FROM pg_namespace WHERE nspname = current_schema()`).Scan(&comment)
	if errors.Is(err, sql.ErrNoRows) {
		return false, nil
	}
	if err != nil {
		return false, err
	}
	return comment.String == restoreMarker(id), nil
}

// checkSQLiteCopy opens a staged SQLite copy read-only, runs SQLite's
// integrity check and returns its last migration.
func checkSQLiteCopy(ctx context.Context, path string) (int, error) {
	h, err := sql.Open("sqlite", sqliteuri.File(path, "mode=ro&_pragma=query_only(1)"))
	if err != nil {
		return 0, err
	}
	defer h.Close()
	h.SetMaxOpenConns(1)
	var result string
	if err := h.QueryRowContext(ctx, `PRAGMA integrity_check`).Scan(&result); err != nil {
		return 0, fmt.Errorf("the database in the backup does not open: %w", err)
	}
	if result != "ok" {
		return 0, fmt.Errorf("the database in the backup is damaged: %s", result)
	}
	var version int
	if err := h.QueryRowContext(ctx, `SELECT COALESCE(MAX(version), 0) FROM schema_migrations`).Scan(&version); err != nil {
		return 0, fmt.Errorf("the database in the backup has no migrations: %w", err)
	}
	return version, nil
}
