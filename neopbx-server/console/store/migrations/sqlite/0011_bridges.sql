-- Bridges to other phone systems (docs/bridges.md). A bridge is a trunk
-- "trk-b<id>" in Asterisk. mode is accept (the other server registers
-- here), register (this server registers there) or address. password is
-- sealed with the key of the SIP passwords. codecs is a comma separated
-- list in order. Times are RFC 3339 text in UTC.
CREATE TABLE bridges (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    mode TEXT NOT NULL,
    prefix TEXT NOT NULL DEFAULT '',
    send_prepend TEXT NOT NULL DEFAULT '',
    exposed TEXT NOT NULL DEFAULT '',
    host TEXT NOT NULL DEFAULT '',
    port INTEGER NOT NULL DEFAULT 0,
    transport TEXT NOT NULL DEFAULT 'udp',
    username TEXT NOT NULL DEFAULT '',
    password TEXT NOT NULL DEFAULT '',
    peer_server_id TEXT NOT NULL DEFAULT '',
    peer_name TEXT NOT NULL DEFAULT '',
    codecs TEXT NOT NULL DEFAULT '',
    srtp TEXT NOT NULL DEFAULT 'off',
    call_limit INTEGER NOT NULL DEFAULT 0,
    max_hops INTEGER NOT NULL DEFAULT 0,
    department_id INTEGER REFERENCES departments (id) ON DELETE SET NULL,
    enabled INTEGER NOT NULL DEFAULT 1,
    inbound INTEGER NOT NULL DEFAULT 1,
    outbound INTEGER NOT NULL DEFAULT 1,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX bridges_name ON bridges (lower(name));

CREATE UNIQUE INDEX bridges_prefix ON bridges (prefix) WHERE prefix <> '';
