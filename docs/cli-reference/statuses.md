## statuses

Statuses of extensions: available, away, do not disturb and two of your own, with a message and an end.

### neopbx statuses get

Show an extension's status.

```sh
neopbx statuses get <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the extension's id, from neopbx extensions list or neopbx statuses mine |

Needs a signed-in account; only reads. Calls `GET /api/extensions/{id}/status`.

```sh
neopbx statuses get 5
```

### neopbx statuses list

List the statuses of the extensions you may see.

```sh
neopbx statuses list [flags]
```

| Flag | What it is |
|---|---|
| `--status available\|away\|dnd\|custom_1\|custom_2` | only extensions with this status |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs a signed-in account; only reads. Calls `GET /api/statuses`.

```sh
neopbx statuses list
neopbx statuses list --status dnd --value number
```

### neopbx statuses mine

Show the status of your own extension.

```sh
neopbx statuses mine [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/me/status`.

```sh
neopbx statuses mine
neopbx statuses mine --value extension_id
```

### neopbx statuses names

Show the server's names of the two custom statuses.

```sh
neopbx statuses names [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/status-settings`.

```sh
neopbx statuses names
```

### neopbx statuses set

Set an extension's status.

With --until or --duration-seconds the status is temporary and then becomes --revert-to, by default the status before.

```sh
neopbx statuses set <id> --status available|away|dnd|custom_1|custom_2 [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the extension's id, from neopbx extensions list or neopbx statuses mine |

| Flag | What it is |
|---|---|
| `--status available\|away\|dnd\|custom_1\|custom_2` | the new status (required) |
| `--message MESSAGE` | a message people see with the status, up to 120 characters |
| `--until UNTIL` | when the status ends, RFC 3339 |
| `--duration-seconds N` | how long the status lasts, at least 60 |
| `--revert-to available\|away\|dnd\|custom_1\|custom_2` | the status after a temporary one |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `PUT /api/extensions/{id}/status`.

```sh
neopbx statuses set 5 --status dnd
neopbx statuses set 5 --status custom_1 --message "Back at 1 pm" --duration-seconds 3600
```

### neopbx statuses set-names

Rename the two custom statuses for the whole server.

```sh
neopbx statuses set-names [flags]
```

| Flag | What it is |
|---|---|
| `--custom-1 CUSTOM_1` | the name of the first; empty for Lunch |
| `--custom-2 CUSTOM_2` | the name of the second; empty for Business trip |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PATCH /api/status-settings`.

```sh
neopbx statuses set-names --custom-1 "Lunch break" --custom-2 "At a customer"
```
