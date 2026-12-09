-- A provider has no lookup like the directory's, so a provider account
-- keeps signing in by passkey, and its sessions, app sessions and API
-- tokens keep working, after the person left the provider. With
-- fresh_sign_in_days (0: off) an account must have signed in at its
-- provider within that many days (docs/identity.md); provider_signed_in_at
-- is its last sign-in or step-up there. Accounts from before start from
-- their last sign-in of any kind.
ALTER TABLE oidc_providers ADD COLUMN fresh_sign_in_days INTEGER NOT NULL DEFAULT 0;
ALTER TABLE accounts ADD COLUMN provider_signed_in_at TIMESTAMPTZ;

UPDATE accounts SET provider_signed_in_at = last_sign_in_at WHERE identity_source = 'oidc';
