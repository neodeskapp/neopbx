-- Fax detection for a line (#1308): calls of the trunk for a number no DID
-- of it knows are listened to and a fax machine goes into the box.
CREATE TABLE fax_line_detection (
    trunk_id INTEGER PRIMARY KEY NOT NULL REFERENCES trunks (id) ON DELETE CASCADE,
    box_id INTEGER NOT NULL REFERENCES fax_boxes (id) ON DELETE CASCADE,
    updated_at TEXT NOT NULL
);

CREATE INDEX fax_line_detection_box ON fax_line_detection (box_id);
