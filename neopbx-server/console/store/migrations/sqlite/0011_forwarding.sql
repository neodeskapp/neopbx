-- Statuses and forwarding rules (docs/forwarding.md): the status of each
-- extension, what each status does with a call, the forwarding exceptions,
-- the status schedule and the feature code table. Rows of an extension go
-- with it; the department comes from the extension.

-- The current status of an extension and its settings across statuses.
-- until_at ends a temporary status; revert_to is the status after it.
CREATE TABLE extension_status (
    extension_id INTEGER PRIMARY KEY NOT NULL REFERENCES extensions (id) ON DELETE CASCADE,
    status TEXT NOT NULL DEFAULT 'available',
    message TEXT NOT NULL DEFAULT '',
    until_at TEXT,
    revert_to TEXT NOT NULL DEFAULT '',
    mobile_number TEXT NOT NULL DEFAULT '',
    mobile_confirm INTEGER NOT NULL DEFAULT 0,
    custom_1_name TEXT NOT NULL DEFAULT '',
    custom_2_name TEXT NOT NULL DEFAULT '',
    changed_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

-- What one status does with a call. A status without a row has the
-- defaults of forwarding.DefaultProfile.
CREATE TABLE status_profiles (
    extension_id INTEGER NOT NULL REFERENCES extensions (id) ON DELETE CASCADE,
    status TEXT NOT NULL,
    no_answer_seconds INTEGER NOT NULL DEFAULT 0,
    ring_devices INTEGER NOT NULL DEFAULT 1,
    ring_mobile INTEGER NOT NULL DEFAULT 0,
    accept_multiple_calls INTEGER NOT NULL DEFAULT 1,
    push INTEGER NOT NULL DEFAULT 1,
    ignore_ring_group_calls INTEGER NOT NULL DEFAULT 0,
    queues TEXT NOT NULL DEFAULT 'keep',
    updated_at TEXT NOT NULL,
    PRIMARY KEY (extension_id, status)
);

-- Where a status sends calls on no answer, busy and not registered, for
-- internal and external callers. A missing row forwards nowhere.
CREATE TABLE status_forwards (
    extension_id INTEGER NOT NULL REFERENCES extensions (id) ON DELETE CASCADE,
    status TEXT NOT NULL,
    condition TEXT NOT NULL,
    caller TEXT NOT NULL,
    target_kind TEXT NOT NULL,
    target_id TEXT NOT NULL DEFAULT '',
    PRIMARY KEY (extension_id, status, condition, caller)
);

-- Exceptions come before the status rules, in position order. days holds
-- ISO weekdays separated by commas, empty for every day; from_time and
-- to_time are HH:MM, both empty for the whole day.
CREATE TABLE forward_exceptions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    extension_id INTEGER NOT NULL REFERENCES extensions (id) ON DELETE CASCADE,
    position INTEGER NOT NULL,
    name TEXT NOT NULL DEFAULT '',
    caller_pattern TEXT NOT NULL DEFAULT '',
    did TEXT NOT NULL DEFAULT '',
    days TEXT NOT NULL DEFAULT '',
    from_time TEXT NOT NULL DEFAULT '',
    to_time TEXT NOT NULL DEFAULT '',
    target_kind TEXT NOT NULL,
    target_id TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE INDEX forward_exceptions_extension ON forward_exceptions (extension_id, position);

-- Status changes at times of the week, in the zone of the extension's
-- department.
CREATE TABLE status_schedule (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    extension_id INTEGER NOT NULL REFERENCES extensions (id) ON DELETE CASCADE,
    days TEXT NOT NULL DEFAULT '',
    at_time TEXT NOT NULL,
    status TEXT NOT NULL,
    created_at TEXT NOT NULL
);

CREATE INDEX status_schedule_extension ON status_schedule (extension_id);

-- Dial codes: dialling code starts feature. Codes do not depend on the
-- country. Each feature adds its codes here in its own migration.
CREATE TABLE feature_codes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    feature TEXT NOT NULL,
    code TEXT NOT NULL,
    enabled INTEGER NOT NULL DEFAULT 1,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX feature_codes_feature ON feature_codes (feature);

CREATE UNIQUE INDEX feature_codes_code ON feature_codes (code);

INSERT INTO feature_codes (feature, code, enabled, updated_at) VALUES
    ('status.available', '*30', 1, '2026-12-05T00:00:00.000Z'),
    ('status.away', '*31', 1, '2026-12-05T00:00:00.000Z'),
    ('status.dnd', '*32', 1, '2026-12-05T00:00:00.000Z'),
    ('status.custom_1', '*33', 1, '2026-12-05T00:00:00.000Z'),
    ('status.custom_2', '*34', 1, '2026-12-05T00:00:00.000Z'),
    ('status.dnd_toggle', '*35', 1, '2026-12-05T00:00:00.000Z'),
    ('pickup', '*20*', 1, '2026-12-05T00:00:00.000Z');
