## notifications

The notifications of the account the token acts as.

### neopbx notifications list

List your newest notifications.

```sh
neopbx notifications list [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs a signed-in account; only reads. Calls `GET /api/notifications`.

```sh
neopbx notifications list
neopbx notifications list --value unread
```

### neopbx notifications read

Mark one notification read.

```sh
neopbx notifications read <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the notification's id, from neopbx notifications list |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `POST /api/notifications/{id}/read`.

```sh
neopbx notifications read 12
```

### neopbx notifications read-all

Mark every notification read.

```sh
neopbx notifications read-all [flags]
```

Needs a signed-in account; changes something, so the token needs read and write access. Calls `POST /api/notifications/read-all`.

```sh
neopbx notifications read-all
```
