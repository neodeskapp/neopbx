# Where the strings and formats runtime comes from

Copied from neodeskapp/neodesk, `web-ui/src/lib/i18n`, at commit 48f6d3f3d. Kept as NeoPBX's own code from here on: a fix
that NeoDesk gets later is copied over by hand.

What changed:

- `currencies.ts` came from `web-ui/src/lib/serverarea/currencies.ts`, so `format.ts` needs no
  NeoDesk area.
- The language is saved with `PUT /api/console/language` instead of `POST /api/i18n/set/:code`.
- Comments name the NeoPBX language files and API-NEEDS.md instead of NeoDesk's server.
