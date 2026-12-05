## audit

The audit log: who changed what, when and from where.

### neopbx audit list

Show the audit log, newest first: who did what, when and from where.

A system role with audit.view sees every entry, others the entries of the departments audit.view reaches. The table cuts long details; --json shows them in full.

```sh
neopbx audit list [flags]
```

| Flag | What it is |
|---|---|
| `--action ACTION` | only this action (account.created), or every action under a prefix ending in a dot (account.) |
| `--actor-id ACTOR_ID` | only what this account did (its id) |
| `--target-type TARGET_TYPE` | only changes of this kind of record (account, department, role, token, session) |
| `--target-id TARGET_ID` | only changes of the record with this id |
| `--from FROM` | from this time on, RFC 3339 (2026-12-01T00:00:00Z) |
| `--to TO` | before this time, RFC 3339 |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission audit.view; only reads. Calls `GET /api/audit-log`.

```sh
neopbx audit list --limit 20
neopbx audit list --action token. --from 2026-12-01T00:00:00Z
neopbx audit list --all --json --output audit.json
```
