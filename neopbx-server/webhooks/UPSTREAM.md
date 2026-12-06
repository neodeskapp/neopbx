# Upstream

Adapted from NeoDesk's `neodesk-server/console/integrations` at commit 48f6d3f3d
(`service.go`, `webhook.go`, `events.go`, `store.go`, `doc.go`).

What changed:

- Only webhooks: no notification channel presets (they are chat services by name, which the
  owner left out), no syslog targets, no ordered sinks, no ticket or inventory sinks, no
  routers, no device fields, no organizations or device groups.
- The scope is a department, as everywhere in NeoPBX.
- Events are NeoPBX's own: the live state, the call journal's record, queue numbers, route
  points and the audit log (`events.go`, `bridge.go`). The audit feed reads `audit_log` after a
  cursor; NeoPBX's audit log has no hash chain.
- The signing secret is made by the server, shown once and sealed with `auth.Sealer` instead of
  a key file of its own. No custom headers.
- Outgoing addresses go through `console/ssrfguard` with the webhook's allowed networks, so a
  private receiver needs its network named; redirects are not followed.
- The delivery log keeps the last attempt's request (headers and body) and answer (status,
  headers, the first 4 KB) instead of an excerpt only.
- Ids are store integers, times RFC 3339 text or timestamptz; no cluster claims beyond a lock
  time, because NeoPBX runs one process per store.
- Header names `X-NeoPBX-*`; a paused webhook raises `webhook.paused` for the other webhooks.
