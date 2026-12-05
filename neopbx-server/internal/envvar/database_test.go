package envvar

import "testing"

func env(values map[string]string) func(string) string {
	return func(key string) string { return values[key] }
}

// NEOPBX_DATABASE_URL names the database and its scheme the type.
func TestDatabaseFromTheEnvironment(t *testing.T) {
	const pg = "postgres://neopbx:secret@db.example.com:5432/neopbx"
	for _, c := range []struct {
		name     string
		env      map[string]string
		dsn      string
		postgres bool
	}{
		{"nothing", nil, "", false},
		{"PostgreSQL", map[string]string{DatabaseVar: pg}, pg, true},
		{"postgresql scheme in another case", map[string]string{DatabaseVar: "PostgreSQL://h/db"}, "PostgreSQL://h/db", true},
		{"SQLite path", map[string]string{DatabaseVar: "/var/lib/neopbx/neopbx.db"}, "/var/lib/neopbx/neopbx.db", false},
		{"sqlite://", map[string]string{DatabaseVar: "sqlite:///var/lib/neopbx/neopbx.db"}, "/var/lib/neopbx/neopbx.db", false},
		{"sqlite:", map[string]string{DatabaseVar: "SQLite:data/neopbx.db"}, "data/neopbx.db", false},
		{"space around", map[string]string{DatabaseVar: "  " + pg + "\n"}, pg, true},
		{"other names are not read", map[string]string{"DATABASE_URL": pg, "DB_URL": pg}, "", false},
	} {
		db := DatabaseFrom(env(c.env))
		if db.DSN != c.dsn || db.Postgres != c.postgres {
			t.Errorf("%s: %+v, want DSN %q, PostgreSQL %v", c.name, db, c.dsn, c.postgres)
		}
	}
}
