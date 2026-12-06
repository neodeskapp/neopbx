-- Fax (docs/fax.md): fax boxes and who reads them, the faxes received and
-- sent, and the DIDs that listen for fax machines on voice calls. Times
-- are RFC 3339 text in UTC.

-- A fax box is where faxes arrive and what they go out from. kind says
-- who reads it: 'user' (the account of extension_id), 'department' (every
-- member of the department) or 'shared' (the accounts in
-- fax_box_members). number is its internal number in the number space,
-- '' for none. fax_number is the outside number senders know (E.164,
-- usually a DID that points at the box): it is the caller ID of faxes sent
-- from the box and their station id when station_id is empty. Received
-- faxes go as PDF to the addresses of mail_to and, with mail_members, to
-- the people who read the box.
CREATE TABLE fax_boxes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    department_id INTEGER NOT NULL REFERENCES departments (id),
    name TEXT NOT NULL,
    kind TEXT NOT NULL,
    extension_id INTEGER REFERENCES extensions (id) ON DELETE SET NULL,
    number TEXT NOT NULL DEFAULT '',
    fax_number TEXT NOT NULL DEFAULT '',
    station_id TEXT NOT NULL DEFAULT '',
    header TEXT NOT NULL DEFAULT '',
    mail_to TEXT NOT NULL DEFAULT '',
    mail_members INTEGER NOT NULL DEFAULT 1,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE INDEX fax_boxes_department ON fax_boxes (department_id);
CREATE INDEX fax_boxes_extension ON fax_boxes (extension_id);

CREATE TABLE fax_box_members (
    box_id INTEGER NOT NULL REFERENCES fax_boxes (id) ON DELETE CASCADE,
    account_id INTEGER NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    PRIMARY KEY (box_id, account_id)
);

CREATE INDEX fax_box_members_account ON fax_box_members (account_id);

-- One fax, received ('in') or sent ('out'). status: 'receiving',
-- 'received' or 'failed' for faxes in; 'queued', 'sending', 'sent',
-- 'failed' or 'cancelled' for faxes out. file is the fax's folder in the
-- media folder (fax.pdf, and fax.tif while a fax waits to be sent),
-- file_bytes the PDF's size. error is a code ('busy', 'no_answer',
-- 'fax_failed', ...), detail the words of res_fax. A fax out is tried up
-- to max_attempts times; next_attempt_at is when it goes next.
CREATE TABLE faxes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    box_id INTEGER NOT NULL REFERENCES fax_boxes (id) ON DELETE CASCADE,
    department_id INTEGER NOT NULL REFERENCES departments (id),
    direction TEXT NOT NULL,
    status TEXT NOT NULL,
    remote_number TEXT NOT NULL DEFAULT '',
    remote_name TEXT NOT NULL DEFAULT '',
    remote_station_id TEXT NOT NULL DEFAULT '',
    subject TEXT NOT NULL DEFAULT '',
    pages INTEGER NOT NULL DEFAULT 0,
    rate_bps INTEGER NOT NULL DEFAULT 0,
    ecm INTEGER NOT NULL DEFAULT 0,
    t38 INTEGER NOT NULL DEFAULT 0,
    error TEXT NOT NULL DEFAULT '',
    detail TEXT NOT NULL DEFAULT '',
    call_id TEXT NOT NULL DEFAULT '',
    file TEXT NOT NULL DEFAULT '',
    file_bytes INTEGER NOT NULL DEFAULT 0,
    cover INTEGER NOT NULL DEFAULT 0,
    attempts INTEGER NOT NULL DEFAULT 0,
    max_attempts INTEGER NOT NULL DEFAULT 1,
    next_attempt_at TEXT,
    sent_by INTEGER REFERENCES accounts (id) ON DELETE SET NULL,
    read_at TEXT,
    created_at TEXT NOT NULL,
    started_at TEXT,
    finished_at TEXT
);

CREATE INDEX faxes_box ON faxes (box_id, created_at);
CREATE INDEX faxes_department ON faxes (department_id);
CREATE INDEX faxes_queue ON faxes (status, next_attempt_at);
CREATE INDEX faxes_created ON faxes (created_at);

-- A DID whose calls are checked for a fax machine's calling tone first:
-- a fax goes to box_id, everything else to the DID's own destination.
CREATE TABLE fax_detection (
    did_id INTEGER PRIMARY KEY NOT NULL REFERENCES dids (id) ON DELETE CASCADE,
    box_id INTEGER NOT NULL REFERENCES fax_boxes (id) ON DELETE CASCADE,
    updated_at TEXT NOT NULL
);

CREATE INDEX fax_detection_box ON fax_detection (box_id);
