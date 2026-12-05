-- Passkeys and security keys (WebAuthn credentials) of accounts
-- (console/passkeys). record is the WebAuthn library's credential as
-- JSON: public key, sign counter, flags, transports. No secret is stored:
-- the private key never leaves the authenticator. passwordless says the
-- authenticator keeps the credential and verified the person when it was
-- made, so it can sign in without a password.
CREATE TABLE passkeys (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    account_id INTEGER NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    credential_id TEXT NOT NULL,
    rp_id TEXT NOT NULL,
    name TEXT NOT NULL,
    record TEXT NOT NULL,
    passwordless INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL,
    last_used_at TEXT
);

CREATE UNIQUE INDEX passkeys_credential ON passkeys (credential_id);

CREATE INDEX passkeys_account ON passkeys (account_id);

-- A random user handle per account, which an authenticator keeps with a
-- discoverable credential and hands back at a sign-in without a username.
-- It tells nothing about the account, and an id used again after a
-- deletion matches no old passkey.
CREATE TABLE passkey_user_handles (
    account_id INTEGER PRIMARY KEY NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    handle TEXT NOT NULL
);

CREATE UNIQUE INDEX passkey_user_handles_handle ON passkey_user_handles (handle);

-- A ceremony between the options the browser gets and the answer it
-- sends: the challenge (data, the library's session data as JSON), what
-- it is for, the account, and what it is bound to (a session, a sign-in
-- challenge, or nothing for a sign-in without a username). A ceremony
-- works once, until expires_at.
CREATE TABLE passkey_ceremonies (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    token_hash TEXT NOT NULL,
    purpose TEXT NOT NULL,
    account_id INTEGER REFERENCES accounts (id) ON DELETE CASCADE,
    binding TEXT NOT NULL DEFAULT '',
    rp_id TEXT NOT NULL,
    origin TEXT NOT NULL,
    data TEXT NOT NULL,
    created_at TEXT NOT NULL,
    expires_at TEXT NOT NULL
);

CREATE UNIQUE INDEX passkey_ceremonies_token ON passkey_ceremonies (token_hash);
