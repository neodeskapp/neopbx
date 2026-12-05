-- Departments. Every server has at least one, the default department this
-- migration makes. In multi-company mode each department is a company of
-- its own (docs/accounts.md). Times are RFC 3339 text in UTC.
CREATE TABLE departments (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    is_default INTEGER NOT NULL DEFAULT 0,
    language TEXT NOT NULL DEFAULT '',
    time_zone TEXT NOT NULL DEFAULT '',
    published INTEGER NOT NULL DEFAULT 0,
    number_range_start TEXT NOT NULL DEFAULT '',
    number_range_end TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX departments_name ON departments (lower(name));

CREATE UNIQUE INDEX departments_one_default ON departments (is_default) WHERE is_default = 1;

INSERT INTO departments (name, is_default, created_at, updated_at)
    VALUES ('Main', 1, '2026-12-05T00:00:00.000Z', '2026-12-05T00:00:00.000Z');

-- Roles an admin made, besides the built-in ones. base_role is the
-- built-in role whose rank and ceiling the role has.
CREATE TABLE custom_roles (
    key TEXT PRIMARY KEY NOT NULL,
    name TEXT NOT NULL,
    description TEXT NOT NULL DEFAULT '',
    base_role TEXT NOT NULL,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

-- A role's permissions that differ from its defaults: granted 1 adds one,
-- 0 takes one away. A custom role's permissions are all rows with 1.
CREATE TABLE role_permissions (
    role TEXT NOT NULL,
    permission TEXT NOT NULL,
    granted INTEGER NOT NULL,
    PRIMARY KEY (role, permission)
);

-- The accounts of the people who use the server.
CREATE TABLE accounts (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username TEXT NOT NULL,
    email TEXT NOT NULL DEFAULT '',
    first_name TEXT NOT NULL DEFAULT '',
    last_name TEXT NOT NULL DEFAULT '',
    language TEXT NOT NULL DEFAULT '',
    time_zone TEXT NOT NULL DEFAULT '',
    formats TEXT NOT NULL DEFAULT '',
    clock TEXT NOT NULL DEFAULT '',
    status TEXT NOT NULL DEFAULT 'active',
    identity_source TEXT NOT NULL DEFAULT 'local',
    external_id TEXT NOT NULL DEFAULT '',
    system_role TEXT NOT NULL DEFAULT '',
    password_hash TEXT NOT NULL DEFAULT '',
    password_changed_at TEXT,
    second_factor TEXT NOT NULL DEFAULT '',
    totp_secret TEXT NOT NULL DEFAULT '',
    totp_pending_secret TEXT NOT NULL DEFAULT '',
    totp_last_step INTEGER NOT NULL DEFAULT 0,
    recovery_codes TEXT NOT NULL DEFAULT '',
    accessibility TEXT NOT NULL DEFAULT '',
    last_sign_in_at TEXT,
    last_sign_in_ip TEXT NOT NULL DEFAULT '',
    disabled_at TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX accounts_username ON accounts (username);

-- An account's place in a department, with its role there.
CREATE TABLE memberships (
    account_id INTEGER NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    department_id INTEGER NOT NULL REFERENCES departments (id),
    role TEXT NOT NULL,
    created_at TEXT NOT NULL,
    PRIMARY KEY (account_id, department_id)
);

CREATE INDEX memberships_department ON memberships (department_id);

-- Panel access: a level (none, read, write) per console section for a
-- role (subject role:<key>) or an account (account:<id>).
CREATE TABLE panel_access (
    subject TEXT NOT NULL,
    section TEXT NOT NULL,
    level TEXT NOT NULL,
    PRIMARY KEY (subject, section)
);

-- Browser sessions. token_hash is the SHA-256 of the cookie's value.
CREATE TABLE sessions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    token_hash TEXT NOT NULL,
    account_id INTEGER NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    created_at TEXT NOT NULL,
    last_seen_at TEXT NOT NULL,
    expires_at TEXT NOT NULL,
    remember INTEGER NOT NULL DEFAULT 0,
    ip TEXT NOT NULL DEFAULT '',
    user_agent TEXT NOT NULL DEFAULT '',
    must_enrol INTEGER NOT NULL DEFAULT 0,
    step_up_at TEXT,
    impersonating_id INTEGER REFERENCES accounts (id) ON DELETE SET NULL,
    impersonation_reason TEXT NOT NULL DEFAULT '',
    impersonation_started_at TEXT,
    impersonation_expires_at TEXT,
    impersonation_extended INTEGER NOT NULL DEFAULT 0
);

CREATE UNIQUE INDEX sessions_token ON sessions (token_hash);

CREATE INDEX sessions_account ON sessions (account_id);

CREATE INDEX sessions_expires ON sessions (expires_at);

-- The step between a right password and the second factor.
CREATE TABLE sign_in_challenges (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    token_hash TEXT NOT NULL,
    account_id INTEGER NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    remember INTEGER NOT NULL DEFAULT 0,
    attempts INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL,
    expires_at TEXT NOT NULL
);

CREATE UNIQUE INDEX sign_in_challenges_token ON sign_in_challenges (token_hash);

-- Sign-in attempts, for the lockout per account and address.
CREATE TABLE sign_in_attempts (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username TEXT NOT NULL,
    ip TEXT NOT NULL,
    success INTEGER NOT NULL,
    at TEXT NOT NULL
);

CREATE INDEX sign_in_attempts_account ON sign_in_attempts (username, ip, at);

CREATE INDEX sign_in_attempts_ip ON sign_in_attempts (ip, at);

-- API tokens (npt_<public_id>_<secret>); token_hash is the SHA-256 of the
-- whole token.
CREATE TABLE api_tokens (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    public_id TEXT NOT NULL,
    token_hash TEXT NOT NULL,
    account_id INTEGER NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    full_access INTEGER NOT NULL DEFAULT 0,
    permissions TEXT NOT NULL DEFAULT '[]',
    read_only INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL,
    expires_at TEXT,
    last_used_at TEXT,
    last_used_ip TEXT NOT NULL DEFAULT '',
    revoked_at TEXT
);

CREATE UNIQUE INDEX api_tokens_public_id ON api_tokens (public_id);

CREATE UNIQUE INDEX api_tokens_hash ON api_tokens (token_hash);

CREATE INDEX api_tokens_account ON api_tokens (account_id);

-- One-time links that set a password.
CREATE TABLE password_links (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    token_hash TEXT NOT NULL,
    account_id INTEGER NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    created_by INTEGER,
    created_at TEXT NOT NULL,
    expires_at TEXT NOT NULL,
    used_at TEXT
);

CREATE UNIQUE INDEX password_links_token ON password_links (token_hash);

-- What people and the server changed.
CREATE TABLE audit_log (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    at TEXT NOT NULL,
    actor_id INTEGER,
    actor_name TEXT NOT NULL DEFAULT '',
    impersonator_id INTEGER,
    impersonator_name TEXT NOT NULL DEFAULT '',
    via TEXT NOT NULL,
    ip TEXT NOT NULL DEFAULT '',
    action TEXT NOT NULL,
    target_type TEXT NOT NULL DEFAULT '',
    target_id TEXT NOT NULL DEFAULT '',
    department_id INTEGER,
    details TEXT NOT NULL DEFAULT '{}'
);

CREATE INDEX audit_log_at ON audit_log (at);

CREATE INDEX audit_log_action ON audit_log (action, at);

-- The first-run setup's one row: the second setup finds it and stops.
CREATE TABLE first_run (
    id INTEGER PRIMARY KEY NOT NULL,
    done_at TEXT NOT NULL
);
