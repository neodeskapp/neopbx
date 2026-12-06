-- Who a call's outside legs count for in the call limits against toll
-- fraud: the extension that dialled, transferred or forwarded it, or
-- "department:<id>" for a DID or rule that points outside, and the
-- outside number in E.164 (#461). Calls dialled before count for their
-- caller as they did.
ALTER TABLE calls ADD COLUMN outside_for TEXT NOT NULL DEFAULT '';

ALTER TABLE calls ADD COLUMN outside_number TEXT NOT NULL DEFAULT '';

UPDATE calls SET outside_for = from_extension_id, outside_number = to_number WHERE direction = 'outbound' AND from_extension_id <> '';

CREATE INDEX calls_outside ON calls (outside_for, started_at);
