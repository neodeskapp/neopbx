-- The call centre's live tools (docs/supervisor.md): the supervisors of
-- each queue, the wallboards with their kiosk links, and the dial codes
-- of listen, whisper and barge. Times are RFC 3339 text in UTC.

-- Extensions that supervise a queue: they see its live state and
-- wallboards, log its agents in and out, and listen to its calls.
CREATE TABLE queue_supervisors (
    queue_id INTEGER NOT NULL REFERENCES queues (id) ON DELETE CASCADE,
    extension_id INTEGER NOT NULL REFERENCES extensions (id) ON DELETE CASCADE,
    PRIMARY KEY (queue_id, extension_id)
);

CREATE INDEX queue_supervisors_extension ON queue_supervisors (extension_id);

-- A wallboard shows one or more queues of its department. The kiosk link
-- is a read-only token; only its SHA-256 is kept, the hint is its start.
CREATE TABLE wallboards (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    department_id INTEGER NOT NULL REFERENCES departments (id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    queue_ids TEXT NOT NULL DEFAULT '[]',
    kiosk_token_hash TEXT NOT NULL DEFAULT '',
    kiosk_token_hint TEXT NOT NULL DEFAULT '',
    kiosk_created_at TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE INDEX wallboards_department ON wallboards (department_id);

CREATE INDEX wallboards_kiosk ON wallboards (kiosk_token_hint);

INSERT INTO feature_codes (feature, code, enabled, updated_at) VALUES
    ('monitor.listen', '*80', 1, '2026-12-06T00:00:00.000Z'),
    ('monitor.whisper', '*81', 1, '2026-12-06T00:00:00.000Z'),
    ('monitor.barge', '*82', 1, '2026-12-06T00:00:00.000Z');
