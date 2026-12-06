## webhooks

Webhooks: signed HTTP deliveries of events to other systems, and their delivery log.

### neopbx webhooks create

Add a webhook and show its signing secret once.

Keep the secret: the receiver checks the X-NeoPBX-Signature header with it. neopbx webhooks rotate-secret makes a new one.

```sh
neopbx webhooks create --name NAME --target TARGET --events A,B [flags]
```

| Flag | What it is |
|---|---|
| `--name NAME` | a name people know it by (required) |
| `--target TARGET` | where the deliveries go, an http or https URL (required) |
| `--events A,B` | event types, from neopbx events types (required) |
| `--department DEPARTMENT` | only the events of this department; empty for all |
| `--allowed-networks A,B` | private networks the address may lie in, like 10.20.0.0/16 |
| `--enabled` | on or off |

Needs the permission integration.edit; changes something, so the token needs read and write access; the answer holds secrets. Calls `POST /api/webhooks`.

```sh
neopbx webhooks create --name 'Ticket system' --target https://tickets.example.com/neopbx --events call.record,call.ended
```

### neopbx webhooks delete

Delete a webhook with its delivery log.

```sh
neopbx webhooks delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the webhook's id |

Needs the permission integration.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/webhooks/{id}`.

```sh
neopbx webhooks delete 2 --yes
```

### neopbx webhooks deliveries

List a webhook's deliveries, newest first.

```sh
neopbx webhooks deliveries <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the webhook's id |

| Flag | What it is |
|---|---|
| `--status pending\|succeeded\|failed\|cancelled` | only this state |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission integration.view; only reads. Calls `GET /api/webhooks/{id}/deliveries`.

```sh
neopbx webhooks deliveries 2 --status failed
```

### neopbx webhooks delivery

Show a delivery with its request and the receiver's answer.

```sh
neopbx webhooks delivery <id> <delivery_id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the webhook's id |
| `<delivery_id>` | the delivery's id, from neopbx webhooks deliveries |

Needs the permission integration.view; only reads. Calls `GET /api/webhooks/{id}/deliveries/{delivery_id}`.

```sh
neopbx webhooks delivery 2 381 --json
```

### neopbx webhooks list

List the webhooks.

```sh
neopbx webhooks list [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission integration.view; only reads. Calls `GET /api/webhooks`.

```sh
neopbx webhooks list
```

### neopbx webhooks redeliver

Send a delivery again now.

```sh
neopbx webhooks redeliver <id> <delivery_id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the webhook's id |
| `<delivery_id>` | the delivery's id |

Needs the permission integration.edit; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/webhooks/{id}/deliveries/{delivery_id}/redeliver`.

```sh
neopbx webhooks redeliver 2 381
```

### neopbx webhooks rotate-secret

Make a new signing secret and show it once; the old one stops working at once.

```sh
neopbx webhooks rotate-secret <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the webhook's id |

Needs the permission integration.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; the answer holds secrets. Calls `POST /api/webhooks/{id}/secret`.

```sh
neopbx webhooks rotate-secret 2 --yes
```

### neopbx webhooks show

Show a webhook.

```sh
neopbx webhooks show <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the webhook's id, from neopbx webhooks list |

Needs the permission integration.view; only reads. Calls `GET /api/webhooks/{id}`.

```sh
neopbx webhooks show 2
```

### neopbx webhooks test

Send a test delivery now and show the receiver's answer.

```sh
neopbx webhooks test <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the webhook's id |

Needs the permission integration.edit; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/webhooks/{id}/test`.

```sh
neopbx webhooks test 2
```

### neopbx webhooks update

Change a webhook. Give only what changes.

```sh
neopbx webhooks update <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the webhook's id |

| Flag | What it is |
|---|---|
| `--name NAME` | a name people know it by |
| `--target TARGET` | where the deliveries go, an http or https URL |
| `--events A,B` | event types, from neopbx events types |
| `--department DEPARTMENT` | only the events of this department; empty for all |
| `--allowed-networks A,B` | private networks the address may lie in, like 10.20.0.0/16 |
| `--enabled` | on or off |

Needs the permission integration.edit; changes something, so the token needs read and write access. Calls `PATCH /api/webhooks/{id}`.

```sh
neopbx webhooks update 2 --events call.record,signin.failed
neopbx webhooks update 2 --enabled=true
```
