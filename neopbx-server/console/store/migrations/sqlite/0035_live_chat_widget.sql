-- The live chat widget on a company's website (docs/live-chat.md): the
-- widgets, the visitors' sessions with what they see of a conversation,
-- and the addresses agents blocked. Times are RFC 3339 text in UTC.

-- A widget belongs to a department. public_key is the random name the
-- embed code carries; the JSON columns hold its look, texts, pre-chat
-- fields and allowed origins as the API writes them.
CREATE TABLE chat_widgets (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    department_id INTEGER NOT NULL REFERENCES departments (id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    public_key TEXT NOT NULL UNIQUE,
    enabled INTEGER NOT NULL DEFAULT 1,
    destination_kind TEXT NOT NULL DEFAULT '',
    destination_id TEXT NOT NULL DEFAULT '',
    call_enabled INTEGER NOT NULL DEFAULT 0,
    call_destination_kind TEXT NOT NULL DEFAULT '',
    call_destination_id TEXT NOT NULL DEFAULT '',
    schedule_id TEXT NOT NULL DEFAULT '',
    language TEXT NOT NULL DEFAULT '',
    allowed_origins TEXT NOT NULL DEFAULT '[]',
    look TEXT NOT NULL DEFAULT '{}',
    texts TEXT NOT NULL DEFAULT '{}',
    prechat TEXT NOT NULL DEFAULT '{}',
    offline_form INTEGER NOT NULL DEFAULT 1,
    offline_mail_to TEXT NOT NULL DEFAULT '',
    ratings_enabled INTEGER NOT NULL DEFAULT 1,
    transcript_enabled INTEGER NOT NULL DEFAULT 1,
    challenge TEXT NOT NULL DEFAULT 'proof_of_work',
    limits TEXT NOT NULL DEFAULT '{}',
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE INDEX chat_widgets_department ON chat_widgets (department_id);

-- A visitor's session with a widget. Only the SHA-256 of its token is
-- kept. conversation_id is the chat conversation it feeds.
CREATE TABLE chat_widget_sessions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    widget_id INTEGER NOT NULL REFERENCES chat_widgets (id) ON DELETE CASCADE,
    token_hash TEXT NOT NULL UNIQUE,
    address TEXT NOT NULL,
    user_agent TEXT NOT NULL DEFAULT '',
    page_url TEXT NOT NULL DEFAULT '',
    page_title TEXT NOT NULL DEFAULT '',
    referrer TEXT NOT NULL DEFAULT '',
    language TEXT NOT NULL DEFAULT '',
    name TEXT NOT NULL DEFAULT '',
    email TEXT NOT NULL DEFAULT '',
    phone TEXT NOT NULL DEFAULT '',
    conversation_id INTEGER,
    rating TEXT NOT NULL DEFAULT '',
    rating_comment TEXT NOT NULL DEFAULT '',
    offline INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL,
    last_seen_at TEXT NOT NULL,
    ended_at TEXT,
    ended_by TEXT NOT NULL DEFAULT ''
);

CREATE INDEX chat_widget_sessions_widget ON chat_widget_sessions (widget_id);

CREATE INDEX chat_widget_sessions_conversation ON chat_widget_sessions (conversation_id);

CREATE INDEX chat_widget_sessions_seen ON chat_widget_sessions (last_seen_at);

-- What a visitor sees of the conversation: their own messages (in), the
-- agents' answers (out) and the widget's own lines (system, a code).
CREATE TABLE chat_widget_messages (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    session_id INTEGER NOT NULL REFERENCES chat_widget_sessions (id) ON DELETE CASCADE,
    direction TEXT NOT NULL,
    author_name TEXT NOT NULL DEFAULT '',
    body TEXT NOT NULL DEFAULT '',
    system_code TEXT NOT NULL DEFAULT '',
    chat_message_id INTEGER,
    created_at TEXT NOT NULL
);

CREATE INDEX chat_widget_messages_session ON chat_widget_messages (session_id, id);

-- An address an agent blocked from the widgets of a department.
CREATE TABLE chat_widget_blocks (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    department_id INTEGER NOT NULL REFERENCES departments (id) ON DELETE CASCADE,
    address TEXT NOT NULL,
    reason TEXT NOT NULL DEFAULT '',
    created_by INTEGER REFERENCES accounts (id) ON DELETE SET NULL,
    created_at TEXT NOT NULL,
    expires_at TEXT
);

CREATE UNIQUE INDEX chat_widget_blocks_address ON chat_widget_blocks (department_id, address);
