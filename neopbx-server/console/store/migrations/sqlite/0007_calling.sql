-- Core calling (docs/calling.md): the number space, extensions and their
-- devices, trunks with their departments, DIDs, inbound and outbound rules,
-- blocked numbers, refused ranges, emergency settings per department and
-- the call journal. Times are RFC 3339 text in UTC.

-- Every dialable internal number, with what owns it. Extensions take
-- their numbers here; ring groups, queues, IVR menus, parking and
-- conference rooms will too, so two things never share a number.
CREATE TABLE numbers (
    number TEXT PRIMARY KEY NOT NULL,
    kind TEXT NOT NULL,
    owner_id INTEGER NOT NULL,
    department_id INTEGER NOT NULL REFERENCES departments (id),
    created_at TEXT NOT NULL
);

CREATE UNIQUE INDEX numbers_owner ON numbers (kind, owner_id);

CREATE INDEX numbers_department ON numbers (department_id);

-- Extensions. A person has at most one; an extension belongs to one
-- department and optionally to one account.
CREATE TABLE extensions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    number TEXT NOT NULL,
    department_id INTEGER NOT NULL REFERENCES departments (id),
    account_id INTEGER REFERENCES accounts (id) ON DELETE SET NULL,
    name TEXT NOT NULL,
    enabled INTEGER NOT NULL DEFAULT 1,
    outbound_caller_id TEXT NOT NULL DEFAULT '',
    emergency_caller_id TEXT NOT NULL DEFAULT '',
    outbound_calls TEXT NOT NULL DEFAULT 'all',
    ring_seconds INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX extensions_number ON extensions (number);

CREATE UNIQUE INDEX extensions_account ON extensions (account_id) WHERE account_id IS NOT NULL;

CREATE INDEX extensions_department ON extensions (department_id);

