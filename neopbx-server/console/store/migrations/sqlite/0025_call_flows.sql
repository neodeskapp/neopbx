-- Call flows (docs/call-flows.md). Each flow has a number of the number
-- space (kind call_flow). draft is the document being edited, JSON of
-- callflows.Document; published_version names the row of
-- call_flow_versions that calls run, 0 for none. draft_changed is 1 while
-- the draft differs from that version.
CREATE TABLE call_flows (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    number TEXT NOT NULL,
    department_id INTEGER NOT NULL REFERENCES departments (id),
    name TEXT NOT NULL,
    description TEXT NOT NULL DEFAULT '',
    draft TEXT NOT NULL,
    published_version INTEGER NOT NULL DEFAULT 0,
    draft_changed INTEGER NOT NULL DEFAULT 1,
    draft_updated_at TEXT NOT NULL,
    draft_updated_by TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX call_flows_number ON call_flows (number);

CREATE INDEX call_flows_department ON call_flows (department_id);

-- Every published version of a flow, kept for rollback.
CREATE TABLE call_flow_versions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    flow_id INTEGER NOT NULL REFERENCES call_flows (id),
    version INTEGER NOT NULL,
    document TEXT NOT NULL,
    note TEXT NOT NULL DEFAULT '',
    published_at TEXT NOT NULL,
    published_by TEXT NOT NULL DEFAULT ''
);

CREATE UNIQUE INDEX call_flow_versions_flow ON call_flow_versions (flow_id, version);

-- The secrets HTTP requests of a flow name as {{secret.NAME}}, sealed with
-- a key made from the server secret (callflows.SealPurpose).
CREATE TABLE call_flow_secrets (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    flow_id INTEGER NOT NULL REFERENCES call_flows (id),
    name TEXT NOT NULL,
    value TEXT NOT NULL,
    -- The one host requests may send the secret to (#587).
    host TEXT NOT NULL DEFAULT '',
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX call_flow_secrets_name ON call_flow_secrets (flow_id, name);
