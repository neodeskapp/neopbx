-- A password link an admin made works only while its maker may still
-- manage the account with the permission the link was made with
-- (docs/people.md, Password links). maker_permission is account.edit, or
-- account.create for the first link of a new account, and '' for a link
-- the person asked for on the sign-in page, which has no maker.
ALTER TABLE password_links ADD COLUMN maker_permission TEXT NOT NULL DEFAULT 'account.edit';

-- A link the person asked for has no maker and lives an hour.
UPDATE password_links SET maker_permission = ''
WHERE created_by IS NULL AND (julianday(expires_at) - julianday(created_at)) * 24 < 2;

-- The first link of a new account was made in the same instant as the account.
UPDATE password_links SET maker_permission = 'account.create'
WHERE created_by IS NOT NULL
    AND created_at = (SELECT a.created_at FROM accounts a WHERE a.id = password_links.account_id);

-- A link of an admin without a recorded maker cannot be checked: it ends
-- now, and the audit log says so for every link that was still open.
INSERT INTO audit_log (at, via, action, target_type, target_id, details)
SELECT strftime('%Y-%m-%dT%H:%M:%fZ', 'now'), 'system', 'account.password_link_ended', 'account',
    CAST(account_id AS TEXT), '{"reason":"no_maker"}'
FROM password_links
WHERE created_by IS NULL AND maker_permission <> '' AND used_at IS NULL
    AND expires_at > strftime('%Y-%m-%dT%H:%M:%fZ', 'now');

DELETE FROM password_links WHERE created_by IS NULL AND maker_permission <> '' AND used_at IS NULL;
