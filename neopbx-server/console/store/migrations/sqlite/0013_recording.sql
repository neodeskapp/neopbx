-- Call recording (docs/recording.md): the rules that say which calls are
-- recorded, the recordings with their file, and the extensions that took
-- part in each, for "my recordings". Times are RFC 3339 text in UTC.

-- A rule applies to one extension, queue, trunk or department, or to the
-- whole server (applies_to). department_id is the department the rule
-- belongs to, NULL for the server's rules (server and trunk).
CREATE TABLE recording_rules (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    department_id INTEGER REFERENCES departments (id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    position INTEGER NOT NULL DEFAULT 0,
    enabled INTEGER NOT NULL DEFAULT 1,
    applies_to TEXT NOT NULL,
    extension_id INTEGER REFERENCES extensions (id) ON DELETE CASCADE,
    trunk_id INTEGER REFERENCES trunks (id) ON DELETE CASCADE,
    queue_id TEXT NOT NULL DEFAULT '',
    direction TEXT NOT NULL DEFAULT 'all',
    mode TEXT NOT NULL,
    announcement TEXT NOT NULL DEFAULT 'none',
    objection_key TEXT NOT NULL DEFAULT '',
    allow_control INTEGER NOT NULL DEFAULT 0,
    protect INTEGER NOT NULL DEFAULT 0,
    retention_days INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE INDEX recording_rules_department ON recording_rules (department_id);
CREATE INDEX recording_rules_extension ON recording_rules (extension_id);
CREATE INDEX recording_rules_trunk ON recording_rules (trunk_id);

-- One recorded span of a call: one file. state is recording, processing,
-- ready or failed; location local, archive or both. tracks lists the
-- names of Asterisk's recordings the file is made of. The call's own
-- facts are kept here too, because the journal deletes calls on its own
-- schedule.
CREATE TABLE recordings (
    id TEXT PRIMARY KEY NOT NULL,
    call_id TEXT NOT NULL,
    department_id INTEGER REFERENCES departments (id) ON DELETE SET NULL,
    direction TEXT NOT NULL DEFAULT '',
    emergency INTEGER NOT NULL DEFAULT 0,
    from_number TEXT NOT NULL DEFAULT '',
    from_name TEXT NOT NULL DEFAULT '',
    from_extension_id TEXT NOT NULL DEFAULT '',
    to_number TEXT NOT NULL DEFAULT '',
    to_name TEXT NOT NULL DEFAULT '',
    to_extension_id TEXT NOT NULL DEFAULT '',
    trunk_id TEXT NOT NULL DEFAULT '',
    reason TEXT NOT NULL,
    rule_id INTEGER REFERENCES recording_rules (id) ON DELETE SET NULL,
    started_by_extension_id TEXT NOT NULL DEFAULT '',
    started_by_account_id INTEGER REFERENCES accounts (id) ON DELETE SET NULL,
    started_at TEXT NOT NULL,
    ended_at TEXT,
    duration_ms INTEGER NOT NULL DEFAULT 0,
    paused_ms INTEGER NOT NULL DEFAULT 0,
    pauses TEXT NOT NULL DEFAULT '[]',
    state TEXT NOT NULL,
    error TEXT NOT NULL DEFAULT '',
    tracks TEXT NOT NULL DEFAULT '[]',
    channels INTEGER NOT NULL DEFAULT 0,
    stereo INTEGER NOT NULL DEFAULT 0,
    encrypted INTEGER NOT NULL DEFAULT 0,
    file TEXT NOT NULL DEFAULT '',
    size_bytes INTEGER NOT NULL DEFAULT 0,
    sha256 TEXT NOT NULL DEFAULT '',
    location TEXT NOT NULL DEFAULT 'local',
    archive_target_id INTEGER,
    archive_name TEXT NOT NULL DEFAULT '',
    archived_at TEXT,
    keep_until TEXT,
    transcript_state TEXT NOT NULL DEFAULT 'none',
    transcript TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL
);

CREATE INDEX recordings_started ON recordings (started_at);
CREATE INDEX recordings_department ON recordings (department_id);
CREATE INDEX recordings_call ON recordings (call_id);
CREATE INDEX recordings_keep_until ON recordings (keep_until);

-- The extensions that talked in a recorded span.
CREATE TABLE recording_parties (
    recording_id TEXT NOT NULL REFERENCES recordings (id) ON DELETE CASCADE,
    extension_id INTEGER NOT NULL,
    PRIMARY KEY (recording_id, extension_id)
);

CREATE INDEX recording_parties_extension ON recording_parties (extension_id);

-- The journal names the recording of a recorded span.
ALTER TABLE call_segments ADD COLUMN recording_id TEXT NOT NULL DEFAULT '';
