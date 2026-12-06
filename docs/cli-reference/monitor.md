## monitor

Listen, whisper and barge: a supervisor joins a live call.

### neopbx monitor sessions

List the listen-in sessions you may see.

```sh
neopbx monitor sessions [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/monitor/sessions`.

```sh
neopbx monitor sessions
```

### neopbx monitor set-mode

Change a listen-in session's mode.

```sh
neopbx monitor set-mode <id> --mode listen|whisper|barge [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the supervisor's call, from neopbx monitor sessions |

| Flag | What it is |
|---|---|
| `--mode listen\|whisper\|barge` | how the supervisor takes part (required) |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `PATCH /api/monitor/sessions/{id}`.

```sh
neopbx monitor set-mode 9d0c2b7a11e4f350 --mode barge
```

### neopbx monitor settings

Show the listen-in settings.

```sh
neopbx monitor settings [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/settings/monitor`.

```sh
neopbx monitor settings
```

### neopbx monitor start

Listen, whisper or barge into a live call; your device rings first.

Needs call.listen in the department of the party's extension, or being a supervisor of a queue the call went through. Never on an emergency call. Without --extension it listens to the party that answered.

```sh
neopbx monitor start <id> --mode listen|whisper|barge [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the call's id, from neopbx calls live |

| Flag | What it is |
|---|---|
| `--mode listen\|whisper\|barge` | how you take part (required) |
| `--extension EXTENSION` | the party's extension id |
| `--device DEVICE` | your device that rings; every device of your extension when left out |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `POST /api/calls/{id}/monitor`.

```sh
neopbx monitor start 3f2a9c1e0b7d4a55 --mode listen
neopbx monitor start 3f2a9c1e0b7d4a55 --mode whisper --extension 6
```

### neopbx monitor stop

End a listen-in session; the call listened to goes on.

```sh
neopbx monitor stop <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the supervisor's call, from neopbx monitor sessions |

Needs a signed-in account; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; runs something on the server or a phone. Calls `DELETE /api/monitor/sessions/{id}`.

```sh
neopbx monitor stop 9d0c2b7a11e4f350 --yes
```

### neopbx monitor update-settings

Change the listen-in settings.

```sh
neopbx monitor update-settings --tone [flags]
```

| Flag | What it is |
|---|---|
| `--tone` | true plays a short tone into the call when someone starts to listen in (required) |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PATCH /api/settings/monitor`.

```sh
neopbx monitor update-settings --tone true
```
