## updates

Updates of the server: what is available, installing a signed release, the channel.

### neopbx updates cancel

Take back an install a native server has not started yet.

```sh
neopbx updates cancel [flags]
```

Needs the permission server.config; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/system/updates/request`.

```sh
neopbx updates cancel --yes
```

### neopbx updates check

Look for a newer signed release now.

```sh
neopbx updates check [flags]
```

Needs the permission server.config; changes something, so the token needs read and write access. Calls `POST /api/system/updates/check`.

```sh
neopbx updates check
```

### neopbx updates go-back

On the VM image: go back to the version before the last update, with the database as it was before it.

Changes made since the update are lost. Only while the version the last update installed runs; other installs answer update_by_manager.

```sh
neopbx updates go-back [flags]
```

Needs the permission server.config; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `POST /api/system/updates/go-back`.

```sh
neopbx updates go-back --yes
```

### neopbx updates install

Install the newest release: the server checks its signature, swaps its binary and restarts.

On a native install the root unit installs it; a Docker install is updated by its manager and answers update_by_manager. The old binary comes back when the new one does not start.

```sh
neopbx updates install [flags]
```

Needs the permission server.config; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/system/updates/install`.

```sh
neopbx updates install
```

### neopbx updates set-settings

Change the channel or the daily check. Give only what changes.

```sh
neopbx updates set-settings [flags]
```

| Flag | What it is |
|---|---|
| `--channel stable\|prerelease` | stable, or prerelease for release candidates too |
| `--check` | look for a release once a day |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PUT /api/settings/updates`.

```sh
neopbx updates set-settings --channel prerelease
```

### neopbx updates settings

Show the channel and whether the server looks for releases daily.

```sh
neopbx updates settings [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/settings/updates`.

```sh
neopbx updates settings
```

### neopbx updates status

Show the running version, the last check, what is available and how it is installed.

```sh
neopbx updates status [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/system/updates`.

```sh
neopbx updates status
```
