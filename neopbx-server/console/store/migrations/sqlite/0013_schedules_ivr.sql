-- Office hours (schedules) and the digital receptionist (IVR menus).

-- Schedules have no number: DIDs, inbound rules and IVR menus name them
-- by id. hours, breaks and holidays are JSON lists (schedules.Range,
-- schedules.Holiday), holiday_sets a JSON list of public holiday set ids.
-- department_hours marks the department's own office hours. code is the
-- digits of the schedule's feature codes. override_state '' follows the
-- rules; otherwise it holds until override_until (NULL: until taken
-- back).
CREATE TABLE schedules (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    department_id INTEGER NOT NULL REFERENCES departments (id),
    name TEXT NOT NULL,
    time_zone TEXT NOT NULL DEFAULT '',
    department_hours INTEGER NOT NULL DEFAULT 0,
    code TEXT NOT NULL DEFAULT '',
    hours TEXT NOT NULL DEFAULT '[]',
    breaks TEXT NOT NULL DEFAULT '[]',
    holidays TEXT NOT NULL DEFAULT '[]',
    holiday_sets TEXT NOT NULL DEFAULT '[]',
    override_state TEXT NOT NULL DEFAULT '',
    override_until TEXT,
    override_by TEXT NOT NULL DEFAULT '',
    override_at TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE INDEX schedules_department ON schedules (department_id);

-- Where calls go while the office hours are not open: closed, and on a
-- break or a holiday when those have a destination of their own.
ALTER TABLE dids ADD COLUMN schedule_id TEXT NOT NULL DEFAULT '';

ALTER TABLE dids ADD COLUMN closed_kind TEXT NOT NULL DEFAULT '';

ALTER TABLE dids ADD COLUMN closed_id TEXT NOT NULL DEFAULT '';

ALTER TABLE dids ADD COLUMN break_kind TEXT NOT NULL DEFAULT '';

ALTER TABLE dids ADD COLUMN break_id TEXT NOT NULL DEFAULT '';

ALTER TABLE dids ADD COLUMN holiday_kind TEXT NOT NULL DEFAULT '';

ALTER TABLE dids ADD COLUMN holiday_id TEXT NOT NULL DEFAULT '';

ALTER TABLE inbound_rules ADD COLUMN closed_kind TEXT NOT NULL DEFAULT '';

ALTER TABLE inbound_rules ADD COLUMN closed_id TEXT NOT NULL DEFAULT '';

ALTER TABLE inbound_rules ADD COLUMN break_kind TEXT NOT NULL DEFAULT '';

ALTER TABLE inbound_rules ADD COLUMN break_id TEXT NOT NULL DEFAULT '';

ALTER TABLE inbound_rules ADD COLUMN holiday_kind TEXT NOT NULL DEFAULT '';

ALTER TABLE inbound_rules ADD COLUMN holiday_id TEXT NOT NULL DEFAULT '';

-- The IVR menus. Each has a number of the number space (kind ivr_menu).
-- greetings, options and language_rules are JSON lists (ivr.Greeting,
-- ivr.Option, ivr.LanguageRule).
CREATE TABLE ivr_menus (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    number TEXT NOT NULL,
    department_id INTEGER NOT NULL REFERENCES departments (id),
    name TEXT NOT NULL,
    language TEXT NOT NULL DEFAULT '',
    greetings TEXT NOT NULL DEFAULT '[]',
    options TEXT NOT NULL DEFAULT '[]',
    language_rules TEXT NOT NULL DEFAULT '[]',
    direct_dial INTEGER NOT NULL DEFAULT 0,
    timeout_seconds INTEGER NOT NULL DEFAULT 5,
    repeats INTEGER NOT NULL DEFAULT 2,
    max_invalid INTEGER NOT NULL DEFAULT 3,
    timeout_kind TEXT NOT NULL DEFAULT '',
    timeout_id TEXT NOT NULL DEFAULT '',
    invalid_kind TEXT NOT NULL DEFAULT '',
    invalid_id TEXT NOT NULL DEFAULT '',
    schedule_id TEXT NOT NULL DEFAULT '',
    closed_kind TEXT NOT NULL DEFAULT '',
    closed_id TEXT NOT NULL DEFAULT '',
    break_kind TEXT NOT NULL DEFAULT '',
    break_id TEXT NOT NULL DEFAULT '',
    holiday_kind TEXT NOT NULL DEFAULT '',
    holiday_id TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX ivr_menus_number ON ivr_menus (number);

CREATE INDEX ivr_menus_department ON ivr_menus (department_id);

-- A journal segment names what it was about (an IVR menu, a schedule) and
-- what happened there (the keys a caller pressed).
ALTER TABLE call_segments ADD COLUMN target_kind TEXT NOT NULL DEFAULT '';

ALTER TABLE call_segments ADD COLUMN target_id TEXT NOT NULL DEFAULT '';

ALTER TABLE call_segments ADD COLUMN detail TEXT NOT NULL DEFAULT '';
