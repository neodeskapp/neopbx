-- The migrations this database has, one row per file (package store).
CREATE TABLE schema_migrations (
    version INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    applied_at TEXT NOT NULL
);

-- Settings saved in the console or by a command, one value per key. A
-- value saved here wins over the environment.
CREATE TABLE server_config (
    key TEXT PRIMARY KEY NOT NULL,
    value TEXT NOT NULL,
    updated_at TEXT NOT NULL
);
