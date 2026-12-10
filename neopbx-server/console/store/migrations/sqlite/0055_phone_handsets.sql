-- DECT handsets of a base (docs/provisioning.md, "DECT bases"): handset 1
-- uses the base's own device (phones.device_id), each further handset its
-- own device, so every handset rings for its own extension. A device is
-- on one phone or one handset at most; the store checks it across both
-- tables, the unique index holds it among handsets.
CREATE TABLE phone_handsets (
    phone_id INTEGER NOT NULL REFERENCES phones (id) ON DELETE CASCADE,
    slot INTEGER NOT NULL,
    device_id INTEGER NOT NULL REFERENCES devices (id) ON DELETE CASCADE,
    PRIMARY KEY (phone_id, slot)
);

CREATE UNIQUE INDEX phone_handsets_device ON phone_handsets (device_id);
