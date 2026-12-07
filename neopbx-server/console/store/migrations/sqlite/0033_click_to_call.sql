-- Click to call (docs/apps.md): the browser extension pairs with the
-- server and gets an API token made for one purpose. Times are RFC 3339
-- text in UTC.

-- The purpose of a token: '' for a token people make, 'click_to_call' for
-- the extension's, which places calls from its account's own extension
-- and reaches nothing else.
ALTER TABLE api_tokens ADD COLUMN purpose TEXT NOT NULL DEFAULT '';

-- A pairing the extension started. The extension holds the poll secret
-- and shows the person the code; the store keeps only their SHA-256. A
-- signed-in person who types the code approves or denies the pairing;
-- the extension's next poll then gets the token once (status delivered).
CREATE TABLE click_to_call_pairings (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    public_id TEXT NOT NULL,
    secret_hash TEXT NOT NULL,
    code_hash TEXT NOT NULL,
    client_name TEXT NOT NULL,
    client_ip TEXT NOT NULL DEFAULT '',
    status TEXT NOT NULL,
    account_id INTEGER REFERENCES accounts (id) ON DELETE CASCADE,
    token_id TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    expires_at TEXT NOT NULL,
    decided_at TEXT
);

CREATE UNIQUE INDEX click_to_call_pairings_public_id ON click_to_call_pairings (public_id);

CREATE UNIQUE INDEX click_to_call_pairings_code ON click_to_call_pairings (code_hash);
