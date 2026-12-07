-- A person's own devices (docs/own-devices.md): every browser, desktop app
-- install and phone app is a device of its own. The client keeps a random
-- id and sends it when it asks for credentials; client_id is '' for a
-- device an admin made. client_kind is web, desktop or mobile for a
-- device a client made, '' otherwise. last_seen_at is when the client
-- last asked for credentials or opened its socket. Times are RFC 3339
-- text in UTC.
ALTER TABLE devices ADD COLUMN client_id TEXT NOT NULL DEFAULT '';
ALTER TABLE devices ADD COLUMN client_kind TEXT NOT NULL DEFAULT '';
ALTER TABLE devices ADD COLUMN last_seen_at TEXT;

CREATE UNIQUE INDEX devices_client ON devices (extension_id, client_id) WHERE client_id <> '';

-- Web devices the web caller made before its credentials expired had no
-- end (#328); the expiry job gives them a password nobody receives.
UPDATE devices SET credential_expires_at = '2000-01-01T00:00:00.000Z'
    WHERE kind IN ('web', 'app') AND name = 'Web caller' AND credential_expires_at IS NULL;
