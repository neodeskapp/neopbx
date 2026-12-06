## devices

Devices of extensions: phones, web callers and apps, each with its own SIP login.

### neopbx devices create

Add a device; its SIP password is shown this once.

```sh
neopbx devices create --extension EXTENSION --name NAME [flags]
```

| Flag | What it is |
|---|---|
| `--extension EXTENSION` | the extension's id (required) |
| `--name NAME` | a name for the device (required) |
| `--kind desk_phone\|web\|app\|adapter\|sip` | what the device is |
| `--transport udp\|tcp\|tls\|ws` | how it connects; ws only for web and app devices |
| `--emergency-caller-id EMERGENCY_CALLER_ID` | the number (E.164) its emergency calls carry |
| `--enabled` | false removes its SIP login until it is turned on again |

Needs the permission device.edit; changes something, so the token needs read and write access; the answer holds secrets. Calls `POST /api/devices`.

```sh
neopbx devices create --extension 5 --name "Desk phone" --kind desk_phone
```

### neopbx devices delete

Delete a device.

```sh
neopbx devices delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the device's id, from neopbx devices list |

Needs the permission device.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/devices/{id}`.

```sh
neopbx devices delete 9 --yes
```

### neopbx devices key-targets

List the extensions a device's keys may show.

```sh
neopbx devices key-targets <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the device's id, from neopbx devices list |

| Flag | What it is |
|---|---|
| `--search SEARCH` | part of the number or the name |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs a signed-in account; only reads. Calls `GET /api/devices/{id}/keys/targets`.

```sh
neopbx devices key-targets 9 --search ben
```

### neopbx devices keys

Show a device's programmable keys in order.

```sh
neopbx devices keys <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the device's id, from neopbx devices list |

Needs a signed-in account; only reads. Calls `GET /api/devices/{id}/keys`.

```sh
neopbx devices keys 9
```

### neopbx devices list

List devices, without their passwords.

```sh
neopbx devices list [flags]
```

| Flag | What it is |
|---|---|
| `--extension EXTENSION` | only this extension's |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission device.view; only reads. Calls `GET /api/devices`.

```sh
neopbx devices list --extension 5
```

### neopbx devices new-password

Give a device a new SIP password and show it.

```sh
neopbx devices new-password <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the device's id, from neopbx devices list |

Needs the permission device.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; the answer holds secrets. Calls `POST /api/devices/{id}/password`.

```sh
neopbx devices new-password 9 --yes --value sip_password
```

### neopbx devices password

Show a device's SIP password.

```sh
neopbx devices password <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the device's id, from neopbx devices list |

Needs the permission device.edit; changes something, so the token needs read and write access; the answer holds secrets. Calls `POST /api/devices/{id}/password/reveal`.

```sh
neopbx devices password 9 --value sip_password
```

### neopbx devices registrations

Show which devices are registered.

```sh
neopbx devices registrations [flags]
```

| Flag | What it is |
|---|---|
| `--extension EXTENSION` | only this extension's devices |

Needs the permission device.view; only reads. Calls `GET /api/devices/registrations`.

```sh
neopbx devices registrations --extension 5
```

### neopbx devices set-keys

Replace a device's programmable keys.

The list replaces every key and its order sets the positions. BLF and intercom keys may only show extensions the device's person may see.

```sh
neopbx devices set-keys <id> --keys JSON [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the device's id, from neopbx devices list |

| Flag | What it is |
|---|---|
| `--keys JSON` | the keys as a JSON list: [{"kind":"blf","extension_id":"5","label":"Ben"},{"kind":"speed_dial","value":"+493023125000"}] (required) |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `PUT /api/devices/{id}/keys`.

```sh
neopbx devices set-keys 9 --keys '[{"kind":"line"},{"kind":"blf","extension_id":"5"}]'
```

### neopbx devices show

Show one device.

```sh
neopbx devices show <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the device's id, from neopbx devices list |

Needs the permission device.view; only reads. Calls `GET /api/devices/{id}`.

```sh
neopbx devices show 9
```

### neopbx devices update

Change a device. Give only what changes.

```sh
neopbx devices update <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the device's id, from neopbx devices list |

| Flag | What it is |
|---|---|
| `--name NAME` | a name for the device |
| `--transport udp\|tcp\|tls\|ws` | how it connects; ws only for web and app devices |
| `--emergency-caller-id EMERGENCY_CALLER_ID` | the number (E.164) its emergency calls carry |
| `--enabled` | false removes its SIP login until it is turned on again |

Needs the permission device.edit; changes something, so the token needs read and write access. Calls `PATCH /api/devices/{id}`.

```sh
neopbx devices update 9 --transport tls
```
