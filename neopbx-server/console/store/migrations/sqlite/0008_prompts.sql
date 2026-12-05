-- Prompt sets and the recordings admins upload (console/media, docs/prompts.md).
-- The sound packs themselves are files in the media folder, not rows.
-- Times are RFC 3339 text in UTC.

-- A prompt set: recordings that take the place of the sound packs' prompts.
-- Each belongs to a department (in multi-company mode, a company); the
-- default set, which this migration makes in the default department, is the
-- one calls use until a department or a feature names another.
CREATE TABLE prompt_sets (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    department_id INTEGER NOT NULL REFERENCES departments (id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    is_default INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX prompt_sets_name ON prompt_sets (department_id, lower(name));

CREATE UNIQUE INDEX prompt_sets_one_default ON prompt_sets (is_default) WHERE is_default = 1;

CREATE INDEX prompt_sets_department ON prompt_sets (department_id);

INSERT INTO prompt_sets (department_id, name, is_default, created_at, updated_at)
    SELECT id, 'Standard', 1, '2026-12-05T00:00:00.000Z', '2026-12-05T00:00:00.000Z' FROM departments WHERE is_default = 1;

-- One recording per set, language and sound. folder is the recording's
-- folder under the media folder (custom/<id>), with the converted files and
-- the upload as it came (original.wav or original.mp3).
CREATE TABLE prompt_recordings (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    set_id INTEGER NOT NULL REFERENCES prompt_sets (id) ON DELETE CASCADE,
    language TEXT NOT NULL,
    sound_id TEXT NOT NULL,
    folder TEXT NOT NULL,
    original_name TEXT NOT NULL,
    original_type TEXT NOT NULL,
    original_bytes INTEGER NOT NULL,
    duration_ms INTEGER NOT NULL,
    uploaded_by INTEGER REFERENCES accounts (id) ON DELETE SET NULL,
    created_at TEXT NOT NULL
);

CREATE UNIQUE INDEX prompt_recordings_sound ON prompt_recordings (set_id, language, sound_id);
