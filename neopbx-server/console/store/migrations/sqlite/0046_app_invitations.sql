-- App invitations (docs/app-sign-in.md, Invitation): a one-time code an
-- admin hands to a person whose account never signed in and has no
-- password or passkey. The phone app redeems it for a session that can only
-- set the person's own password or passkey; a browser uses it to set the
-- password. secret_hash is the SHA-256 of the secret. state is open, used,
-- withdrawn or replaced; an open one past expires_at is expired.
-- expired_logged says the audit log has its expiry. used_via is app or
-- browser; used_ip and used_install say where it was used.
CREATE TABLE app_invitations (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    account_id INTEGER NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    secret_hash TEXT NOT NULL UNIQUE,
    state TEXT NOT NULL DEFAULT 'open',
    created_by INTEGER REFERENCES accounts (id) ON DELETE SET NULL,
    created_by_name TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    expires_at TEXT NOT NULL,
    mailed INTEGER NOT NULL DEFAULT 0,
    ended_at TEXT,
    expired_logged INTEGER NOT NULL DEFAULT 0,
    used_via TEXT NOT NULL DEFAULT '',
    used_ip TEXT NOT NULL DEFAULT '',
    used_install TEXT NOT NULL DEFAULT ''
);
CREATE INDEX app_invitations_account ON app_invitations (account_id, created_at);
CREATE INDEX app_invitations_open ON app_invitations (state, expires_at);

-- A session an invitation made can only set the person's own sign-in
-- until setup_required is 0.
ALTER TABLE app_sessions ADD COLUMN setup_required INTEGER NOT NULL DEFAULT 0;
