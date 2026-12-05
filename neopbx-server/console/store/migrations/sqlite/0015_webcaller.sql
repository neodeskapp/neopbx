-- The web caller (docs/web-caller.md, docs/phonebook.md): the personal
-- and company phonebooks and the Web Push subscriptions of browsers.
-- Times are RFC 3339 text in UTC.

-- A phonebook entry. scope 'personal' belongs to account_id and nobody
-- else sees it; scope 'company' belongs to department_id (decision P14:
-- every company record has a department).
CREATE TABLE phonebook_entries (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    scope TEXT NOT NULL,
    account_id INTEGER REFERENCES accounts (id) ON DELETE CASCADE,
    department_id INTEGER REFERENCES departments (id) ON DELETE CASCADE,
    first_name TEXT NOT NULL DEFAULT '',
    last_name TEXT NOT NULL DEFAULT '',
    company TEXT NOT NULL DEFAULT '',
    email TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE INDEX phonebook_entries_account ON phonebook_entries (account_id);

CREATE INDEX phonebook_entries_department ON phonebook_entries (department_id);

-- The numbers of an entry in E.164, at most one per kind.
CREATE TABLE phonebook_numbers (
    entry_id INTEGER NOT NULL REFERENCES phonebook_entries (id) ON DELETE CASCADE,
    kind TEXT NOT NULL,
    number TEXT NOT NULL,
    PRIMARY KEY (entry_id, kind)
);

CREATE INDEX phonebook_numbers_number ON phonebook_numbers (number);

-- A browser's Web Push subscription (RFC 8030): where the push service
-- takes messages for it, and its keys for the encryption of RFC 8291.
CREATE TABLE push_subscriptions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    account_id INTEGER NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    endpoint TEXT NOT NULL UNIQUE,
    p256dh TEXT NOT NULL,
    auth TEXT NOT NULL,
    label TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    last_sent_at TEXT,
    last_error TEXT NOT NULL DEFAULT ''
);

CREATE INDEX push_subscriptions_account ON push_subscriptions (account_id);
