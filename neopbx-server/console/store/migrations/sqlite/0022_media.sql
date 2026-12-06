-- Media settings (docs/media.md): the server's codecs, SRTP, TLS, DTMF and
-- NAT handling per device kind and for trunks, and the overrides of single
-- devices and trunks. An empty field takes the next level's value.
-- codecs is a comma separated list in order. Times are RFC 3339 text in
-- UTC.
CREATE TABLE media_defaults (
    target TEXT PRIMARY KEY NOT NULL,
    codecs TEXT NOT NULL DEFAULT '',
    srtp TEXT NOT NULL DEFAULT '',
    tls TEXT NOT NULL DEFAULT '',
    dtmf TEXT NOT NULL DEFAULT '',
    nat TEXT NOT NULL DEFAULT '',
    updated_at TEXT NOT NULL
);

CREATE TABLE device_media (
    device_id INTEGER PRIMARY KEY NOT NULL REFERENCES devices (id) ON DELETE CASCADE,
    codecs TEXT NOT NULL DEFAULT '',
    srtp TEXT NOT NULL DEFAULT '',
    tls TEXT NOT NULL DEFAULT '',
    dtmf TEXT NOT NULL DEFAULT '',
    nat TEXT NOT NULL DEFAULT '',
    updated_at TEXT NOT NULL
);

CREATE TABLE trunk_media (
    trunk_id INTEGER PRIMARY KEY NOT NULL REFERENCES trunks (id) ON DELETE CASCADE,
    codecs TEXT NOT NULL DEFAULT '',
    srtp TEXT NOT NULL DEFAULT '',
    tls TEXT NOT NULL DEFAULT '',
    dtmf TEXT NOT NULL DEFAULT '',
    nat TEXT NOT NULL DEFAULT '',
    updated_at TEXT NOT NULL
);

-- Music on hold classes made from uploads; the classes of the music packs
-- are not rows. sort is random or alpha (in the order of position).
CREATE TABLE music_classes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    sort TEXT NOT NULL DEFAULT 'random',
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX music_classes_name ON music_classes (name);

-- The files of a class, converted into every format Asterisk plays, in
-- the folder moh/class-<class id> of the media folder as
-- <position>-<token>.<format>.
CREATE TABLE music_files (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    class_id INTEGER NOT NULL REFERENCES music_classes (id) ON DELETE CASCADE,
    position INTEGER NOT NULL,
    title TEXT NOT NULL,
    token TEXT NOT NULL,
    duration_ms INTEGER NOT NULL DEFAULT 0,
    size_bytes INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL
);

CREATE INDEX music_files_class ON music_files (class_id, position);

-- The music on hold class a department's extensions play when they hold a
-- call; a department without a row plays the server's default class.
CREATE TABLE department_music (
    department_id INTEGER PRIMARY KEY NOT NULL REFERENCES departments (id) ON DELETE CASCADE,
    class TEXT NOT NULL,
    updated_at TEXT NOT NULL
);
