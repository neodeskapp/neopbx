# Where this comes from

NeoDesk's `neodesk-server/console/passkeys` (with `passkeytest`) at commit 48f6d3f3d.

What changed:

- The tables come from the numbered migrations (`0004_passkeys.sql`) instead of `Ensure`, with
  `account_id` and RFC 3339 times; ids are strings in the API.
- A ceremony waits in the table `passkey_ceremonies` under a token the browser sends back (`Keep`,
  `Take`), bound to a session or a sign-in challenge. NeoDesk keeps it in the session's key-value
  data, which NeoPBX's sessions do not have, and a sign-in without a username has no session yet.
- Registration is split: `FinishRegistration` checks the answer, `Add` stores it on the caller's
  transaction, so the second factor, the recovery codes, the audit entry and the notice mail are
  written together.
- The relying party's name is NeoPBX; the configured address is `NEOPBX_PUBLIC_URL` or the saved
  `server.public_url`.
- `passkeytest` is copied unchanged apart from the module path.
