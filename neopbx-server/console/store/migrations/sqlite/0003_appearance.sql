-- The console's appearance (console/branding): the pictures an admin
-- uploaded, the admin's own themes, and each account's light, dark or
-- system mode. The other appearance settings are rows of server_config
-- under branding.*. Times are RFC 3339 text in UTC.

-- An account's theme: '' follows the console's default, else light,
-- dark or system.
ALTER TABLE accounts ADD COLUMN theme TEXT NOT NULL DEFAULT '';

-- One uploaded picture per kind (logo, logo_dark, favicon). data is the
-- file as it is served: SVG markup is stored cleaned.
CREATE TABLE branding_files (
    kind TEXT PRIMARY KEY,
    content_type TEXT NOT NULL,
    data BLOB NOT NULL,
    sha256 TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

-- Themes an admin made: the colours of the light and the dark palette as
-- JSON objects of #rrggbb values.
CREATE TABLE branding_themes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    light TEXT NOT NULL,
    dark TEXT NOT NULL,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL
);

CREATE UNIQUE INDEX branding_themes_name ON branding_themes (lower(name));
