-- Server tables and indexes for phone app routes: missed call seen state,
-- account-level favourites, chat send idempotency by client_id, and
-- configurable queue break reasons. Times are RFC 3339 text in UTC.

-- Per-account seen watermark for missed calls on the person's extension.
CREATE TABLE missed_calls_seen (
    account_id INTEGER PRIMARY KEY NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    seen_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

-- Account-level favourite colleagues (in order, position from 1). Kept in
-- sync with the person's web device BLF keys when a web device exists.
CREATE TABLE account_favourites (
    account_id INTEGER NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    position INTEGER NOT NULL,
    extension_id INTEGER NOT NULL REFERENCES extensions (id) ON DELETE CASCADE,
    label TEXT NOT NULL DEFAULT '',
    PRIMARY KEY (account_id, position),
    UNIQUE (account_id, extension_id)
);

CREATE INDEX account_favourites_extension ON account_favourites (extension_id);

-- Deduplicate retried chat message sends with the same non-empty client_id
-- per conversation and author account. Clear client_id on any pre-existing
-- duplicate retries first so existing databases upgrade cleanly without
-- losing stored messages.
UPDATE chat_messages
SET client_id = ''
WHERE client_id <> ''
  AND author_kind = 'account'
  AND author_id IS NOT NULL
  AND EXISTS (
      SELECT 1 FROM chat_messages earlier
      WHERE earlier.conversation_id = chat_messages.conversation_id
        AND earlier.author_kind = 'account'
        AND earlier.author_id = chat_messages.author_id
        AND earlier.client_id = chat_messages.client_id
        AND earlier.id < chat_messages.id
  );

CREATE UNIQUE INDEX chat_messages_client_id
    ON chat_messages (conversation_id, author_id, client_id)
    WHERE client_id <> '' AND author_kind = 'account' AND author_id IS NOT NULL;

-- Configured queue break reasons, scoped to a department (or server-wide
-- when department_id is NULL).
CREATE TABLE queue_break_reasons (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    department_id INTEGER REFERENCES departments (id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    position INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE INDEX queue_break_reasons_department ON queue_break_reasons (department_id, position, id);

-- Active break reason on an agent's current break.
ALTER TABLE queue_breaks ADD COLUMN reason TEXT NOT NULL DEFAULT '';
ALTER TABLE queue_breaks ADD COLUMN reason_id INTEGER REFERENCES queue_break_reasons (id) ON DELETE SET NULL;
