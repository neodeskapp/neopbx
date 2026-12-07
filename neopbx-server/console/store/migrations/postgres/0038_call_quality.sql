-- What a web or app device measured on its leg of a call, sent when the
-- call ended (docs/call-quality.md). One row per leg; the summary is the
-- JSON the device sent, checked by the server: numbers only, no audio and
-- no addresses. It goes with its call when the journal deletes it.
CREATE TABLE call_quality (
    call_id TEXT NOT NULL REFERENCES calls (id) ON DELETE CASCADE,
    channel_id TEXT NOT NULL,
    device_id TEXT NOT NULL,
    reported_at TIMESTAMPTZ NOT NULL,
    level TEXT NOT NULL,
    summary TEXT NOT NULL,
    PRIMARY KEY (call_id, channel_id)
);

CREATE INDEX call_quality_device ON call_quality (device_id, reported_at);
