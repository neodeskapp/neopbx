-- The job "directory entries" and the directory sign-in follow an entry by
-- its unique id (entryUUID, objectGUID; docs/identity.md), which the
-- account keeps as "<attribute>:<value>" in directory_entry_id ('' until
-- the job or a sign-in reads it). An entry found by its id under a new DN
-- is the same person; an entry at the account's DN with another id is
-- another person.
ALTER TABLE accounts ADD COLUMN directory_entry_id TEXT NOT NULL DEFAULT '';
CREATE INDEX accounts_directory_entry_id ON accounts (directory_entry_id) WHERE directory_entry_id <> '';

-- directory_unchecked_since is when the job first could not check the
-- account's entry (the directory refused the search, could not be
-- reached, or its answer proved nothing); directory_unchecked_late is set
-- once that lasted longer than the directory's unchecked_alert_hours, for
-- the Admin home and People.
ALTER TABLE accounts ADD COLUMN directory_unchecked_since TIMESTAMPTZ;
ALTER TABLE accounts ADD COLUMN directory_unchecked_late INTEGER NOT NULL DEFAULT 0;
