-- Mail to fax (docs/fax.md, Mail to fax): every mail the server took from
-- the fax mailbox, so a mail fetched twice is sent once, a sender gets at
-- most one refusal an hour and the limit per hour can be counted; and the
-- per-person secret that proves a mail without the mailbox's checks.
--
-- message_key is a hash of the mail itself while its sender is unproven,
-- then of its Message-ID with the sender and the number (of the mail
-- itself when it has none). outcome is "queued" or the refusal's code. replied says a
-- refusal went back to the sender. Rows are kept for 30 days.
CREATE TABLE fax_mail_messages (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    message_key TEXT NOT NULL UNIQUE,
    sender TEXT NOT NULL,
    account_id INTEGER REFERENCES accounts (id) ON DELETE SET NULL,
    fax_id INTEGER REFERENCES faxes (id) ON DELETE SET NULL,
    outcome TEXT NOT NULL,
    replied INTEGER NOT NULL DEFAULT 0,
    received_at TEXT NOT NULL
);
CREATE INDEX fax_mail_messages_sender ON fax_mail_messages (sender, received_at);
CREATE INDEX fax_mail_messages_account ON fax_mail_messages (account_id, received_at);

-- secret is sealed with the server secret.
CREATE TABLE fax_mail_secrets (
    account_id INTEGER PRIMARY KEY REFERENCES accounts (id) ON DELETE CASCADE,
    secret TEXT NOT NULL,
    created_at TEXT NOT NULL
);
