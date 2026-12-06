-- Team chat, the message channels and SMS (docs/chat.md). Times are
-- timestamptz.

-- A person outside the company a channel reaches: an SMS sender. One row
-- per channel, address and department. opted_out_at is set while the
-- person asked not to get messages (STOP).
CREATE TABLE chat_contacts (
    id BIGSERIAL PRIMARY KEY,
    department_id BIGINT NOT NULL REFERENCES departments (id) ON DELETE CASCADE,
    channel TEXT NOT NULL,
    address TEXT NOT NULL,
    name TEXT NOT NULL DEFAULT '',
    opted_out_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL
);

CREATE UNIQUE INDEX chat_contacts_address ON chat_contacts (channel, address, department_id);

-- A conversation. kind is direct (two accounts), group (accounts in
-- chat_members), department (everyone with a membership in
-- department_id) or external (a contact through a channel). An external
-- conversation waits for its destination (an extension, a ring group or
-- a queue) until someone takes it (assignee_id), and ends closed.
CREATE TABLE chat_conversations (
    id BIGSERIAL PRIMARY KEY,
    kind TEXT NOT NULL,
    department_id BIGINT REFERENCES departments (id) ON DELETE CASCADE,
    title TEXT NOT NULL DEFAULT '',
    direct_key TEXT,
    created_by BIGINT REFERENCES accounts (id) ON DELETE SET NULL,
    channel TEXT NOT NULL DEFAULT '',
    channel_address TEXT NOT NULL DEFAULT '',
    contact_id BIGINT REFERENCES chat_contacts (id) ON DELETE CASCADE,
    state TEXT NOT NULL DEFAULT 'open',
    assignee_id BIGINT REFERENCES accounts (id) ON DELETE SET NULL,
    destination_kind TEXT NOT NULL DEFAULT '',
    destination_id TEXT NOT NULL DEFAULT '',
    closed_at TIMESTAMPTZ,
    closed_by BIGINT REFERENCES accounts (id) ON DELETE SET NULL,
    last_message_id BIGINT NOT NULL DEFAULT 0,
    last_message_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL
);

CREATE UNIQUE INDEX chat_conversations_direct ON chat_conversations (direct_key) WHERE direct_key IS NOT NULL;

CREATE UNIQUE INDEX chat_conversations_department ON chat_conversations (department_id) WHERE kind = 'department';

CREATE INDEX chat_conversations_assignee ON chat_conversations (assignee_id);

CREATE INDEX chat_conversations_contact ON chat_conversations (contact_id);

CREATE INDEX chat_conversations_last ON chat_conversations (last_message_at);

-- The members of a direct or group conversation and their role in it:
-- owner (made the group), admin or member.
CREATE TABLE chat_members (
    conversation_id BIGINT NOT NULL REFERENCES chat_conversations (id) ON DELETE CASCADE,
    account_id BIGINT NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    role TEXT NOT NULL DEFAULT 'member',
    joined_at TIMESTAMPTZ NOT NULL,
    PRIMARY KEY (conversation_id, account_id)
);

CREATE INDEX chat_members_account ON chat_members (account_id);

-- What an account has read of a conversation, whether it muted it, and
-- the newest message a mail digest told it about.
CREATE TABLE chat_reads (
    conversation_id BIGINT NOT NULL REFERENCES chat_conversations (id) ON DELETE CASCADE,
    account_id BIGINT NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    last_read_id BIGINT NOT NULL DEFAULT 0,
    read_at TIMESTAMPTZ,
    muted INTEGER NOT NULL DEFAULT 0,
    digest_sent_id BIGINT NOT NULL DEFAULT 0,
    PRIMARY KEY (conversation_id, account_id)
);

CREATE INDEX chat_reads_account ON chat_reads (account_id);

