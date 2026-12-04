package envvar

import "strings"

// DatabaseVar is the variable that names the store's database.
const DatabaseVar = "NEOPBX_DATABASE_URL"

// Database is the database the environment names.
type Database struct {
	// DSN is a postgres:// or postgresql:// address for PostgreSQL and the
	// path of the file for SQLite; empty when the environment names none,
	// and the caller's default SQLite file is used.
	DSN string
	// Postgres says DSN is a PostgreSQL address.
	Postgres bool
}

// DatabaseFrom reads the database from NEOPBX_DATABASE_URL, whose scheme
// gives the type: a postgres:// or postgresql:// address is PostgreSQL;
// sqlite:// or sqlite: before a path, or a path alone, is a SQLite file.
func DatabaseFrom(getenv func(string) string) Database {
	url := strings.TrimSpace(getenv(DatabaseVar))
	if url == "" {
		return Database{}
	}
	if IsPostgresURL(url) {
		return Database{DSN: url, Postgres: true}
	}
	return Database{DSN: sqlitePath(url)}
}

// IsPostgresURL reports whether address is a postgres:// or
// postgresql:// address, in any letter case.
func IsPostgresURL(address string) bool {
	lower := strings.ToLower(address)
	return strings.HasPrefix(lower, "postgres://") || strings.HasPrefix(lower, "postgresql://")
}

// sqlitePath is the path in a SQLite address: without sqlite:// or
// sqlite: before it.
func sqlitePath(address string) string {
	for _, scheme := range []string{"sqlite://", "sqlite:"} {
		if len(address) >= len(scheme) && strings.EqualFold(address[:len(scheme)], scheme) {
			return address[len(scheme):]
		}
	}
	return address
}
