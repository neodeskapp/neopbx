-- An account's e-mail address links a person who signs in through an
-- identity provider (Link accounts by e-mail address) only when the
-- address was proven to be the account's: an admin who may manage the
-- account set it, the person confirmed it through a mail sent to it, or
-- it came verified from the directory or the provider (docs/accounts.md,
-- E-mail addresses). Addresses from before are unconfirmed, except the
-- directory's.
ALTER TABLE accounts ADD COLUMN email_confirmed INTEGER NOT NULL DEFAULT 0;

UPDATE accounts SET email_confirmed = 1 WHERE identity_source = 'ldap' AND email <> '';

-- A change of the own address waits here until the mail's link confirms
-- it; the store keeps the SHA-256 of the link's token.
CREATE TABLE email_confirmations (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    token_hash TEXT NOT NULL,
    account_id INTEGER NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    email TEXT NOT NULL,
    created_at TEXT NOT NULL,
    expires_at TEXT NOT NULL
);

CREATE UNIQUE INDEX email_confirmations_token ON email_confirmations (token_hash);
CREATE INDEX email_confirmations_account ON email_confirmations (account_id);
