-- Mails the server sends: waiting ones, and the ones sent or given up on
-- for the outbox list (console/mail). body holds the text and HTML parts,
-- sealed with the server secret, and is emptied once the mail is sent or
-- given up on, so a password link in it does not stay in the store.
CREATE TABLE mail_queue (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    kind TEXT NOT NULL,
    account_id INTEGER REFERENCES accounts (id) ON DELETE SET NULL,
    recipient TEXT NOT NULL,
    language TEXT NOT NULL DEFAULT '',
    subject TEXT NOT NULL,
    body TEXT NOT NULL DEFAULT '',
    status TEXT NOT NULL DEFAULT 'pending',
    attempts INTEGER NOT NULL DEFAULT 0,
    next_attempt_at TEXT NOT NULL,
    last_error TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    sent_at TEXT,
    updated_at TEXT NOT NULL
);

CREATE INDEX mail_queue_due ON mail_queue (status, next_attempt_at);

CREATE INDEX mail_queue_created ON mail_queue (created_at);

-- Browsers an account signed in from, by the SHA-256 of a random value in
-- a long-lived cookie, for the mail about a sign-in from a new browser.
CREATE TABLE known_browsers (
    account_id INTEGER NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    browser_hash TEXT NOT NULL,
    first_seen_at TEXT NOT NULL,
    last_seen_at TEXT NOT NULL,
    PRIMARY KEY (account_id, browser_hash)
);

CREATE INDEX known_browsers_seen ON known_browsers (last_seen_at);
