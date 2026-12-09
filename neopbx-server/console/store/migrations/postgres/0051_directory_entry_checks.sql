-- The job "directory entries" (console/identity, CheckEntries) asks the
-- directory for the entry of every directory account. directory_gone_since
-- is when it first heard that the entry is gone; it disables the account
-- only when it hears so again a run later. directory_disabled_at is set on
-- an account the job disabled, so the job enables it again when the entry
-- is back; an admin's enable or disable clears it (docs/identity.md).
ALTER TABLE accounts ADD COLUMN directory_gone_since TIMESTAMPTZ;
ALTER TABLE accounts ADD COLUMN directory_disabled_at TIMESTAMPTZ;
