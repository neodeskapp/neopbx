-- Speech (docs/speech.md): what the speech engines made of a voicemail
-- message or a recording. The plain text stays in the message's and the
-- recording's own transcript column; this table adds the segments with
-- their times and channels, the language, the summary and how each was
-- made. A row belongs to exactly one message or recording and is deleted
-- with it, so transcripts and summaries follow the rights, retention and
-- deletion of what they were made of. Times are RFC 3339 text in UTC.
CREATE TABLE speech_results (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    voicemail_message_id INTEGER UNIQUE REFERENCES voicemail_messages (id) ON DELETE CASCADE,
    recording_id TEXT UNIQUE REFERENCES recordings (id) ON DELETE CASCADE,
    language TEXT NOT NULL DEFAULT '',
    segments TEXT NOT NULL DEFAULT '[]',
    transcript_engine TEXT NOT NULL DEFAULT '',
    transcript_model TEXT NOT NULL DEFAULT '',
    transcript_error TEXT NOT NULL DEFAULT '',
    transcribed_at TEXT,
    processing_ms INTEGER NOT NULL DEFAULT 0,
    audio_ms INTEGER NOT NULL DEFAULT 0,
    summary TEXT NOT NULL DEFAULT '',
    summary_state TEXT NOT NULL DEFAULT 'none',
    summary_engine TEXT NOT NULL DEFAULT '',
    summary_model TEXT NOT NULL DEFAULT '',
    summary_error TEXT NOT NULL DEFAULT '',
    summarized_at TEXT,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

-- A message whose mail waits for its transcript: the speech part sends it
-- once the transcript is there or failed, also after a restart.
ALTER TABLE voicemail_messages ADD COLUMN mail_waits INTEGER NOT NULL DEFAULT 0;
