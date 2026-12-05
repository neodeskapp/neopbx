## calls

The call journal, the calls up now, and making and ending calls.

### neopbx calls export

Export the call journal as a CSV file, newest first.

Takes the filters of neopbx calls list and writes at most 100000 calls. Use -o to save the file. The export is written to the audit log.

```sh
neopbx calls export [flags]
```

| Flag | What it is |
|---|---|
| `--extension EXTENSION` | calls of this extension |
| `--direction DIRECTION` | internal, inbound, outbound or emergency |
| `--outcome OUTCOME` | answered, no_answer, busy |
| `--trunk TRUNK` | calls on this trunk |
| `--number NUMBER` | part of a number |
| `--department DEPARTMENT` | calls of this department |
| `--ended-by ENDED_BY` | caller, callee or system |
| `--from FROM` | started at or after, RFC 3339 |
| `--to TO` | started before, RFC 3339 |

Needs a signed-in account; only reads. Calls `GET /api/calls/export`.

```sh
neopbx calls export --direction inbound --from 2026-12-01T00:00:00.000Z -o calls.csv
```

### neopbx calls filters

List the departments, extensions and trunks the call log can filter by.

```sh
neopbx calls filters [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/calls/filters`.

```sh
neopbx calls filters --json
```

### neopbx calls hangup

End a live call.

```sh
neopbx calls hangup <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the call's id, from neopbx calls live |

Needs a signed-in account; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; runs something on the server or a phone. Calls `POST /api/calls/{id}/hangup`.

```sh
neopbx calls hangup 3f2a9c1e0b7d4a55 --yes
```

### neopbx calls list

List the call journal, newest first.

```sh
neopbx calls list [flags]
```

| Flag | What it is |
|---|---|
| `--extension EXTENSION` | calls of this extension |
| `--direction DIRECTION` | internal, inbound, outbound or emergency |
| `--outcome OUTCOME` | answered, no_answer, busy |
| `--trunk TRUNK` | calls on this trunk |
| `--number NUMBER` | part of a number |
| `--department DEPARTMENT` | calls of this department |
| `--ended-by ENDED_BY` | caller, callee or system |
| `--from FROM` | started at or after, RFC 3339 |
| `--to TO` | started before, RFC 3339 |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs a signed-in account; only reads. Calls `GET /api/calls`.

```sh
neopbx calls list --direction inbound --limit 20
```

### neopbx calls live

List the calls up now.

```sh
neopbx calls live [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/calls/live`.

```sh
neopbx calls live
```

### neopbx calls make

Make a call for an extension: its device rings, then the number is dialled.

```sh
neopbx calls make --number NUMBER [flags]
```

| Flag | What it is |
|---|---|
| `--number NUMBER` | the number to call (required) |
| `--extension EXTENSION` | the extension; your own when left out |
| `--device DEVICE` | only this device rings |
| `--anonymous` | hide the caller's number |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/calls`.

```sh
neopbx calls make --number 03023125999
```

### neopbx calls show

Show a call of the journal with its legs.

```sh
neopbx calls show <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the call's id |

Needs a signed-in account; only reads. Calls `GET /api/calls/{id}`.

```sh
neopbx calls show 3f2a9c1e0b7d4a55
```
