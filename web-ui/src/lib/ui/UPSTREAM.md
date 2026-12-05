# Where the component library comes from

Copied from neodeskapp/neodesk, `web-ui/src/lib/ui`, at commit 48f6d3f3d. Kept as NeoPBX's own code from here on: a fix
that NeoDesk gets later is copied over by hand.

What changed:

- Removed: `OsIcon`, `Platform`, `ConnectionDiagram`, `Terminal` and `terminal.ts` (devices and the
  remote viewer), and in `ui/settings` the `OrgPicker` and `pickers.ts` (organizations, relay
  servers, NeoDesk's roles).
- `User` no longer knows erased accounts; `ReadOnlyHint` asks for the owner (`session.isOwner`)
  instead of the super admin.
- Comments no longer point at NeoDesk's old Node console (`components.css`, the guides); examples
  name extensions and trunks instead of devices.
