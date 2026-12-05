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
