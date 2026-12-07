ALTER TABLE accounts ADD COLUMN app_auth_version INTEGER NOT NULL DEFAULT 0;
ALTER TABLE sign_in_challenges ADD COLUMN app_binding TEXT NOT NULL DEFAULT '';
ALTER TABLE sign_in_challenges ADD COLUMN app_auth_version INTEGER NOT NULL DEFAULT 0;

CREATE TABLE app_sessions (
    id TEXT PRIMARY KEY NOT NULL,
    account_id INTEGER NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    kind TEXT NOT NULL,
    thumbprint TEXT NOT NULL,
    access_hash TEXT NOT NULL UNIQUE,
    access_used INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL,
    last_used_at TEXT NOT NULL,
    access_expires_at TEXT NOT NULL,
    expires_at TEXT NOT NULL,
    step_up_at TEXT,
    UNIQUE (account_id, thumbprint)
);
CREATE INDEX app_sessions_expiry ON app_sessions (expires_at);

CREATE TABLE app_refresh_tokens (
    hash TEXT PRIMARY KEY NOT NULL,
    session_id TEXT NOT NULL REFERENCES app_sessions (id) ON DELETE CASCADE,
    spent INTEGER NOT NULL DEFAULT 0,
    spent_at TEXT,
    replaced_by TEXT
);
CREATE INDEX app_refresh_tokens_session ON app_refresh_tokens (session_id);

CREATE TABLE app_proofs (
    id TEXT PRIMARY KEY NOT NULL,
    seen_at TEXT NOT NULL
);
CREATE INDEX app_proofs_seen ON app_proofs (seen_at);

CREATE TABLE app_grants (
    hash TEXT PRIMARY KEY NOT NULL,
    purpose TEXT NOT NULL,
    account_id INTEGER REFERENCES accounts (id) ON DELETE CASCADE,
    auth_version INTEGER NOT NULL DEFAULT 0,
    data TEXT NOT NULL,
    expires_at TEXT NOT NULL
);
CREATE INDEX app_grants_account ON app_grants (account_id);
CREATE INDEX app_grants_expiry ON app_grants (expires_at);

ALTER TABLE devices ADD COLUMN app_session_id TEXT REFERENCES app_sessions (id) ON DELETE CASCADE;
CREATE UNIQUE INDEX devices_app_session ON devices (app_session_id);

CREATE TEMP TABLE _mpd AS SELECT device_id, session_id, credential_hash FROM mobile_push_devices;
CREATE TEMP TABLE _mpt AS SELECT device_id, platform, kind, app_version, app_id, sealed_token, token_hash FROM mobile_push_tokens;
CREATE TEMP TABLE _mpp AS SELECT handle, device_id, session_id, kind, item_id, state, boot_id, from_name, from_number, created_at FROM mobile_push_pending;

DROP TABLE mobile_push_pending;
DROP TABLE mobile_push_tokens;
DROP TABLE mobile_push_devices;

CREATE TABLE mobile_push_devices (
    device_id INTEGER PRIMARY KEY REFERENCES devices (id) ON DELETE CASCADE,
    session_id INTEGER REFERENCES sessions (id) ON DELETE CASCADE,
    app_session_id TEXT REFERENCES app_sessions (id) ON DELETE CASCADE,
    credential_hash TEXT NOT NULL,
    CHECK ((session_id IS NOT NULL) <> (app_session_id IS NOT NULL))
);

CREATE TABLE mobile_push_tokens (
    device_id INTEGER NOT NULL REFERENCES mobile_push_devices (device_id) ON DELETE CASCADE,
    platform TEXT NOT NULL,
    kind TEXT NOT NULL,
    app_version TEXT NOT NULL,
    app_id TEXT NOT NULL,
    sealed_token TEXT NOT NULL,
    token_hash TEXT NOT NULL,
    PRIMARY KEY (device_id, platform),
    UNIQUE (platform, token_hash)
);

CREATE TABLE mobile_push_pending (
    handle TEXT PRIMARY KEY,
    device_id INTEGER NOT NULL REFERENCES mobile_push_devices (device_id) ON DELETE CASCADE,
    session_id INTEGER REFERENCES sessions (id) ON DELETE CASCADE,
    app_session_id TEXT REFERENCES app_sessions (id) ON DELETE CASCADE,
    kind TEXT NOT NULL,
    item_id TEXT NOT NULL,
    state TEXT NOT NULL,
    boot_id TEXT NOT NULL,
    from_name TEXT NOT NULL DEFAULT '',
    from_number TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    CHECK ((session_id IS NOT NULL) <> (app_session_id IS NOT NULL))
);

INSERT INTO mobile_push_devices (device_id, session_id, credential_hash)
SELECT device_id, session_id, credential_hash FROM _mpd;
INSERT INTO mobile_push_tokens (device_id, platform, kind, app_version, app_id, sealed_token, token_hash)
SELECT device_id, platform, kind, app_version, app_id, sealed_token, token_hash FROM _mpt;
INSERT INTO mobile_push_pending (handle, device_id, session_id, kind, item_id, state, boot_id, from_name, from_number, created_at)
SELECT handle, device_id, session_id, kind, item_id, state, boot_id, from_name, from_number, created_at FROM _mpp;

DROP TABLE _mpp;
DROP TABLE _mpt;
DROP TABLE _mpd;

CREATE INDEX mobile_push_devices_session ON mobile_push_devices (session_id);
CREATE INDEX mobile_push_devices_app_session ON mobile_push_devices (app_session_id);
CREATE INDEX mobile_push_pending_device ON mobile_push_pending (device_id, created_at);
CREATE INDEX mobile_push_pending_age ON mobile_push_pending (created_at);
