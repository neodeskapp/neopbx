-- Lookup providers (docs/lookup.md): REST APIs the server asks who a
-- number belongs to, and tells about calls. mapping is the template as
-- JSON; secret is the API key, token or password with the host it is
-- bound to, sealed with the server's key. allowed_networks is a comma
-- separated list. A provider without departments applies to every
-- department outside multi-company mode. Times are RFC 3339 text in UTC.
CREATE TABLE lookup_providers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    template TEXT NOT NULL,
    enabled INTEGER NOT NULL DEFAULT 1,
    position INTEGER NOT NULL DEFAULT 0,
    base_url TEXT NOT NULL,
    auth_kind TEXT NOT NULL DEFAULT 'none',
    auth_header TEXT NOT NULL DEFAULT '',
    auth_query TEXT NOT NULL DEFAULT '',
    auth_username TEXT NOT NULL DEFAULT '',
    secret TEXT NOT NULL DEFAULT '',
    allowed_networks TEXT NOT NULL DEFAULT '',
    timeout_ms INTEGER NOT NULL DEFAULT 2000,
    cache_seconds INTEGER NOT NULL DEFAULT 300,
    log_calls INTEGER NOT NULL DEFAULT 0,
    mapping TEXT NOT NULL,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX lookup_providers_name ON lookup_providers (lower(name));

CREATE TABLE lookup_provider_departments (
    provider_id INTEGER NOT NULL REFERENCES lookup_providers (id) ON DELETE CASCADE,
    department_id INTEGER NOT NULL REFERENCES departments (id) ON DELETE CASCADE,
    PRIMARY KEY (provider_id, department_id)
);
