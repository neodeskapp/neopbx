## phones

Desk phones: provisioning, keys, resync and reboot, the fetch log, models and vendors.

### neopbx phones config

Show the files the phone gets next, with its passwords replaced.

```sh
neopbx phones config <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the phone's id, from neopbx phones list |

Needs the permission device.edit; only reads. Calls `GET /api/phones/{id}/config`.

```sh
neopbx phones config 7 --json
```

### neopbx phones create

Add a desk phone: its MAC address, its model and the device it uses.

The server makes the phone's admin password and opens its provisioning window. neopbx phones provisioning shows the URL to give the phone.

```sh
neopbx phones create --mac MAC --model MODEL [flags]
```

| Flag | What it is |
|---|---|
| `--mac MAC` | the phone's MAC address, 12 hex digits with or without separators (required) |
| `--model MODEL` | a model id from neopbx phones models, such as yealink-t54w (required) |
| `--device-id DEVICE_ID` | the device whose SIP identity the phone uses |
| `--new-device JSON` | a new desk phone device for the phone instead of --device-id, as JSON: {"extension_id":"5","name":"Front desk"} |
| `--keys JSON` | the programmable keys as a JSON list of {index, kind, value, label, line} |
| `--settings JSON` | the phone's own settings as a JSON object (language, time_zone, codecs, firmware, syslog, ...) |

Needs the permission device.edit; changes something, so the token needs read and write access. Calls `POST /api/phones`.

```sh
neopbx phones create --mac 00:15:65:aa:bb:01 --model yealink-t54w --device-id 17
neopbx phones create --mac 000413aabb01 --model snom-d385 --device-id 18 --keys '[{"index":3,"kind":"blf","value":"202"}]'
neopbx phones create --mac 805ec0a1b201 --model yealink-t54w --new-device '{"extension_id":"5"}'
```

### neopbx phones delete

Remove a desk phone; its URL stops working at once.

A phone on a redirect service is taken off it first; when the service cannot be told, the delete is refused unless --keep-redirect is given.

```sh
neopbx phones delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the phone's id, from neopbx phones list |

| Flag | What it is |
|---|---|
| `--keep-redirect` | delete even when the redirect service cannot be told |

