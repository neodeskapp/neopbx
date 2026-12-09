-- Discord voice channels (docs/discord.md): the bots the phone system
-- joins voice channels with, the channels callers can dial and who gets
-- in.
--
-- token is the bot's token sealed with the server secret; no route
-- answers it. user_id and application_id are the bot's ids as Discord
-- answered them when the token was saved.
CREATE TABLE discord_bots (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    token TEXT NOT NULL,
    user_id TEXT NOT NULL DEFAULT '',
    application_id TEXT NOT NULL DEFAULT '',
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

-- A voice channel callers can dial on its internal number, and from
-- outside where a number or inbound rule points at it. inside_everyone
-- lets every department's people in (with the permission discord.use);
-- else discord_channel_departments lists them. outside_people lets a
-- person's own mobile number in from outside; discord_channel_callers
-- lists other numbers (E.164). pin is hashed (package pinhash), ""
-- for none. show_caller_name puts a known caller's name into the bot's
-- nickname. max_minutes ends a call after that long, 0 for no limit.
CREATE TABLE discord_channels (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    department_id INTEGER NOT NULL REFERENCES departments (id),
    bot_id INTEGER NOT NULL REFERENCES discord_bots (id),
    guild_id TEXT NOT NULL,
    guild_name TEXT NOT NULL DEFAULT '',
    channel_id TEXT NOT NULL,
    channel_name TEXT NOT NULL DEFAULT '',
    number TEXT NOT NULL,
    name TEXT NOT NULL,
    inside_everyone INTEGER NOT NULL DEFAULT 0,
    outside_people INTEGER NOT NULL DEFAULT 1,
    pin TEXT NOT NULL DEFAULT '',
    show_caller_name INTEGER NOT NULL DEFAULT 0,
    max_minutes INTEGER NOT NULL DEFAULT 180,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);
CREATE UNIQUE INDEX discord_channels_channel ON discord_channels (channel_id);
CREATE UNIQUE INDEX discord_channels_number ON discord_channels (number);
CREATE INDEX discord_channels_bot ON discord_channels (bot_id);

CREATE TABLE discord_channel_departments (
    channel_id INTEGER NOT NULL REFERENCES discord_channels (id) ON DELETE CASCADE,
    department_id INTEGER NOT NULL REFERENCES departments (id) ON DELETE CASCADE,
    PRIMARY KEY (channel_id, department_id)
);

CREATE TABLE discord_channel_callers (
    channel_id INTEGER NOT NULL REFERENCES discord_channels (id) ON DELETE CASCADE,
    number TEXT NOT NULL,
    PRIMARY KEY (channel_id, number)
);
