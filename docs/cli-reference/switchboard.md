## switchboard

The receptionist's view: extensions, their calls and the calls that wait.

### neopbx switchboard show

Show every extension you may see with its presence and calls.

```sh
neopbx switchboard show [flags]
```

Needs the permission presence.view; only reads. Calls `GET /api/switchboard`.

```sh
neopbx switchboard show
neopbx switchboard show --json
```
