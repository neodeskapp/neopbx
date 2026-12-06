-- Remote sites and their gateways (docs/sbc.md). A site's gateway
-- (neopbx-sbc) carries the SIP and audio of the site's phones through one
-- outbound tunnel. secret_hash is the SHA-256 of the gateway's secret,
-- code_hash the SHA-256 of a pairing code not used yet; neither value
-- itself is stored. settings is the gateway's settings as JSON. Times are
-- RFC 3339 text in UTC.
CREATE TABLE sites (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    department_id INTEGER REFERENCES departments (id) ON DELETE CASCADE,
    enabled INTEGER NOT NULL DEFAULT 1,
    settings TEXT NOT NULL DEFAULT '{}',
    secret_hash TEXT NOT NULL DEFAULT '',
    code_hash TEXT NOT NULL DEFAULT '',
    code_expires_at TEXT,
    gateway_host TEXT NOT NULL DEFAULT '',
    gateway_version TEXT NOT NULL DEFAULT '',
    gateway_arch TEXT NOT NULL DEFAULT '',
    paired_at TEXT,
    last_seen_at TEXT,
    last_address TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX sites_name ON sites (lower(name));

CREATE INDEX sites_code_hash ON sites (code_hash) WHERE code_hash <> '';

-- The devices that may come through a site's gateway. A device belongs to
-- at most one site.
CREATE TABLE site_devices (
    device_id INTEGER PRIMARY KEY REFERENCES devices (id) ON DELETE CASCADE,
    site_id INTEGER NOT NULL REFERENCES sites (id) ON DELETE CASCADE
);

CREATE INDEX site_devices_site ON site_devices (site_id);

-- The devices that registered through a site's gateway, with the address
-- on the site's LAN they came from.
CREATE TABLE site_phones (
    site_id INTEGER NOT NULL REFERENCES sites (id) ON DELETE CASCADE,
    device_id INTEGER NOT NULL REFERENCES devices (id) ON DELETE CASCADE,
    lan_address TEXT NOT NULL DEFAULT '',
    user_agent TEXT NOT NULL DEFAULT '',
    last_seen_at TEXT NOT NULL,
    PRIMARY KEY (site_id, device_id)
);

-- Phones that asked for a provisioning server over SIP plug and play on a
-- site's LAN.
CREATE TABLE site_discovered (
    site_id INTEGER NOT NULL REFERENCES sites (id) ON DELETE CASCADE,
    mac TEXT NOT NULL,
    vendor TEXT NOT NULL DEFAULT '',
    model TEXT NOT NULL DEFAULT '',
    firmware TEXT NOT NULL DEFAULT '',
    lan_address TEXT NOT NULL DEFAULT '',
    last_seen_at TEXT NOT NULL,
    PRIMARY KEY (site_id, mac)
);
