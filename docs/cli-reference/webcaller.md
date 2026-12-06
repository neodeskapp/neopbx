## webcaller

The web caller: what it offers you, the browsers that get your calls by push, and the push settings.

### neopbx webcaller me

Show your extension, your web device and what the web caller offers on this server.

```sh
neopbx webcaller me [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/webcaller/me`.

```sh
neopbx webcaller me
neopbx webcaller me --value features
```

### neopbx webcaller push

Show whether the server pushes incoming calls to browsers, with its public key.

```sh
neopbx webcaller push [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/webcaller/push`.

### neopbx webcaller push-list

List the browsers that get your incoming calls by push.

```sh
neopbx webcaller push-list [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs a signed-in account; only reads. Calls `GET /api/webcaller/push/subscriptions`.

### neopbx webcaller push-remove

Stop pushing your calls to one browser.

```sh
neopbx webcaller push-remove <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the subscription's id, from neopbx webcaller push-list |

Needs a signed-in account; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/webcaller/push/subscriptions/{id}`.

```sh
neopbx webcaller push-remove 3 --yes
```

### neopbx webcaller push-test

Send a test notification to each of your browsers.

```sh
neopbx webcaller push-test [flags]
```

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/webcaller/push/test`.

### neopbx webcaller settings

Show the push settings of the web caller.

```sh
neopbx webcaller settings [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/webcaller/settings`.

### neopbx webcaller settings-set

Change the push settings of the web caller. Give only what changes.

With --show-caller true the push message carries the caller's name and number through the browser maker's push service, encrypted for the browser.

```sh
neopbx webcaller settings-set [flags]
```

| Flag | What it is |
|---|---|
| `--enabled` | push incoming calls to browsers without an open tab |
| `--show-caller` | put the caller into the push message |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PATCH /api/webcaller/settings`.

```sh
neopbx webcaller settings-set --show-caller false
```
