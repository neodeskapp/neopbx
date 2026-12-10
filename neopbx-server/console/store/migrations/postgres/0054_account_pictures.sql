-- A person's profile picture (console/pictures). The server keeps its own
-- copy, decoded and encoded again, as a square in two sizes: small for
-- lists, large for a person's page and call screens. source says where it
-- came from: upload (the person), admin, provider (the sign-in provider's
-- picture claim) or directory (the photo of the directory entry); version
-- is "" when the person has no picture. source_ref is a hash of the last
-- provider or directory picture the server saw: one the person removed is
-- not taken again until the provider's changes.
CREATE TABLE account_pictures (
    account_id BIGINT PRIMARY KEY NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    source TEXT NOT NULL DEFAULT '',
    version TEXT NOT NULL DEFAULT '',
    content_type TEXT NOT NULL DEFAULT '',
    small BYTEA,
    large BYTEA,
    source_ref TEXT NOT NULL DEFAULT '',
    updated_at TIMESTAMPTZ NOT NULL
);
