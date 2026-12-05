-- BLF and presence (docs/presence.md): the programmable keys of each
-- device, the pickup rule of each department and the departments that
-- also see a department's presence. Times are RFC 3339 text in UTC.

-- The keys of a device in order (position from 1). extension_id is the
-- target of blf and intercom keys; value holds a number, digits, a park
-- slot or a status for the other kinds. A key whose extension is deleted
-- keeps its place without a target.
CREATE TABLE device_keys (
    device_id INTEGER NOT NULL REFERENCES devices (id) ON DELETE CASCADE,
    position INTEGER NOT NULL,
    kind TEXT NOT NULL,
    label TEXT NOT NULL DEFAULT '',
    extension_id INTEGER REFERENCES extensions (id) ON DELETE SET NULL,
    value TEXT NOT NULL DEFAULT '',
    line INTEGER NOT NULL DEFAULT 1,
    PRIMARY KEY (device_id, position)
);

CREATE INDEX device_keys_extension ON device_keys (extension_id);

-- Who may pick up calls that ring at a department's extensions:
-- 'department' (every extension of the department, and people with
-- call.control there) or 'permission' (only people with call.control).
-- A department without a row uses 'department'.
CREATE TABLE department_presence (
    department_id INTEGER PRIMARY KEY NOT NULL REFERENCES departments (id) ON DELETE CASCADE,
    pickup TEXT NOT NULL DEFAULT 'department',
    updated_at TEXT NOT NULL
);

-- The members and extensions of viewer_department_id also see the
-- presence of department_id. Not used in multi-company mode.
CREATE TABLE presence_shares (
    department_id INTEGER NOT NULL REFERENCES departments (id) ON DELETE CASCADE,
    viewer_department_id INTEGER NOT NULL REFERENCES departments (id) ON DELETE CASCADE,
    PRIMARY KEY (department_id, viewer_department_id)
);

CREATE INDEX presence_shares_viewer ON presence_shares (viewer_department_id);
