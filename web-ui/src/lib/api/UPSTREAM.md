# Where the API client comes from

Copied from neodeskapp/neodesk, `web-ui/src/lib/api`, at commit 48f6d3f3d. Kept as NeoPBX's own code from here on: a fix
that NeoDesk gets later is copied over by hand.

Only `client.ts`, `console.ts`, `impersonation.ts` and `accessibility.ts` were kept; every area file
of NeoDesk is gone. What changed:

- `client.ts`: no Node/Express layer: no `{}` body for empty writes, no login-redirect detection, no
  English message matching. Errors come as `{ success: false, error, code, permission }`; a refused
  CSRF token is `code: "csrf_invalid"`. `wrapped()` and `Ok` require `success: true`. The lenient
  `BoolLike`, `NumLike` and `Text` schemas are gone. Headers are `X-NeoPBX-Background` and
  `X-NeoPBX-Viewing-As`.
- `console.ts`: the NeoPBX bootstrap schema (API-NEEDS.md).
- `impersonation.ts`: only what the Sign in as bar needs (extend, stop, the tab channel).
