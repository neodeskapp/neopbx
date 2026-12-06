-- Reports and logs (docs/reports.md): scheduled reports with their
-- recipients and run history, the time queue agents spend in each state,
-- the server's event log, and the indexes the reports read the call
-- journal by. Times are RFC 3339 text in UTC.

-- A report with its parameters, mailed on a schedule. account_id is who
-- made it: the report runs with what that account may see at run time.
CREATE TABLE report_schedules (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    department_id INTEGER NOT NULL REFERENCES departments (id),
    account_id INTEGER REFERENCES accounts (id) ON DELETE SET NULL,
    name TEXT NOT NULL,
    report_id TEXT NOT NULL,
    params TEXT NOT NULL DEFAULT '{}',
    format TEXT NOT NULL DEFAULT 'csv',
    frequency TEXT NOT NULL,
    hour INTEGER NOT NULL DEFAULT 7,
    weekday INTEGER NOT NULL DEFAULT 1,
    month_day INTEGER NOT NULL DEFAULT 1,
    time_zone TEXT NOT NULL DEFAULT '',
    enabled INTEGER NOT NULL DEFAULT 1,
    next_run_at TEXT,
    last_run_at TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE INDEX report_schedules_department ON report_schedules (department_id);

CREATE INDEX report_schedules_due ON report_schedules (enabled, next_run_at);

-- The accounts a scheduled report goes to.
CREATE TABLE report_schedule_recipients (
    schedule_id INTEGER NOT NULL REFERENCES report_schedules (id) ON DELETE CASCADE,
    account_id INTEGER NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    PRIMARY KEY (schedule_id, account_id)
);

CREATE INDEX report_schedule_recipients_account ON report_schedule_recipients (account_id);

-- Each run of a scheduled report: sent, failed or skipped.
CREATE TABLE report_runs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    schedule_id INTEGER NOT NULL REFERENCES report_schedules (id) ON DELETE CASCADE,
    kind TEXT NOT NULL,
    status TEXT NOT NULL,
    period_from TEXT NOT NULL,
    period_to TEXT NOT NULL,
    row_count INTEGER NOT NULL DEFAULT 0,
    recipient_count INTEGER NOT NULL DEFAULT 0,
    error TEXT NOT NULL DEFAULT '',
    started_at TEXT NOT NULL,
    finished_at TEXT
);

CREATE INDEX report_runs_schedule ON report_runs (schedule_id, started_at);

CREATE INDEX report_runs_started ON report_runs (started_at);

-- What a queue agent did when: one row per stretch in one state of one
-- queue. ended_at is empty while the stretch lasts.
CREATE TABLE queue_agent_states (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    queue_id INTEGER NOT NULL,
    extension_id INTEGER NOT NULL,
    state TEXT NOT NULL,
    started_at TEXT NOT NULL,
    ended_at TEXT
);

CREATE INDEX queue_agent_states_started ON queue_agent_states (started_at);

CREATE INDEX queue_agent_states_open ON queue_agent_states (queue_id, extension_id, ended_at);

-- The server's own events: starts and stops, the link to Asterisk, trunk
-- registrations, certificates, backups, blocks. code is a stable word,
-- details the values its sentence names.
CREATE TABLE event_log (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    at TEXT NOT NULL,
    level TEXT NOT NULL,
    source TEXT NOT NULL,
    code TEXT NOT NULL,
    details TEXT NOT NULL DEFAULT '{}'
);

CREATE INDEX event_log_at ON event_log (at);

CREATE INDEX event_log_level ON event_log (level, at);

-- The reports read the journal by period and by the queue a stretch of a
-- call belongs to.
CREATE INDEX call_segments_target ON call_segments (target_kind, started_at);
