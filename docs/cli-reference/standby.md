## standby

The standby server: the role, the settings, a sync and a takeover.

### neopbx standby show

Show the role, the standby's settings and what it knows.

```sh
neopbx standby show [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/system/standby`.

```sh
neopbx standby show
```

### neopbx standby sync

Take and check the newest backup of the active server now.

```sh
neopbx standby sync [flags]
```

Needs the permission server.config; changes something, so the token needs read and write access. Calls `POST /api/system/standby/sync`.

```sh
neopbx standby sync
```

### neopbx standby take-over

Take over from the active server: restore its newest backup and restart.

```sh
neopbx standby take-over [flags]
```

Needs the permission backup.restore; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; runs something on the server or a phone. Calls `POST /api/system/standby/take-over`.

```sh
neopbx standby take-over --yes
```

### neopbx standby update

Change the role and the standby's settings. Give only what changes.

```sh
neopbx standby update [flags]
```

| Flag | What it is |
|---|---|
| `--role active\|standby` | active or standby |
| `--active-url ACTIVE_URL` | the active server's console address |
| `--target TARGET` | the backup target the active server copies to, from neopbx backups targets |
| `--sync-minutes N` | how often to look for a backup, 5 to 1440 |
| `--probe-seconds N` | how often to ask the active server, 10 to 600 |
| `--failures N` | failed checks in a row that count as down, 2 to 100 |
| `--auto` | take over by itself once the active server is down |
| `--hook HOOK` | absolute path of a script run before a takeover |
| `--passphrase-stdin` | read the passphrase from standard input (its first line), so it stays out of the command line |
| `--passphrase-fd N` | read the passphrase from the open file descriptor N, 3 or higher (its first line) |
| `--passphrase PASSPHRASE` | the passphrase of the active server's backups; prefer --passphrase-stdin |

Needs the permission backup.restore; changes something, so the token needs read and write access; changes who may do what. Calls `PUT /api/system/standby`.

```sh
neopbx standby update --role standby --active-url https://pbx.example.com --target 2 --passphrase-stdin < pass.txt
```
