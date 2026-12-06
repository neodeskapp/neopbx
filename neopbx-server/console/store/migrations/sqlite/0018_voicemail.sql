-- Voicemail (package voicemail, docs/voicemail.md): boxes, their members,
-- greetings and messages. The recordings are files in the media folder;
-- the rows name them relative to it. Times are RFC 3339 text in UTC.

-- A box. kind 'extension' is the box of one extension (extension_id), made
-- when the server first needs it; an extension that is deleted leaves its
-- box without one, and the server removes it with its files. kind 'shared'
-- is a box with a number of its own in the number space, for a group or a
-- department. pin_hash is HMAC-SHA256 under a key made from the server
-- secret, never the PIN. take_unanswered sends calls the extension does not
-- answer (no forwarding rule took them) to the box.
CREATE TABLE voicemail_boxes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    kind TEXT NOT NULL,
    department_id INTEGER NOT NULL REFERENCES departments (id),
    extension_id INTEGER REFERENCES extensions (id) ON DELETE SET NULL,
    name TEXT NOT NULL DEFAULT '',
    enabled INTEGER NOT NULL DEFAULT 1,
    take_unanswered INTEGER NOT NULL DEFAULT 1,
    pin_hash TEXT NOT NULL DEFAULT '',
    pin_failures INTEGER NOT NULL DEFAULT 0,
    locked_until TEXT,
    skip_pin_own_device INTEGER NOT NULL DEFAULT 1,
    play_caller_id INTEGER NOT NULL DEFAULT 1,
    play_received_at INTEGER NOT NULL DEFAULT 1,
    language TEXT NOT NULL DEFAULT '',
    temporary_greeting INTEGER NOT NULL DEFAULT 0,
    temporary_until TEXT,
    delivery TEXT NOT NULL DEFAULT 'notify',
    mail_address TEXT NOT NULL DEFAULT '',
    operator_kind TEXT NOT NULL DEFAULT '',
    operator_id TEXT NOT NULL DEFAULT '',
    max_messages INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX voicemail_boxes_extension ON voicemail_boxes (extension_id) WHERE extension_id IS NOT NULL;

CREATE INDEX voicemail_boxes_department ON voicemail_boxes (department_id);

-- The extensions that listen to a shared box and see its lamp.
CREATE TABLE voicemail_box_members (
    box_id INTEGER NOT NULL REFERENCES voicemail_boxes (id) ON DELETE CASCADE,
    extension_id INTEGER NOT NULL REFERENCES extensions (id) ON DELETE CASCADE,
    PRIMARY KEY (box_id, extension_id)
);

CREATE INDEX voicemail_box_members_extension ON voicemail_box_members (extension_id);

-- One greeting per box and kind (unavailable, busy, temporary, name).
-- folder holds sound.<format> for every format Asterisk plays and the
-- original as it came (original.wav or original.mp3).
CREATE TABLE voicemail_greetings (
    box_id INTEGER NOT NULL REFERENCES voicemail_boxes (id) ON DELETE CASCADE,
    kind TEXT NOT NULL,
    folder TEXT NOT NULL,
    original TEXT NOT NULL,
    source TEXT NOT NULL,
    duration_ms INTEGER NOT NULL,
    created_by INTEGER REFERENCES accounts (id) ON DELETE SET NULL,
    created_at TEXT NOT NULL,
    PRIMARY KEY (box_id, kind)
);

-- A message. file is its recording (voicemail/messages/<box>/<name>.wav),
-- 16-bit PCM WAV that Asterisk and browsers play. heard_at is NULL while
-- the message is new. transcript and transcript_status are filled by the
-- speech part.
CREATE TABLE voicemail_messages (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    box_id INTEGER NOT NULL REFERENCES voicemail_boxes (id) ON DELETE CASCADE,
    call_id TEXT NOT NULL DEFAULT '',
    caller_number TEXT NOT NULL DEFAULT '',
    caller_name TEXT NOT NULL DEFAULT '',
    caller_extension_id INTEGER REFERENCES extensions (id) ON DELETE SET NULL,
    received_at TEXT NOT NULL,
    duration_ms INTEGER NOT NULL,
    size_bytes INTEGER NOT NULL,
    file TEXT NOT NULL,
    heard_at TEXT,
    heard_by INTEGER REFERENCES accounts (id) ON DELETE SET NULL,
    forwarded_from_box_id INTEGER REFERENCES voicemail_boxes (id) ON DELETE SET NULL,
    transcript TEXT,
    transcript_status TEXT NOT NULL DEFAULT ''
);

CREATE INDEX voicemail_messages_box ON voicemail_messages (box_id, received_at);

CREATE INDEX voicemail_messages_received ON voicemail_messages (received_at);

-- The dial codes of voicemail: the menu, and leaving a message directly
-- with an extension's or a shared box's number after the code.
INSERT INTO feature_codes (feature, code, enabled, updated_at) VALUES
    ('voicemail.menu', '*97', 1, '2026-12-06T00:00:00.000Z'),
    ('voicemail.leave', '*4', 1, '2026-12-06T00:00:00.000Z');
