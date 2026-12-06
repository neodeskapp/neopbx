ALTER TABLE oidc_providers ADD COLUMN icon_data BYTEA;
ALTER TABLE oidc_providers ADD COLUMN icon_content_type TEXT NOT NULL DEFAULT '';
ALTER TABLE oidc_providers ADD COLUMN icon_sha256 TEXT NOT NULL DEFAULT '';
