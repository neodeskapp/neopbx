-- A push subscription belongs to the session that made it and goes with
-- it: after a sign-out, or when the session ends, the browser gets no more
-- calls of that person (#464). Subscriptions from before had no session;
-- the web caller makes them again when push is switched on.
DELETE FROM push_subscriptions;

ALTER TABLE push_subscriptions ADD COLUMN session_id INTEGER REFERENCES sessions (id) ON DELETE CASCADE;

CREATE INDEX push_subscriptions_session ON push_subscriptions (session_id);