-- A message. author_kind is account, contact or system; a system line
-- has a code and its values instead of a body. direction is in or out
-- on an external conversation, with the channel's delivery state.
CREATE TABLE chat_messages (
    id BIGSERIAL PRIMARY KEY,
    conversation_id BIGINT NOT NULL REFERENCES chat_conversations (id) ON DELETE CASCADE,
    author_kind TEXT NOT NULL,
    author_id BIGINT REFERENCES accounts (id) ON DELETE SET NULL,
    author_name TEXT NOT NULL DEFAULT '',
    body TEXT NOT NULL DEFAULT '',
    reply_to_id BIGINT,
    system_code TEXT NOT NULL DEFAULT '',
    system_vars TEXT NOT NULL DEFAULT '',
    client_id TEXT NOT NULL DEFAULT '',
    direction TEXT NOT NULL DEFAULT '',
    delivery TEXT NOT NULL DEFAULT '',
    delivery_error TEXT NOT NULL DEFAULT '',
    provider_id TEXT NOT NULL DEFAULT '',
    attempts INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL,
    edited_at TIMESTAMPTZ,
    deleted_at TIMESTAMPTZ,
    deleted_by BIGINT REFERENCES accounts (id) ON DELETE SET NULL
);

CREATE INDEX chat_messages_conversation ON chat_messages (conversation_id, id);

CREATE INDEX chat_messages_created ON chat_messages (created_at);

CREATE INDEX chat_messages_provider ON chat_messages (provider_id);

CREATE INDEX chat_messages_delivery ON chat_messages (delivery);

-- The accounts a message names with @username.
CREATE TABLE chat_mentions (
    message_id BIGINT NOT NULL REFERENCES chat_messages (id) ON DELETE CASCADE,
    account_id BIGINT NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    PRIMARY KEY (message_id, account_id)
);

CREATE INDEX chat_mentions_account ON chat_mentions (account_id);

-- A file sent in a chat, kept in the media folder under chat/<token>.
-- message_id is empty from the upload until a message takes it, and after
-- the message was deleted; such files are swept.
CREATE TABLE chat_files (
    id BIGSERIAL PRIMARY KEY,
    token TEXT NOT NULL UNIQUE,
    uploader_id BIGINT REFERENCES accounts (id) ON DELETE SET NULL,
    message_id BIGINT REFERENCES chat_messages (id) ON DELETE SET NULL,
    name TEXT NOT NULL,
    media_type TEXT NOT NULL,
    size_bytes BIGINT NOT NULL,
    width INTEGER,
    height INTEGER,
    scan TEXT NOT NULL DEFAULT 'skipped',
    created_at TIMESTAMPTZ NOT NULL
);

CREATE INDEX chat_files_message ON chat_files (message_id);

-- A number (DID) that takes SMS, and where its messages go.
CREATE TABLE chat_sms_numbers (
    id BIGSERIAL PRIMARY KEY,
    did_id BIGINT NOT NULL UNIQUE REFERENCES dids (id) ON DELETE CASCADE,
    department_id BIGINT NOT NULL REFERENCES departments (id),
    destination_kind TEXT NOT NULL DEFAULT '',
    destination_id TEXT NOT NULL DEFAULT '',
    enabled INTEGER NOT NULL DEFAULT 1,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL
);

CREATE INDEX chat_sms_numbers_department ON chat_sms_numbers (department_id);

-- Quick replies for conversations with contacts, by category and
-- language; department_id empty is for every department.
CREATE TABLE chat_quick_replies (
    id BIGSERIAL PRIMARY KEY,
    department_id BIGINT REFERENCES departments (id) ON DELETE CASCADE,
    category TEXT NOT NULL DEFAULT '',
    language TEXT NOT NULL DEFAULT '',
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL
);

CREATE INDEX chat_quick_replies_department ON chat_quick_replies (department_id);

-- The nonces of signed provider webhooks seen in the last minutes, so a
-- replayed request is refused.
CREATE TABLE chat_webhook_nonces (
    nonce TEXT PRIMARY KEY,
    seen_at TIMESTAMPTZ NOT NULL
);

CREATE INDEX chat_webhook_nonces_seen ON chat_webhook_nonces (seen_at);

-- An account's own chat settings: whether missed messages come by mail
-- when the server sends digests.
CREATE TABLE chat_preferences (
    account_id BIGINT PRIMARY KEY NOT NULL REFERENCES accounts (id) ON DELETE CASCADE,
    digest_mail INTEGER NOT NULL DEFAULT 1,
    updated_at TIMESTAMPTZ NOT NULL
);
