-- Call parking, conference rooms and hot desking (docs/parking.md,
-- docs/conferences.md, docs/hot-desking.md). Times are RFC 3339 text in
-- UTC. Slot and room numbers are also rows of numbers (kinds park_slot
-- and conference_room).

-- A shared parking slot. A call parked there for timeout_seconds comes
-- back to the parker, or to the return destination when one is set.
-- music_class '' plays the call handling settings' class.
CREATE TABLE park_slots (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    department_id INTEGER NOT NULL REFERENCES departments (id),
    number TEXT NOT NULL,
    name TEXT NOT NULL,
    timeout_seconds INTEGER NOT NULL DEFAULT 180,
    capacity INTEGER NOT NULL DEFAULT 1,
    music_class TEXT NOT NULL DEFAULT '',
    return_destination_kind TEXT NOT NULL DEFAULT '',
    return_destination_id TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX park_slots_number ON park_slots (number);

CREATE INDEX park_slots_department ON park_slots (department_id);

-- An audio conference room. The PINs are keyed hashes (HMAC-SHA256 with a
-- key made from the server secret), '' for none. announce is tones, names
-- or none. opens_at and closes_at limit when the room takes callers.
CREATE TABLE conference_rooms (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    department_id INTEGER NOT NULL REFERENCES departments (id),
    number TEXT NOT NULL,
    name TEXT NOT NULL,
    participant_pin TEXT NOT NULL DEFAULT '',
    moderator_pin TEXT NOT NULL DEFAULT '',
    max_participants INTEGER NOT NULL DEFAULT 50,
    wait_for_moderator INTEGER NOT NULL DEFAULT 0,
    end_with_moderator INTEGER NOT NULL DEFAULT 0,
    mute_on_join INTEGER NOT NULL DEFAULT 0,
    announce TEXT NOT NULL DEFAULT 'tones',
    music_when_alone INTEGER NOT NULL DEFAULT 1,
    dtmf_passthrough INTEGER NOT NULL DEFAULT 0,
    opens_at TEXT,
    closes_at TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX conference_rooms_number ON conference_rooms (number);

CREATE INDEX conference_rooms_department ON conference_rooms (department_id);

-- The extensions that are moderators of a room without a PIN.
CREATE TABLE conference_moderators (
    room_id INTEGER NOT NULL REFERENCES conference_rooms (id) ON DELETE CASCADE,
    extension_id INTEGER NOT NULL REFERENCES extensions (id) ON DELETE CASCADE,
    PRIMARY KEY (room_id, extension_id)
);

CREATE INDEX conference_moderators_extension ON conference_moderators (extension_id);

-- A shared desk phone. While extension_id is set, the device rings for
-- that extension and calls as it; logout_time ('HH:MM' in the department's
-- time zone, '' for none) logs it out every day.
CREATE TABLE hotdesk_devices (
    device_id INTEGER PRIMARY KEY NOT NULL REFERENCES devices (id) ON DELETE CASCADE,
    logout_time TEXT NOT NULL DEFAULT '',
    extension_id INTEGER REFERENCES extensions (id) ON DELETE SET NULL,
    logged_in_at TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX hotdesk_devices_extension ON hotdesk_devices (extension_id);

-- Who may log in at shared desk phones, with the PIN (a keyed hash like
-- the rooms'), the wrong PINs in a row and the end of a lockout.
CREATE TABLE hotdesk_users (
    extension_id INTEGER PRIMARY KEY NOT NULL REFERENCES extensions (id) ON DELETE CASCADE,
    allowed INTEGER NOT NULL DEFAULT 0,
    pin_hash TEXT NOT NULL DEFAULT '',
    failures INTEGER NOT NULL DEFAULT 0,
    locked_until TEXT,
    updated_at TEXT NOT NULL
);

-- The dial codes of parking and hot desking live in the feature code
-- table with the others, so no two codes hide each other.
INSERT INTO feature_codes (feature, code, enabled, updated_at) VALUES
    ('park', '*00*', 1, '2026-12-06T00:00:00.000Z'),
    ('park.retrieve', '*10*', 1, '2026-12-06T00:00:00.000Z'),
    ('hotdesk', '*77*', 1, '2026-12-06T00:00:00.000Z');