Needs the permission device.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/phones/{id}`.

### neopbx phones discovered

List the phones that asked for their address over SIP PnP.

Only for a system role. A phone NeoPBX has shows its id; add the others with neopbx phones create.

```sh
neopbx phones discovered [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission device.view; only reads. Calls `GET /api/provisioning/discovered`.

### neopbx phones fetch-log

Show the fetch log of every phone, newest first.

```sh
neopbx phones fetch-log [flags]
```

| Flag | What it is |
|---|---|
| `--since SINCE` | only lines from this time on, RFC 3339 |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission device.view; only reads. Calls `GET /api/provisioning/fetches`.

### neopbx phones fetches

Show the fetch log of one phone, newest first.

```sh
neopbx phones fetches <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the phone's id, from neopbx phones list |

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission device.view; only reads. Calls `GET /api/phones/{id}/fetches`.

### neopbx phones get

Show one desk phone.

```sh
neopbx phones get <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the phone's id, from neopbx phones list |

Needs the permission device.view; only reads. Calls `GET /api/phones/{id}`.

### neopbx phones handset

Give a handset of a DECT base an extension.

Handset 1 uses the base's own device. The device must be in the base's department and on no other phone or handset. Another device in place of the handset's old one gives the base a new URL.

```sh
neopbx phones handset <id> <slot> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the base's id, from neopbx phones list |
| `<slot>` | the handset's number on the base, from 2 |

| Flag | What it is |
|---|---|
| `--device-id DEVICE_ID` | the device whose SIP identity the handset uses |
| `--new-device JSON` | a new desk phone device for the handset instead of --device-id, as JSON: {"extension_id":"5","name":"Warehouse"} |

Needs the permission device.edit; changes something, so the token needs read and write access. Calls `PUT /api/phones/{id}/handsets/{slot}`.

```sh
neopbx phones handset 7 2 --device-id 18
neopbx phones handset 7 3 --new-device '{"extension_id":"5"}'
```

### neopbx phones handset-remove

Take a handset of a DECT base off its extension.

The handset stays paired with the base and gets no account.

```sh
neopbx phones handset-remove <id> <slot> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the base's id, from neopbx phones list |
| `<slot>` | the handset's number on the base, from 2 |

Needs the permission device.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/phones/{id}/handsets/{slot}`.

### neopbx phones list

List every desk phone, set up automatically or by hand.

A phone set up by hand is a desk phone or adapter device of an extension that no provisioned phone uses; neopbx devices create --kind desk_phone adds one, neopbx phones create one NeoPBX provisions. neopbx phones get shows a provisioned one by its phone_id, neopbx phones sip one set up by hand by its device_id.

```sh
neopbx phones list [flags]
```

| Flag | What it is |
|---|---|
| `--setup automatic\|manual` | only phones set up this way |
| `--vendor VENDOR` | only this vendor's provisioned phones |
| `--search SEARCH` | only phones whose MAC address, extension, device or model holds this |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission device.view; only reads. Calls `GET /api/desk-phones`.

```sh
neopbx phones list
neopbx phones list --setup manual --all --value device_id
```

### neopbx phones model

Show one phone model with what it can do.

```sh
neopbx phones model <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the model's id, such as yealink-t54w |

Needs the permission device.view; only reads. Calls `GET /api/provisioning/models/{id}`.

### neopbx phones models

List the phone models with what they can do.

```sh
neopbx phones models [flags]
```

| Flag | What it is |
|---|---|
| `--vendor VENDOR` | only this vendor's models |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission device.view; only reads. Calls `GET /api/provisioning/models`.

```sh
neopbx phones models --vendor yealink
```

### neopbx phones open-window

Open the phone's provisioning window, so it gets its files from a new address.

```sh
neopbx phones open-window <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the phone's id, from neopbx phones list |

Needs the permission device.edit; changes something, so the token needs read and write access. Calls `POST /api/phones/{id}/provisioning/window`.

### neopbx phones provisioning

Show how the phone finds its files: its URL, the DHCP option 66 address and its admin login.

The URL opens the phone's files and the answer holds the phone's passwords. Reading it is written to the audit log.

```sh
neopbx phones provisioning <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the phone's id, from neopbx phones list |

Needs the permission device.edit; only reads; the answer holds secrets. Calls `GET /api/phones/{id}/provisioning`.

```sh
neopbx phones provisioning 7 --value url
```

### neopbx phones qr

Write the phone's URL as a QR code in SVG.

```sh
neopbx phones qr <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the phone's id, from neopbx phones list |

Needs the permission device.edit; only reads; the answer holds secrets. Calls `GET /api/phones/{id}/provisioning/qr`.

```sh
neopbx phones qr 7 -o phone-7.svg
```

### neopbx phones reboot

Reboot the phone through a SIP NOTIFY; a call on it ends.

```sh
neopbx phones reboot <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the phone's id, from neopbx phones list |

Needs the permission device.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; runs something on the server or a phone. Calls `POST /api/phones/{id}/reboot`.

### neopbx phones redirect

Point the phone here through its vendor's redirect service.

Needs the service's account in the provisioning settings. Yealink RPS works; Snom SRAPS waits for its client.

```sh
neopbx phones redirect <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the phone's id, from neopbx phones list |

Needs the permission device.edit; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/phones/{id}/redirect`.

### neopbx phones resync

Make the phone fetch its files now, through a SIP NOTIFY.

```sh
neopbx phones resync <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the phone's id, from neopbx phones list |

Needs the permission device.edit; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/phones/{id}/resync`.

### neopbx phones rotate-url

Give the phone a new URL; the old one stops working at once.

```sh
neopbx phones rotate-url <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the phone's id, from neopbx phones list |

Needs the permission device.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; the answer holds secrets. Calls `POST /api/phones/{id}/provisioning/rotate`.

### neopbx phones settings

Show the provisioning settings.

```sh
neopbx phones settings [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/provisioning/settings`.

### neopbx phones settings-set

Change the provisioning settings. Give only what changes.

base_url is the server's address as phones reach it; phones get no URL until it is set.

```sh
neopbx phones settings-set [flags]
```

| Flag | What it is |
|---|---|
| `--base-url BASE_URL` | the server's address as phones reach it, such as https://pbx.example.com |
| `--sip-host SIP_HOST` | the name phones register to; empty takes the base URL's host |
| `--transport udp\|tcp\|tls` | the phones' SIP transport |
| `--srtp off\|optional\|required` | audio encryption, needs TLS |
| `--tls-min-version 1.2\|1.3` | the lowest TLS version |
| `--register-seconds N` | the registration's expiry |
| `--country COUNTRY` | the country of the call progress tones, such as DE |
| `--codecs A,B` | codecs in order: opus, g722, pcma, pcmu, g729 |
| `--first-contact window\|open` | who gets a phone's files after its window |
| `--window-seconds N` | how long a provisioning window stays open |
| `--client-certificates verify\|require` | require a valid device certificate where the vendor's authority is known |
| `--resync-minutes N` | make phones fetch their files at this interval, 0 for never |
| `--pnp` | answer SIP PnP, so starting phones find the MAC path |
| `--pnp-interface PNP_INTERFACE` | the network interface for SIP PnP; empty for the system's choice |
| `--yealink-rps JSON` | the Yealink RPS account: {"access_key_id":...,"access_key_secret":...} |

Needs the permission server.config; changes something, so the token needs read and write access; changes who may do what. Calls `PATCH /api/provisioning/settings`.

```sh
neopbx phones settings-set --base-url https://pbx.example.com --transport tls --srtp optional
```

### neopbx phones sip

Show what to type into a phone set up by hand, without the password.

```sh
neopbx phones sip <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the device's id, from neopbx phones list |

Needs the permission device.view; only reads. Calls `GET /api/devices/{id}/sip`.

```sh
neopbx phones sip 9
neopbx devices password 9 --value sip_password
```

### neopbx phones unredirect

Take the phone off its vendor's redirect service.

```sh
neopbx phones unredirect <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the phone's id, from neopbx phones list |

Needs the permission device.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; runs something on the server or a phone. Calls `DELETE /api/phones/{id}/redirect`.

### neopbx phones update

Change a desk phone. Give only what changes.

Moving the phone to another device gives it a new URL.

```sh
neopbx phones update <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the phone's id, from neopbx phones list |

| Flag | What it is |
|---|---|
| `--mac MAC` | the phone's MAC address, 12 hex digits with or without separators |
| `--model MODEL` | a model id from neopbx phones models, such as yealink-t54w |
| `--device-id DEVICE_ID` | the device whose SIP identity the phone uses |
| `--keys JSON` | the programmable keys as a JSON list of {index, kind, value, label, line} |
| `--settings JSON` | the phone's own settings as a JSON object (language, time_zone, codecs, firmware, syslog, ...) |

Needs the permission device.edit; changes something, so the token needs read and write access. Calls `PATCH /api/phones/{id}`.

```sh
neopbx phones update 7 --model yealink-t46u
```

### neopbx phones vendors

List the phone vendors NeoPBX provisions.

```sh
neopbx phones vendors [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission device.view; only reads. Calls `GET /api/provisioning/vendors`.
