## pbx

Asterisk under the server: the link's state, writing its configuration and restarting it.

### neopbx pbx apply

Write Asterisk's configuration now and reload the modules that read it.

The server does this by itself after every change; this command does it at once. Files that differ from the server's data are written again, files changed by hand included; the custom folder is never touched. Files Asterisk reads only at its start are named in restart_files: run neopbx pbx restart for them.

```sh
neopbx pbx apply [flags]
```

Needs the permission server.config; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/pbx/apply`.

```sh
neopbx pbx apply
neopbx pbx apply --value restart_needed
```

### neopbx pbx overview

Show the state of the phone system: the link to Asterisk, the calls now, the devices and the trunks.

Each part follows your permissions: devices by device.view and your own extension's, trunks by trunk.view, calls by call.view and your own.

```sh
neopbx pbx overview [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/overview`.

```sh
neopbx pbx overview
neopbx pbx overview --json
```

### neopbx pbx restart

Restart Asterisk, once no call is up or at once.

With --when idle Asterisk keeps taking calls and restarts once none is up; with --when now it restarts at once and ends every call. The server never restarts Asterisk by itself.

```sh
neopbx pbx restart --when idle|now [flags]
```

| Flag | What it is |
|---|---|
| `--when idle\|now` | idle: once no call is up; now: at once, ending every call (required) |

Needs the permission server.config; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; runs something on the server or a phone. Calls `POST /api/pbx/restart`.

```sh
neopbx pbx restart --when idle --yes
```

### neopbx pbx status

Show the link to Asterisk: whether it is up, the applied configuration and whether Asterisk needs a restart.

Also shows Asterisk's version and start, the last failed apply, NAT media warnings, and how many devices are registered and how many calls are up. On a server that runs without Asterisk only enabled is false.

```sh
neopbx pbx status [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/pbx/status`.

```sh
neopbx pbx status
neopbx pbx status --value restart
```
