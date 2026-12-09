-- A Discord channel may let in every caller from outside whose number is
-- shown (docs/discord.md); withheld numbers stay out and the PIN, when
-- the channel has one, is still asked.
ALTER TABLE discord_channels ADD COLUMN outside_anyone INTEGER NOT NULL DEFAULT 0;
