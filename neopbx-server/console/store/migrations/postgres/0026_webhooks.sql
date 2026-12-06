-- Webhooks and route points (docs/webhooks.md, docs/call-control.md).
-- Times are timestamptz.

-- A webhook: where events go, which ones, and for which department.
-- department_id NULL is every department. secret_sealed is the signing
-- secret sealed with a key made from the server secret.
CREATE TABLE webhooks (
    id BIGSERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    url TEXT NOT NULL,
    events TEXT NOT NULL DEFAULT '[]',
    department_id BIGINT REFERENCES departments (id) ON DELETE CASCADE,
    allowed_networks TEXT NOT NULL DEFAULT '[]',
    enabled INTEGER NOT NULL DEFAULT 1,
    secret_sealed TEXT NOT NULL,
    failures INTEGER NOT NULL DEFAULT 0,
    failing_since TIMESTAMPTZ,
    last_success_at TIMESTAMPTZ,
    last_failure_at TIMESTAMPTZ,
    disabled_reason TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL
);

-- An event waiting to be handed to the webhooks that want it. state 0 is
-- new, 1 handed out.
CREATE TABLE webhook_events (
    id BIGSERIAL PRIMARY KEY,
    type TEXT NOT NULL,
    occurred_at TIMESTAMPTZ NOT NULL,
    department_id TEXT NOT NULL DEFAULT '',
    body TEXT NOT NULL,
    state INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL
);

CREATE INDEX webhook_events_state ON webhook_events (state, id);

-- One event for one webhook, with the last attempt's request and answer.
-- status is pending, succeeded, failed or cancelled.
CREATE TABLE webhook_deliveries (
    id BIGSERIAL PRIMARY KEY,
    webhook_id BIGINT NOT NULL REFERENCES webhooks (id) ON DELETE CASCADE,
    event_id BIGINT NOT NULL REFERENCES webhook_events (id) ON DELETE CASCADE,
    event_type TEXT NOT NULL,
    status TEXT NOT NULL,
    test INTEGER NOT NULL DEFAULT 0,
    attempts INTEGER NOT NULL DEFAULT 0,
    next_attempt_at TIMESTAMPTZ NOT NULL,
    locked_until TIMESTAMPTZ,
    request_headers TEXT NOT NULL DEFAULT '{}',
    request_body TEXT NOT NULL DEFAULT '',
    response_status INTEGER NOT NULL DEFAULT 0,
    response_headers TEXT NOT NULL DEFAULT '{}',
    response_body TEXT NOT NULL DEFAULT '',
    error TEXT NOT NULL DEFAULT '',
    duration_ms INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL,
    UNIQUE (webhook_id, event_id)
);

CREATE INDEX webhook_deliveries_due ON webhook_deliveries (status, next_attempt_at);

CREATE INDEX webhook_deliveries_webhook ON webhook_deliveries (webhook_id, id);

-- A route point: a number whose calls an application decides through the
-- call control API. A call that nobody routes within timeout_seconds goes
-- to the fallback destination, or ends when there is none.
CREATE TABLE route_points (
    id BIGSERIAL PRIMARY KEY,
    department_id BIGINT NOT NULL REFERENCES departments (id),
    number TEXT NOT NULL,
    name TEXT NOT NULL,
    timeout_seconds INTEGER NOT NULL DEFAULT 10,
    fallback_destination_kind TEXT NOT NULL DEFAULT '',
    fallback_destination_id TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL
);

CREATE INDEX route_points_department ON route_points (department_id);
