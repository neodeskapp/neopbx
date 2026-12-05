-- Call queues (docs/queues.md): the queues with their settings, their
-- agents with skill level and login state, the extensions on a break, and
-- the destination a stretch of a call belongs to (a queue a caller waited
-- in). Times are RFC 3339 text in UTC.

CREATE TABLE queues (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    number TEXT NOT NULL,
    department_id INTEGER NOT NULL REFERENCES departments (id),
    name TEXT NOT NULL,
    strategy TEXT NOT NULL,
    escalation TEXT NOT NULL DEFAULT 'availability',
    escalation_seconds INTEGER NOT NULL DEFAULT 30,
    ring_seconds INTEGER NOT NULL DEFAULT 20,
    max_wait_seconds INTEGER NOT NULL DEFAULT 0,
    max_callers INTEGER NOT NULL DEFAULT 0,
    wrap_up_seconds INTEGER NOT NULL DEFAULT 0,
    priority INTEGER NOT NULL DEFAULT 0,
    sla_seconds INTEGER NOT NULL DEFAULT 0,
    missed_calls_logout INTEGER NOT NULL DEFAULT 0,
    music_class TEXT NOT NULL DEFAULT '',
    language TEXT NOT NULL DEFAULT '',
    intro_prompt TEXT NOT NULL DEFAULT '',
    intro_full INTEGER NOT NULL DEFAULT 0,
    position_interval_seconds INTEGER NOT NULL DEFAULT 0,
    announce_wait INTEGER NOT NULL DEFAULT 0,
    comfort_prompts TEXT NOT NULL DEFAULT '[]',
    comfort_interval_seconds INTEGER NOT NULL DEFAULT 0,
    comfort_random INTEGER NOT NULL DEFAULT 0,
    callback TEXT NOT NULL DEFAULT 'off',
    callback_after_seconds INTEGER NOT NULL DEFAULT 120,
    callback_key TEXT NOT NULL DEFAULT '2',
    callback_on_timeout INTEGER NOT NULL DEFAULT 0,
    callback_prefix TEXT NOT NULL DEFAULT '',
    priority_callers TEXT NOT NULL DEFAULT '[]',
    timeout_kind TEXT NOT NULL DEFAULT '',
    timeout_id TEXT NOT NULL DEFAULT '',
    full_kind TEXT NOT NULL DEFAULT '',
    full_id TEXT NOT NULL DEFAULT '',
    no_agents_kind TEXT NOT NULL DEFAULT '',
    no_agents_id TEXT NOT NULL DEFAULT '',
    stats_reset TEXT NOT NULL DEFAULT 'daily',
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX queues_number ON queues (number);

CREATE INDEX queues_department ON queues (department_id);

-- The agents of a queue in the queue's order, which hunting follows.
CREATE TABLE queue_agents (
    queue_id INTEGER NOT NULL REFERENCES queues (id) ON DELETE CASCADE,
    extension_id INTEGER NOT NULL REFERENCES extensions (id) ON DELETE CASCADE,
    position INTEGER NOT NULL,
    skill INTEGER NOT NULL DEFAULT 1,
    logged_in INTEGER NOT NULL DEFAULT 1,
    login_changed_at TEXT,
    PRIMARY KEY (queue_id, extension_id)
);

CREATE INDEX queue_agents_extension ON queue_agents (extension_id);

-- Extensions on a break: their queues offer them no calls.
CREATE TABLE queue_breaks (
    extension_id INTEGER PRIMARY KEY NOT NULL REFERENCES extensions (id) ON DELETE CASCADE,
    started_at TEXT NOT NULL
);

ALTER TABLE call_segments ADD COLUMN target_kind TEXT NOT NULL DEFAULT '';

ALTER TABLE call_segments ADD COLUMN target_id TEXT NOT NULL DEFAULT '';
