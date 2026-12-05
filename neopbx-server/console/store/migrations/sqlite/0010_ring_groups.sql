-- Ring groups, paging groups and intercom (docs/ring-groups.md). Both
-- kinds of group take an internal number from the number space and belong
-- to a department; their members are extensions in order. Times are
-- RFC 3339 text in UTC.

-- A ring group rings its members by its strategy (ring_all, hunt,
-- prioritised_hunt) and sends the call to its no-answer destination when
-- nobody answers. ring_seconds is the whole ring time for ring_all and the
-- time per member for the hunts.
CREATE TABLE ring_groups (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    department_id INTEGER NOT NULL REFERENCES departments (id),
    number TEXT NOT NULL,
    name TEXT NOT NULL,
    strategy TEXT NOT NULL DEFAULT 'ring_all',
    ring_seconds INTEGER NOT NULL DEFAULT 20,
    no_answer_destination_kind TEXT NOT NULL DEFAULT '',
    no_answer_destination_id TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX ring_groups_number ON ring_groups (number);

CREATE INDEX ring_groups_department ON ring_groups (department_id);

CREATE TABLE ring_group_members (
    ring_group_id INTEGER NOT NULL REFERENCES ring_groups (id) ON DELETE CASCADE,
    extension_id INTEGER NOT NULL REFERENCES extensions (id) ON DELETE CASCADE,
    position INTEGER NOT NULL,
    PRIMARY KEY (ring_group_id, extension_id)
);

CREATE INDEX ring_group_members_extension ON ring_group_members (extension_id);

-- A paging group answers its members' devices by itself and plays the
-- caller's voice to all of them, one way. senders says who may page it:
-- everyone, the group's department, or the extensions listed in
-- paging_group_senders. include_busy pages devices that are in a call
-- too; a device in an emergency call is never paged. max_seconds ends a
-- page after that long, 0 for no limit.
CREATE TABLE paging_groups (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    department_id INTEGER NOT NULL REFERENCES departments (id),
    number TEXT NOT NULL,
    name TEXT NOT NULL,
    senders TEXT NOT NULL DEFAULT 'department',
    include_busy INTEGER NOT NULL DEFAULT 0,
    max_seconds INTEGER NOT NULL DEFAULT 300,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX paging_groups_number ON paging_groups (number);

CREATE INDEX paging_groups_department ON paging_groups (department_id);

CREATE TABLE paging_group_members (
    paging_group_id INTEGER NOT NULL REFERENCES paging_groups (id) ON DELETE CASCADE,
    extension_id INTEGER NOT NULL REFERENCES extensions (id) ON DELETE CASCADE,
    position INTEGER NOT NULL,
    PRIMARY KEY (paging_group_id, extension_id)
);

CREATE INDEX paging_group_members_extension ON paging_group_members (extension_id);

CREATE TABLE paging_group_senders (
    paging_group_id INTEGER NOT NULL REFERENCES paging_groups (id) ON DELETE CASCADE,
    extension_id INTEGER NOT NULL REFERENCES extensions (id) ON DELETE CASCADE,
    PRIMARY KEY (paging_group_id, extension_id)
);

CREATE INDEX paging_group_senders_extension ON paging_group_senders (extension_id);
