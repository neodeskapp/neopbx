-- Department-scoped live chat visitor blocks (docs/live-chat.md): keep the
-- actor's display name on the block (survives account removal) and index the
-- end time for expiry lookups and housekeeping. Existing server-wide blocks
-- created from the Live chat page before this change cannot be reliably told
-- apart from manual server-wide blocks on security_addresses (which carries no
-- department_id and shares source = 'manual'), so they stay on the attack
-- protection address list until they expire or a system admin removes them.
ALTER TABLE chat_widget_blocks ADD COLUMN created_by_name TEXT NOT NULL DEFAULT '';
CREATE INDEX chat_widget_blocks_expires ON chat_widget_blocks (expires_at);
