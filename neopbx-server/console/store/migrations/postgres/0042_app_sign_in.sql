ALTER TABLE accounts ADD COLUMN app_auth_version INTEGER NOT NULL DEFAULT 0;
ALTER TABLE sign_in_challenges ADD COLUMN app_binding TEXT NOT NULL DEFAULT '';
ALTER TABLE sign_in_challenges ADD COLUMN app_auth_version INTEGER NOT NULL DEFAULT 0;

CREATE TABLE app_sessions (
    id TEXT PRIMARY KEY NOT NULL,
    account_id BIGINT NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    kind TEXT NOT NULL,
    thumbprint TEXT NOT NULL,
    access_hash TEXT NOT NULL UNIQUE,
    access_used INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL,
    last_used_at TIMESTAMPTZ NOT NULL,
    access_expires_at TIMESTAMPTZ NOT NULL,
    expires_at TIMESTAMPTZ NOT NULL,
    step_up_at TIMESTAMPTZ,
    UNIQUE (account_id, thumbprint)
);
CREATE INDEX app_sessions_expiry ON app_sessions (expires_at);

CREATE TABLE app_refresh_tokens (
    hash TEXT PRIMARY KEY NOT NULL,
    session_id TEXT NOT NULL REFERENCES app_sessions (id) ON DELETE CASCADE,
    spent INTEGER NOT NULL DEFAULT 0,
    spent_at TIMESTAMPTZ,
    replaced_by TEXT
);
CREATE INDEX app_refresh_tokens_session ON app_refresh_tokens (session_id);

CREATE TABLE app_proofs (
    id TEXT PRIMARY KEY NOT NULL,
    seen_at TIMESTAMPTZ NOT NULL
);
CREATE INDEX app_proofs_seen ON app_proofs (seen_at);

CREATE TABLE app_grants (
    hash TEXT PRIMARY KEY NOT NULL,
    purpose TEXT NOT NULL,
    account_id BIGINT REFERENCES accounts (id) ON DELETE CASCADE,
    auth_version INTEGER NOT NULL DEFAULT 0,
    data TEXT NOT NULL,
    expires_at TIMESTAMPTZ NOT NULL
);
CREATE INDEX app_grants_account ON app_grants (account_id);
CREATE INDEX app_grants_expiry ON app_grants (expires_at);

ALTER TABLE devices ADD COLUMN app_session_id TEXT REFERENCES app_sessions (id) ON DELETE CASCADE;
CREATE UNIQUE INDEX devices_app_session ON devices (app_session_id);

ALTER TABLE mobile_push_devices
    ALTER COLUMN session_id DROP NOT NULL,
    ADD COLUMN app_session_id TEXT REFERENCES app_sessions (id) ON DELETE CASCADE,
    ADD CONSTRAINT mobile_push_devices_owner CHECK ((session_id IS NOT NULL) <> (app_session_id IS NOT NULL));
CREATE INDEX mobile_push_devices_app_session ON mobile_push_devices (app_session_id);

ALTER TABLE mobile_push_pending
    ALTER COLUMN session_id DROP NOT NULL,
    ADD COLUMN app_session_id TEXT REFERENCES app_sessions (id) ON DELETE CASCADE,
    ADD CONSTRAINT mobile_push_pending_owner CHECK ((session_id IS NOT NULL) <> (app_session_id IS NOT NULL));
