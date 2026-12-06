## route-points

Route points: numbers whose calls an application decides through the call control API.

### neopbx route-points calls

List the calls that wait at a route point.

```sh
neopbx route-points calls <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the route point's id, from neopbx route-points list |

Needs the permission call.view; only reads. Calls `GET /api/route-points/{id}/calls`.

```sh
neopbx route-points calls 1
```

### neopbx route-points create

Add a route point.

```sh
neopbx route-points create --number NUMBER --name NAME [flags]
```

| Flag | What it is |
|---|---|
| `--department DEPARTMENT` | the department; the default department when left out |
| `--number NUMBER` | a free internal number (required) |
| `--name NAME` | a name people know it by (required) |
| `--timeout-seconds N` | how long a call waits for an application, 1 to 300 |
| `--fallback JSON` | where a call nobody routed goes, like {"kind":"extension","id":"6"}; null for none |

Needs the permission route.edit; changes something, so the token needs read and write access. Calls `POST /api/route-points`.

```sh
neopbx route-points create --number 250 --name Hotline --timeout-seconds 8 --fallback '{"kind":"ring_group","id":"2"}'
```

### neopbx route-points delete

Delete a route point and free its number.

```sh
neopbx route-points delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the route point's id, from neopbx route-points list |

Needs the permission route.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/route-points/{id}`.

```sh
neopbx route-points delete 1 --yes
```

### neopbx route-points list

List the route points.

```sh
neopbx route-points list [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission route.view; only reads. Calls `GET /api/route-points`.

```sh
neopbx route-points list
```

### neopbx route-points reject

End a waiting call as refused.

```sh
neopbx route-points reject <id> <call_id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the route point's id, from neopbx route-points list |
| `<call_id>` | the waiting call's id |

Needs the permission call.control; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; runs something on the server or a phone. Calls `POST /api/route-points/{id}/calls/{call_id}/reject`.

```sh
neopbx route-points reject 1 8b77f6ec61610162 --yes
```

### neopbx route-points route

Send a waiting call to a destination or a number.

Give --number (an internal number, or an outside number in E.164) or --destination. Needs call.control in the route point's department.

```sh
neopbx route-points route <id> <call_id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the route point's id, from neopbx route-points list |
| `<call_id>` | the waiting call's id, from neopbx route-points calls |

| Flag | What it is |
|---|---|
| `--number NUMBER` | where the call goes |
| `--destination JSON` | where the call goes, like {"kind":"queue","id":"3"} |

Needs the permission call.control; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/route-points/{id}/calls/{call_id}/route`.

```sh
neopbx route-points route 1 8b77f6ec61610162 --number 301
```

### neopbx route-points show

Show a route point.

```sh
neopbx route-points show <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the route point's id, from neopbx route-points list |

Needs the permission route.view; only reads. Calls `GET /api/route-points/{id}`.

```sh
neopbx route-points show 1
```

### neopbx route-points update

Change a route point. Give only what changes.

```sh
neopbx route-points update <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the route point's id, from neopbx route-points list |

| Flag | What it is |
|---|---|
| `--department DEPARTMENT` | the department; the default department when left out |
| `--number NUMBER` | a free internal number |
| `--name NAME` | a name people know it by |
| `--timeout-seconds N` | how long a call waits for an application, 1 to 300 |
| `--fallback JSON` | where a call nobody routed goes, like {"kind":"extension","id":"6"}; null for none |

Needs the permission route.edit; changes something, so the token needs read and write access. Calls `PATCH /api/route-points/{id}`.

```sh
neopbx route-points update 1 --timeout-seconds 15
```
