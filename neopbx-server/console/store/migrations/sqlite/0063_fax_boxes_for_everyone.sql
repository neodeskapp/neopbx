-- Fax without setup (docs/fax.md#fax-boxes): every person with an
-- extension and every department has a fax box the server makes itself.
-- automatic marks those boxes: the server keeps one per extension and one
-- per department, and their name follows the person or the department
-- while name is ''. The two indexes keep a second one from being made
-- when two requests make the boxes at the same moment.
ALTER TABLE fax_boxes ADD COLUMN automatic INTEGER NOT NULL DEFAULT 0;

CREATE UNIQUE INDEX fax_boxes_automatic_user ON fax_boxes (extension_id) WHERE automatic = 1 AND kind = 'user';

CREATE UNIQUE INDEX fax_boxes_automatic_department ON fax_boxes (department_id) WHERE automatic = 1 AND kind = 'department';

-- The boxes of the people and departments that have none of their kind.
-- Existing boxes, numbers and fax detection stay as they are.
INSERT INTO fax_boxes (department_id, name, kind, extension_id, automatic, mail_members, created_at, updated_at)
SELECT e.department_id, '', 'user', e.id, 1, 1, strftime('%Y-%m-%dT%H:%M:%fZ', 'now'), strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
FROM extensions e
WHERE e.account_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM fax_boxes b WHERE b.kind = 'user' AND b.extension_id = e.id)
ORDER BY e.id;

INSERT INTO fax_boxes (department_id, name, kind, automatic, mail_members, created_at, updated_at)
SELECT d.id, '', 'department', 1, 1, strftime('%Y-%m-%dT%H:%M:%fZ', 'now'), strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
FROM departments d
WHERE NOT EXISTS (SELECT 1 FROM fax_boxes b WHERE b.kind = 'department' AND b.department_id = d.id)
ORDER BY d.id;

-- A new server lets every newly entered number listen for fax machines
-- (detect_new_numbers 'all', decision P104). A server that is updated
-- keeps what it did: its numbers entered from now on do not listen until
-- an admin changes the setting. A server with an account is one that was
-- set up before this update.
UPDATE server_config SET value = json_set(value, '$.detect_new_numbers', 'off')
WHERE key = 'fax.settings' AND json_valid(value);

INSERT INTO server_config (key, value, updated_at)
SELECT 'fax.settings', '{"detect_new_numbers":"off"}', strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
WHERE EXISTS (SELECT 1 FROM accounts) AND NOT EXISTS (SELECT 1 FROM server_config WHERE key = 'fax.settings');
