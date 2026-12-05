# Where the shared state comes from

Copied from neodeskapp/neodesk, `web-ui/src/lib/state`, at commit 48f6d3f3d. Kept as NeoPBX's own code from here on: a fix
that NeoDesk gets later is copied over by hand.

What changed:

- Removed: `devicePanel.svelte.ts` and `custom-roles.svelte.ts` (the bootstrap sends the role's
  name as `role_label`).
- `session.svelte.ts`: reads the NeoPBX bootstrap (snake_case members in the `{ success, data }`
  envelope, API-NEEDS.md), `isOwner` instead of `isSuperAdmin`, no emergency mode, the boot object
  is `window.__NEOPBX_BOOT__`.
- `avatars.svelte.ts`: asks `GET /api/users/avatars` itself (it lived in NeoDesk's audit API file).
