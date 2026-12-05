-- Attack protection (docs/security.md): the address list, the address
-- feeds, the security events, the call limits of departments and the
-- accounts whose password breaks the password rules. Times are RFC 3339
-- text in UTC.

-- Allowed and blocked addresses: one address, a network in CIDR form or a
-- range. source says who made the entry: a person (manual), a command on
-- the server (local) or the automatic protection (sip_password,
-- sip_unknown_user, sip_bad_request, web_sign_in). An entry without
-- expires_at stays until it is deleted.
CREATE TABLE security_addresses (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    action TEXT NOT NULL,
    address TEXT NOT NULL,
    reason TEXT NOT NULL DEFAULT '',
    source TEXT NOT NULL,
    created_by_id INTEGER REFERENCES accounts (id) ON DELETE SET NULL,
    created_by_name TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    expires_at TEXT
);

CREATE UNIQUE INDEX security_addresses_action_address ON security_addresses (action, address);
CREATE INDEX security_addresses_expires ON security_addresses (expires_at);

-- Lists of addresses to block, fetched from an address the admin names.
CREATE TABLE security_feeds (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    url TEXT NOT NULL,
    enabled INTEGER NOT NULL DEFAULT 1,
    refresh_seconds INTEGER NOT NULL,
    fetched_at TEXT,
    last_error TEXT NOT NULL DEFAULT '',
    entry_count INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

-- The addresses of a feed's last good fetch.
CREATE TABLE security_feed_addresses (
    feed_id INTEGER NOT NULL REFERENCES security_feeds (id) ON DELETE CASCADE,
    address TEXT NOT NULL,
    PRIMARY KEY (feed_id, address)
);

-- What the protection saw and did: failed sign-ins and SIP requests over
-- a limit, blocks, feed fetches.
CREATE TABLE security_events (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    at TEXT NOT NULL,
    kind TEXT NOT NULL,
    service TEXT NOT NULL DEFAULT '',
    address TEXT NOT NULL DEFAULT '',
    username TEXT NOT NULL DEFAULT '',
    attempts INTEGER NOT NULL DEFAULT 0,
    entry_id INTEGER,
    feed_id INTEGER,
    detail TEXT NOT NULL DEFAULT ''
);

CREATE INDEX security_events_at ON security_events (at);

-- Limits of outside calls per department. A NULL takes the server's
-- value (server_config calllimits.*).
CREATE TABLE department_call_limits (
    department_id INTEGER PRIMARY KEY REFERENCES departments (id) ON DELETE CASCADE,
    allowed_countries TEXT,
    max_outbound_calls INTEGER,
    max_call_seconds INTEGER,
    daily_national_minutes INTEGER,
    daily_mobile_minutes INTEGER,
    daily_international_minutes INTEGER,
    updated_at TEXT NOT NULL
);

-- Accounts whose password broke the password rules when it was last
-- used. hash_digest is a SHA-256 of the stored password hash: a new
-- password makes the row stale without anyone removing it.
CREATE TABLE weak_passwords (
    account_id INTEGER PRIMARY KEY REFERENCES accounts (id) ON DELETE CASCADE,
    hash_digest TEXT NOT NULL,
    reasons TEXT NOT NULL,
    flagged_at TEXT NOT NULL
);
