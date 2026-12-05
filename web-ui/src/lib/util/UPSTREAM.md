# Where the helpers comes from

Copied from neodeskapp/neodesk, `web-ui/src/lib/util`, at commit 48f6d3f3d. Kept as NeoPBX's own code from here on: a fix
that NeoDesk gets later is copied over by hand.

What changed:

- Removed: `app-links.ts` (remote desktop app links) and `wake-route.ts` (wake-on-LAN).
- `display.ts`: the platform helpers and the device icons are gone; avatar addresses take store
  ids (lowercase letters and digits).
- `storage.ts`: the keys are `neopbx_*`; the keys of NeoDesk's old pages are gone.
- `links.ts`: NeoPBX's documentation and repository; no Discord, no brand guide.
