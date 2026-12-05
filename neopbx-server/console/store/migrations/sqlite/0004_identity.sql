-- Sign-in through identity providers (OpenID Connect) and a directory
-- (LDAP). The directory's settings are rows of server_config (ldap.*);
-- docs/identity.md describes both.

-- OpenID Connect providers. client_secret is sealed with the server's
-- secret. group_map is a JSON list of {group, role, department_id}.
CREATE TABLE oidc_providers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    enabled INTEGER NOT NULL DEFAULT 0,
    position INTEGER NOT NULL DEFAULT 0,
    issuer_url TEXT NOT NULL,
    client_id TEXT NOT NULL,
    client_secret TEXT NOT NULL DEFAULT '',
    scopes TEXT NOT NULL DEFAULT 'openid profile email',
    use_pkce INTEGER NOT NULL DEFAULT 1,
    authorization_url TEXT NOT NULL DEFAULT '',
    token_url TEXT NOT NULL DEFAULT '',
    userinfo_url TEXT NOT NULL DEFAULT '',
    jwks_url TEXT NOT NULL DEFAULT '',
    end_session_url TEXT NOT NULL DEFAULT '',
    allowed_networks TEXT NOT NULL DEFAULT '',
    claim_username TEXT NOT NULL DEFAULT 'preferred_username',
    claim_email TEXT NOT NULL DEFAULT 'email',
    claim_name TEXT NOT NULL DEFAULT 'name',
    claim_groups TEXT NOT NULL DEFAULT 'groups',
    auto_provision INTEGER NOT NULL DEFAULT 0,
    link_by_email INTEGER NOT NULL DEFAULT 0,
    default_department_id INTEGER,
    default_role TEXT NOT NULL DEFAULT 'user',
    group_map TEXT NOT NULL DEFAULT '[]',
    sign_out_at_provider INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX oidc_providers_name ON oidc_providers (lower(name));

-- Sign-ins through a provider that started and did not come back yet.
-- state_hash is the SHA-256 of the state; the browser holds the state in
-- a cookie. purpose is sign_in or step_up (then session_id is set).
CREATE TABLE oidc_sign_ins (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    state_hash TEXT NOT NULL,
    provider_id INTEGER NOT NULL REFERENCES oidc_providers (id) ON DELETE CASCADE,
    nonce TEXT NOT NULL,
    verifier TEXT NOT NULL DEFAULT '',
    purpose TEXT NOT NULL,
    session_id INTEGER REFERENCES sessions (id) ON DELETE CASCADE,
    return_to TEXT NOT NULL DEFAULT '/',
    redirect_uri TEXT NOT NULL,
    remember INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL,
    expires_at TEXT NOT NULL
);

CREATE UNIQUE INDEX oidc_sign_ins_state ON oidc_sign_ins (state_hash);

CREATE INDEX oidc_sign_ins_expires ON oidc_sign_ins (expires_at);

-- The provider an account signs in through (identity_source oidc); its
-- external_id is the provider's sub.
ALTER TABLE accounts ADD COLUMN identity_provider_id INTEGER;

CREATE UNIQUE INDEX accounts_external ON accounts (identity_source, identity_provider_id, external_id) WHERE external_id <> '';

-- The provider a session was signed in through, for its sign-out there.
ALTER TABLE sessions ADD COLUMN identity_provider_id INTEGER;
