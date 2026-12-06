-- Desk phone provisioning (docs/provisioning.md): the phones NeoPBX
-- configures and the log of their requests. Times are RFC 3339 text in UTC.

-- A phone uses the SIP identity of one device; its department is the
-- device's. admin_password is sealed with the server secret. The URL's
-- token is not stored: it is derived from the id and token_generation.
-- window_until ends the provisioning window; window_address binds a short
-- window (resync, reboot) to one address, '' for any address.
-- known_addresses is a JSON list of at most eight addresses.
CREATE TABLE phones (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    mac TEXT NOT NULL,
    model TEXT NOT NULL,
    device_id INTEGER REFERENCES devices (id) ON DELETE SET NULL,
    keys TEXT NOT NULL DEFAULT '[]',
    settings TEXT NOT NULL DEFAULT '{}',
    token_generation INTEGER NOT NULL DEFAULT 0,
    window_until TEXT,
    window_address TEXT NOT NULL DEFAULT '',
    known_addresses TEXT NOT NULL DEFAULT '[]',
    admin_password TEXT NOT NULL DEFAULT '',
    redirect TEXT NOT NULL DEFAULT '',
    last_fetch_at TEXT,
    last_fetch_address TEXT NOT NULL DEFAULT '',
    last_fetch_user_agent TEXT NOT NULL DEFAULT '',
    last_fetch_firmware TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX phones_mac ON phones (mac);

CREATE UNIQUE INDEX phones_device ON phones (device_id) WHERE device_id IS NOT NULL;

-- Every request of a phone, served or refused. department_id is the
-- phone's department at the time, NULL for a request no phone matched.
-- Housekeeping keeps 30 days.
CREATE TABLE phone_fetches (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    at TEXT NOT NULL,
    phone_id INTEGER REFERENCES phones (id) ON DELETE SET NULL,
    department_id INTEGER,
    mac TEXT NOT NULL DEFAULT '',
    address TEXT NOT NULL DEFAULT '',
    user_agent TEXT NOT NULL DEFAULT '',
    file TEXT NOT NULL DEFAULT '',
    status INTEGER NOT NULL,
    result TEXT NOT NULL,
    reason TEXT NOT NULL,
    secure INTEGER NOT NULL DEFAULT 0,
    certificate TEXT NOT NULL DEFAULT 'none'
);

CREATE INDEX phone_fetches_at ON phone_fetches (at);

CREATE INDEX phone_fetches_phone ON phone_fetches (phone_id, at);
