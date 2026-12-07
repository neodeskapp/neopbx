CREATE TABLE mobile_push_devices (
    device_id BIGINT PRIMARY KEY REFERENCES devices (id) ON DELETE CASCADE,
    session_id BIGINT NOT NULL REFERENCES sessions (id) ON DELETE CASCADE,
    credential_hash TEXT NOT NULL
);

CREATE INDEX mobile_push_devices_session ON mobile_push_devices (session_id);

CREATE TABLE mobile_push_tokens (
    device_id BIGINT NOT NULL REFERENCES mobile_push_devices (device_id) ON DELETE CASCADE,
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
    device_id BIGINT NOT NULL REFERENCES mobile_push_devices (device_id) ON DELETE CASCADE,
    session_id BIGINT NOT NULL REFERENCES sessions (id) ON DELETE CASCADE,
    kind TEXT NOT NULL,
    item_id TEXT NOT NULL,
    state TEXT NOT NULL,
    boot_id TEXT NOT NULL,
    from_name TEXT NOT NULL DEFAULT '',
    from_number TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL
);

CREATE INDEX mobile_push_pending_device ON mobile_push_pending (device_id, created_at);
CREATE INDEX mobile_push_pending_age ON mobile_push_pending (created_at);