-- Devices of an extension: each one is a PJSIP endpoint dev-<id> with its
-- own credentials. sip_password is sealed with the server secret.
-- credential_expires_at is for the short-lived credentials of web and app
-- devices; NULL means the password does not expire.
CREATE TABLE devices (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    extension_id INTEGER NOT NULL REFERENCES extensions (id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    kind TEXT NOT NULL,
    transport TEXT NOT NULL DEFAULT 'udp',
    sip_password TEXT NOT NULL,
    credential_expires_at TEXT,
    emergency_caller_id TEXT NOT NULL DEFAULT '',
    enabled INTEGER NOT NULL DEFAULT 1,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE INDEX devices_extension ON devices (extension_id);

-- Trunks belong to the server. template_id is a provider template, ''
-- for a generic trunk; inputs holds the admin's inputs without the
-- password, settings the generic trunk's fields and overrides, both JSON.
-- password is sealed with the server secret.
CREATE TABLE trunks (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    template_id TEXT NOT NULL DEFAULT '',
    variant TEXT NOT NULL DEFAULT '',
    transport TEXT NOT NULL DEFAULT '',
    enabled INTEGER NOT NULL DEFAULT 1,
    inputs TEXT NOT NULL DEFAULT '{}',
    settings TEXT NOT NULL DEFAULT '{}',
    password TEXT NOT NULL DEFAULT '',
    main_number TEXT NOT NULL DEFAULT '',
    call_limit INTEGER NOT NULL DEFAULT 0,
    inbound INTEGER NOT NULL DEFAULT 1,
    outbound INTEGER NOT NULL DEFAULT 1,
    default_destination_kind TEXT NOT NULL DEFAULT '',
    default_destination_id TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX trunks_name ON trunks (lower(name));

-- Which departments may use a trunk, with how many calls at once (0 for
-- no limit of their own).
CREATE TABLE trunk_departments (
    trunk_id INTEGER NOT NULL REFERENCES trunks (id) ON DELETE CASCADE,
    department_id INTEGER NOT NULL REFERENCES departments (id) ON DELETE CASCADE,
    call_limit INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL,
    PRIMARY KEY (trunk_id, department_id)
);

CREATE INDEX trunk_departments_department ON trunk_departments (department_id);

-- The provider's numbers (E.164), each on a trunk and owned by a
-- department, pointing at a destination.
CREATE TABLE dids (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    number TEXT NOT NULL,
    trunk_id INTEGER NOT NULL REFERENCES trunks (id),
    department_id INTEGER NOT NULL REFERENCES departments (id),
    name TEXT NOT NULL DEFAULT '',
    destination_kind TEXT NOT NULL DEFAULT '',
    destination_id TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX dids_number ON dids (number);

CREATE INDEX dids_department ON dids (department_id);

CREATE INDEX dids_trunk ON dids (trunk_id);

-- Inbound rules refine a DID by the caller's number. schedule_id is the
-- office hours a rule follows (phase 3); '' for always.
CREATE TABLE inbound_rules (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    did_id INTEGER NOT NULL REFERENCES dids (id) ON DELETE CASCADE,
    department_id INTEGER NOT NULL REFERENCES departments (id),
    position INTEGER NOT NULL DEFAULT 0,
    name TEXT NOT NULL DEFAULT '',
    caller_pattern TEXT NOT NULL,
    schedule_id TEXT NOT NULL DEFAULT '',
    destination_kind TEXT NOT NULL,
    destination_id TEXT NOT NULL,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE INDEX inbound_rules_did ON inbound_rules (did_id);

CREATE INDEX inbound_rules_department ON inbound_rules (department_id);

-- Outbound rules, tried by position. department_id NULL is a rule for
-- the whole server; otherwise the rule applies to calls from that
-- department only. trunk_ids is a JSON array of trunk ids in order.
CREATE TABLE outbound_rules (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    department_id INTEGER REFERENCES departments (id) ON DELETE CASCADE,
    position INTEGER NOT NULL DEFAULT 0,
    name TEXT NOT NULL,
    prefix TEXT NOT NULL DEFAULT '',
    min_length INTEGER NOT NULL DEFAULT 0,
    max_length INTEGER NOT NULL DEFAULT 0,
    extensions TEXT NOT NULL DEFAULT '',
    strip_digits INTEGER NOT NULL DEFAULT 0,
    prepend TEXT NOT NULL DEFAULT '',
    trunk_ids TEXT NOT NULL DEFAULT '[]',
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE INDEX outbound_rules_department ON outbound_rules (department_id);

-- Numbers that may not call in or be called. department_id NULL blocks
-- for the whole server.
CREATE TABLE blocked_numbers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    department_id INTEGER REFERENCES departments (id) ON DELETE CASCADE,
    pattern TEXT NOT NULL,
    direction TEXT NOT NULL,
    note TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL
);

CREATE INDEX blocked_numbers_department ON blocked_numbers (department_id);

-- Number ranges no outbound call may reach (premium rate and the like),
-- as E.164 prefixes. The country file's defaults are added once.
CREATE TABLE refused_ranges (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    prefix TEXT NOT NULL,
    note TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL
);

CREATE UNIQUE INDEX refused_ranges_prefix ON refused_ranges (prefix);

-- A department's own emergency trunk and caller ID; empty fields take
-- the server's.
CREATE TABLE department_emergency (
    department_id INTEGER PRIMARY KEY NOT NULL REFERENCES departments (id) ON DELETE CASCADE,
    trunk_id INTEGER REFERENCES trunks (id) ON DELETE SET NULL,
    caller_id TEXT NOT NULL DEFAULT '',
    updated_at TEXT NOT NULL
);

-- The call journal: one row per call, its legs and its segments. The
-- engine writes them; department_id scopes who may read a call.
CREATE TABLE calls (
    id TEXT PRIMARY KEY NOT NULL,
    department_id INTEGER NOT NULL,
    direction TEXT NOT NULL,
    from_number TEXT NOT NULL DEFAULT '',
    from_name TEXT NOT NULL DEFAULT '',
    from_extension_id TEXT NOT NULL DEFAULT '',
    from_device_id TEXT NOT NULL DEFAULT '',
    to_number TEXT NOT NULL DEFAULT '',
    to_name TEXT NOT NULL DEFAULT '',
    to_extension_id TEXT NOT NULL DEFAULT '',
    answered_extension_id TEXT NOT NULL DEFAULT '',
    answered_device_id TEXT NOT NULL DEFAULT '',
    trunk_id TEXT NOT NULL DEFAULT '',
    did TEXT NOT NULL DEFAULT '',
    outbound_rule_id TEXT NOT NULL DEFAULT '',
    caller_id_received TEXT NOT NULL DEFAULT '',
    caller_id_presented TEXT NOT NULL DEFAULT '',
    anonymous INTEGER NOT NULL DEFAULT 0,
    emergency INTEGER NOT NULL DEFAULT 0,
    started_at TEXT NOT NULL,
    answered_at TEXT,
    ended_at TEXT,
    ring_ms INTEGER NOT NULL DEFAULT 0,
    talk_ms INTEGER NOT NULL DEFAULT 0,
    outcome TEXT NOT NULL DEFAULT '',
    ended_by TEXT NOT NULL DEFAULT '',
    cause INTEGER NOT NULL DEFAULT 0
);

CREATE INDEX calls_started ON calls (started_at);

CREATE INDEX calls_department ON calls (department_id, started_at);

CREATE TABLE call_legs (
    call_id TEXT NOT NULL REFERENCES calls (id) ON DELETE CASCADE,
    position INTEGER NOT NULL,
    channel_id TEXT NOT NULL,
    role TEXT NOT NULL,
    extension_id TEXT NOT NULL DEFAULT '',
    device_id TEXT NOT NULL DEFAULT '',
    trunk_id TEXT NOT NULL DEFAULT '',
    number TEXT NOT NULL DEFAULT '',
    started_at TEXT NOT NULL,
    ringing_at TEXT,
    answered_at TEXT,
    ended_at TEXT,
    result TEXT NOT NULL DEFAULT '',
    cause INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (call_id, position)
);

CREATE TABLE call_segments (
    call_id TEXT NOT NULL REFERENCES calls (id) ON DELETE CASCADE,
    position INTEGER NOT NULL,
    kind TEXT NOT NULL,
    extension_id TEXT NOT NULL DEFAULT '',
    device_id TEXT NOT NULL DEFAULT '',
    trunk_id TEXT NOT NULL DEFAULT '',
    started_at TEXT NOT NULL,
    ended_at TEXT,
    duration_ms INTEGER NOT NULL DEFAULT 0,
    result TEXT NOT NULL DEFAULT '',
    PRIMARY KEY (call_id, position)
);
