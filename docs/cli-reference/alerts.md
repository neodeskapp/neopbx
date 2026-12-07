## alerts

System notifications: which events of the event log are mailed to the admins.

### neopbx alerts show

Show which events are mailed, to whom and how often at most.

```sh
neopbx alerts show [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/settings/alerts`.

```sh
neopbx alerts show
```

### neopbx alerts test

Send a test notification to every recipient.

```sh
neopbx alerts test [flags]
```

Needs the permission server.config; changes something, so the token needs read and write access. Calls `POST /api/settings/alerts/test`.

```sh
neopbx alerts test
```

### neopbx alerts update

Change the system notifications. Give only what changes.

```sh
neopbx alerts update [flags]
```

| Flag | What it is |
|---|---|
| `--to-admins` | mail the owners and system admins with an address |
| `--addresses A,B` | the extra recipients, comma separated, at most 10; replaces the list |
| `--topics JSON` | topics to switch, as JSON: {"disk": true, "attack": false} |
| `--interval N` | least minutes between two mails about the same event, 5 to 1440 |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PUT /api/settings/alerts`.

```sh
neopbx alerts update --addresses oncall@example.com --interval 30
```
