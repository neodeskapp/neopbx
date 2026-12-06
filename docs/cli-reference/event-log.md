## event-log

The server's event log and how long the logs are kept.

### neopbx event-log export

Export the server's events as a CSV file.

```sh
neopbx event-log export [flags]
```

| Flag | What it is |
|---|---|
| `--level error\|warning\|info` | only this level |
| `--source server\|asterisk\|trunk\|certificate\|backup\|security\|reports` | only this source |
| `--search SEARCH` | part of the code or of a value |
| `--from FROM` | at or after, RFC 3339 |
| `--to TO` | before, RFC 3339 |

Needs the permission log.view; only reads. Calls `GET /api/event-log/export`.

```sh
neopbx event-log export --level error -o errors.csv
```

### neopbx event-log list

List the server's events, newest first.

```sh
neopbx event-log list [flags]
```

| Flag | What it is |
|---|---|
| `--level error\|warning\|info` | only this level |
| `--source server\|asterisk\|trunk\|certificate\|backup\|security\|reports` | only this source |
| `--search SEARCH` | part of the code or of a value |
| `--from FROM` | at or after, RFC 3339 |
| `--to TO` | before, RFC 3339 |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission log.view; only reads. Calls `GET /api/event-log`.

```sh
neopbx event-log list --level error
neopbx event-log list --source trunk --limit 20
```

### neopbx event-log purge

Delete every event of the event log.

```sh
neopbx event-log purge [flags]
```

Needs the permission server.config; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/event-log`.

```sh
neopbx event-log purge --yes
```

### neopbx event-log retention

Show how many days the event log, the agents' states and the report runs are kept.

```sh
neopbx event-log retention [flags]
```

Needs the permission log.view; only reads. Calls `GET /api/settings/logs`.

```sh
neopbx event-log retention
```

### neopbx event-log set-retention

Change how many days the logs are kept. Give only what changes.

```sh
neopbx event-log set-retention [flags]
```

| Flag | What it is |
|---|---|
| `--events N` | days the event log keeps an event, 1 to 3650 |
| `--agent-states N` | days the agents' states are kept |
| `--report-runs N` | days the runs of scheduled reports are kept |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PUT /api/settings/logs`.

```sh
neopbx event-log set-retention --events 30
```
