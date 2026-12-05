# Where the settings frame comes from

Copied from neodeskapp/neodesk, `web-ui/src/lib/settings`, at commit 48f6d3f3d. Kept as NeoPBX's own code from here on: a fix
that NeoDesk gets later is copied over by hand.

Only the frame was kept: `SettingsPageFrame`, `SettingsLayout`, `SettingsToc`, `SettingsGrid`,
`RangeField`, `dirty.ts`, `reveal.ts`, `reveal-event.ts`, the search (`search.ts`, `search-index.ts`,
`search-terms.ts`), `tabs.ts` and `side-rows.css`. What changed:

- Every NeoDesk tab and setting is gone: the settings list starts empty, the places are the
  General tab and Your account, and a page that adds settings adds its rows.
- `placeAllowed` takes `can()` and the owner instead of NeoDesk's admin roles.
- `reveal.ts`: the id aliases start empty and can be passed in.
