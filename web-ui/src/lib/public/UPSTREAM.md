# Where the public page helpers comes from

Copied from neodeskapp/neodesk, `web-ui/src/lib/public`, at commit 48f6d3f3d. Kept as NeoPBX's own code from here on: a fix
that NeoDesk gets later is copied over by hand.

Only what the error pages and the public layout need was kept: `ErrorPage`, `ErrorView`,
`boot.svelte.ts`, `server-error.ts`, `returnUrl.ts`. The sign-in page, downloads, the
"Powered by" badge and the other public pages are gone. What changed:

- `ErrorPage` learns from the boot object (`signed_in`, `app_name`) whether there is a session,
  instead of asking `/api/auth/login-page`.
- `server-error.ts` reads `<meta name="neopbx-error">`.
- `ErrorView` shows the role by the name the server sends.
