-- Backup targets: places backups are copied to (docs/backup.md). The
-- schedule is a row of server_config (backup.schedule) with its sealed
-- passphrase (backup.schedule_passphrase).

-- settings is the target's JSON without its secrets; secrets is the JSON
-- of its password, private key or secret key, sealed with the server's
-- secret.
CREATE TABLE backup_targets (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE,
    kind TEXT NOT NULL,
    enabled INTEGER NOT NULL DEFAULT 1,
    settings TEXT NOT NULL,
    secrets TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    last_upload_at TEXT,
    last_error TEXT NOT NULL DEFAULT ''
);
