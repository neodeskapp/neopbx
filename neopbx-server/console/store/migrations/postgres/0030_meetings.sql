-- Video meetings (docs/meetings.md): meetings, their invitees, the
-- participants of each session, the chat of a meeting and its recordings.
-- Times are timestamptz.

-- A meeting: a personal room, a scheduled meeting or an ad hoc one. link
-- is the unguessable id in the meeting's address, number the meeting
-- number callers enter by phone. passcode is sealed with a key made from
-- the server secret, '' when the meeting has none. session counts the
-- times the meeting was held; participants belong to one session.
CREATE TABLE meetings (
    id BIGSERIAL PRIMARY KEY,
    department_id BIGINT NOT NULL REFERENCES departments (id) ON DELETE CASCADE,
    organiser_id BIGINT REFERENCES accounts (id) ON DELETE SET NULL,
    kind TEXT NOT NULL,
    title TEXT NOT NULL,
    description TEXT NOT NULL DEFAULT '',
    link TEXT NOT NULL UNIQUE,
    number TEXT NOT NULL UNIQUE,
    passcode TEXT NOT NULL DEFAULT '',
    profile TEXT NOT NULL DEFAULT 'meeting',
    lobby INTEGER NOT NULL DEFAULT 0,
    locked INTEGER NOT NULL DEFAULT 0,
    wait_for_organiser INTEGER NOT NULL DEFAULT 0,
    allow_guests INTEGER NOT NULL DEFAULT 1,
    allow_audio INTEGER NOT NULL DEFAULT 1,
    allow_video INTEGER NOT NULL DEFAULT 1,
    allow_screen_share INTEGER NOT NULL DEFAULT 1,
    allow_chat INTEGER NOT NULL DEFAULT 1,
    starts_at TIMESTAMPTZ,
    ends_at TIMESTAMPTZ,
    time_zone TEXT NOT NULL DEFAULT '',
    session INTEGER NOT NULL DEFAULT 1,
    live_since TIMESTAMPTZ,
    ended_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL
);

CREATE INDEX meetings_department ON meetings (department_id);

CREATE INDEX meetings_organiser ON meetings (organiser_id);

-- One personal room per account.
CREATE UNIQUE INDEX meetings_personal ON meetings (organiser_id) WHERE kind = 'personal';

-- Who a scheduled meeting invites by mail. role is participant or
-- co_organiser; an invitee with an account of this server names it.
CREATE TABLE meeting_invitees (
    meeting_id BIGINT NOT NULL REFERENCES meetings (id) ON DELETE CASCADE,
    email TEXT NOT NULL,
    name TEXT NOT NULL DEFAULT '',
    account_id BIGINT REFERENCES accounts (id) ON DELETE SET NULL,
    role TEXT NOT NULL DEFAULT 'participant',
    invited_at TIMESTAMPTZ,
    PRIMARY KEY (meeting_id, email)
);

-- One person in one session of a meeting: through a browser (with an
-- account or as a guest) or by phone. state is waiting, admitted, denied,
-- removed or left. key_hash is the SHA-256 of the participant's own key,
-- which the meeting page sends with every request.
CREATE TABLE meeting_participants (
    id BIGSERIAL PRIMARY KEY,
    meeting_id BIGINT NOT NULL REFERENCES meetings (id) ON DELETE CASCADE,
    session INTEGER NOT NULL,
    account_id BIGINT REFERENCES accounts (id) ON DELETE SET NULL,
    name TEXT NOT NULL,
    role TEXT NOT NULL,
    state TEXT NOT NULL,
    via TEXT NOT NULL,
    phone_number TEXT NOT NULL DEFAULT '',
    key_hash TEXT NOT NULL DEFAULT '',
    hand_raised INTEGER NOT NULL DEFAULT 0,
    in_room INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL,
    admitted_at TIMESTAMPTZ,
    left_at TIMESTAMPTZ
);

CREATE INDEX meeting_participants_meeting ON meeting_participants (meeting_id, session);

CREATE INDEX meeting_participants_key ON meeting_participants (key_hash);

-- The chat of a session. A later chat part takes this over through the
-- meetings.Chat seam.
CREATE TABLE meeting_messages (
    id BIGSERIAL PRIMARY KEY,
    meeting_id BIGINT NOT NULL REFERENCES meetings (id) ON DELETE CASCADE,
    session INTEGER NOT NULL,
    participant_id BIGINT REFERENCES meeting_participants (id) ON DELETE SET NULL,
    name TEXT NOT NULL,
    body TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL
);

CREATE INDEX meeting_messages_meeting ON meeting_messages (meeting_id, session, id);

-- A recording of a meeting made by the SFU's egress. state is starting,
-- recording, done or failed; file is the name in the recordings folder.
CREATE TABLE meeting_recordings (
    id BIGSERIAL PRIMARY KEY,
    meeting_id BIGINT NOT NULL REFERENCES meetings (id) ON DELETE CASCADE,
    department_id BIGINT NOT NULL REFERENCES departments (id) ON DELETE CASCADE,
    session INTEGER NOT NULL,
    egress_id TEXT NOT NULL DEFAULT '',
    state TEXT NOT NULL,
    file TEXT NOT NULL DEFAULT '',
    size_bytes BIGINT NOT NULL DEFAULT 0,
    duration_ms BIGINT NOT NULL DEFAULT 0,
    started_by TEXT NOT NULL DEFAULT '',
    error TEXT NOT NULL DEFAULT '',
    started_at TIMESTAMPTZ NOT NULL,
    ended_at TIMESTAMPTZ
);

CREATE INDEX meeting_recordings_meeting ON meeting_recordings (meeting_id);

CREATE INDEX meeting_recordings_egress ON meeting_recordings (egress_id);
