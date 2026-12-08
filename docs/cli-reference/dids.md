## dids

DIDs: the providers' numbers that reach the server, and where their calls go.

### neopbx dids create

Add a DID.

```sh
neopbx dids create --number NUMBER --trunk TRUNK [flags]
```

| Flag | What it is |
|---|---|
| `--number NUMBER` | the number in E.164 (required) |
| `--trunk TRUNK` | the trunk's id (required) |
| `--department DEPARTMENT` | the department that owns it |
| `--name NAME` | a name for the number |
| `--destination JSON` | where its calls go, as JSON: {"kind":"extension","id":"5"} |
| `--schedule SCHEDULE` | the office hours calls follow (a schedule's id); empty for none |
| `--closed-destination JSON` | where calls go while the office hours are not open, as JSON: {"kind":"extension","id":"5"}, or null for none |
| `--break-destination JSON` | where calls go during a break, as JSON: {"kind":"extension","id":"5"}, or null for none |
| `--holiday-destination JSON` | where calls go on a holiday, as JSON: {"kind":"extension","id":"5"}, or null for none |

Needs the permission number.edit; changes something, so the token needs read and write access. Calls `POST /api/dids`.

```sh
neopbx dids create --number +493023125010 --trunk 2 --destination '{"kind":"extension","id":"5"}'
```

### neopbx dids create-range

Add every number from first to last as a DID on one trunk.

Both ends in E.164 with the same number of digits, at most 1000 numbers. All or none: a taken number refuses the range.

```sh
neopbx dids create-range --first FIRST --last LAST --trunk TRUNK [flags]
```

| Flag | What it is |
|---|---|
| `--first FIRST` | the first number in E.164 (required) |
| `--last LAST` | the last number in E.164 (required) |
| `--trunk TRUNK` | the trunk's id (required) |
| `--department DEPARTMENT` | the department that owns them |
| `--name NAME` | a name for the numbers |
| `--destination JSON` | where their calls go, as JSON: {"kind":"extension","id":"5"} |

Needs the permission number.edit; changes something, so the token needs read and write access. Calls `POST /api/dids/range`.

```sh
neopbx dids create-range --first +493023125100 --last +493023125199 --trunk 2
```

### neopbx dids delete

Delete a DID with its inbound rules.

```sh
neopbx dids delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the DID's id, from neopbx dids list |

Needs the permission number.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/dids/{id}`.

```sh
neopbx dids delete 4 --yes
```

### neopbx dids list

List the DIDs.

```sh
neopbx dids list [flags]
```

| Flag | What it is |
|---|---|
| `--trunk TRUNK` | only this trunk's |
| `--department DEPARTMENT` | only this department's |
| `--search SEARCH` | digits of the number or part of the name |
| `--destination-kind DESTINATION_KIND` | with --destination-id: only DIDs that lead to a destination of this kind, such as extension |
| `--destination-id DESTINATION_ID` | with --destination-kind: the destination's id |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission number.view; only reads. Calls `GET /api/dids`.

```sh
neopbx dids list --trunk 2
neopbx dids list --destination-kind extension --destination-id 5
```

### neopbx dids path

Show what happens when someone calls one DID.

```sh
neopbx dids path <did_id> [flags]
```

| Argument | What it is |
|---|---|
| `<did_id>` | the DID's id, from neopbx dids list |

Needs the permission number.view; only reads. Calls `GET /api/incoming-paths/{did_id}`.

```sh
neopbx dids path 4
```

### neopbx dids paths

List what happens when someone calls each DID.

Each DID's path for a caller no caller rule picks out, while office hours are open and outside them, as the engine routes the call.

```sh
neopbx dids paths [flags]
```

| Flag | What it is |
|---|---|
| `--trunk TRUNK` | only this trunk's |
| `--department DEPARTMENT` | only this department's |
| `--search SEARCH` | digits of the number or part of the name |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission number.view; only reads. Calls `GET /api/incoming-paths`.

```sh
neopbx dids paths
neopbx dids paths --search 23125100 --json
```

### neopbx dids show

Show one DID.

```sh
neopbx dids show <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the DID's id, from neopbx dids list |

Needs the permission number.view; only reads. Calls `GET /api/dids/{id}`.

```sh
neopbx dids show 4
```

### neopbx dids update

Change a DID. Give only what changes.

```sh
neopbx dids update <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the DID's id, from neopbx dids list |

| Flag | What it is |
|---|---|
| `--number NUMBER` | the number in E.164 |
| `--trunk TRUNK` | the trunk's id |
| `--department DEPARTMENT` | the department that owns it |
| `--name NAME` | a name for the number |
| `--destination JSON` | where its calls go, as JSON: {"kind":"extension","id":"5"} |
| `--schedule SCHEDULE` | the office hours calls follow (a schedule's id); empty for none |
| `--closed-destination JSON` | where calls go while the office hours are not open, as JSON: {"kind":"extension","id":"5"}, or null for none |
| `--break-destination JSON` | where calls go during a break, as JSON: {"kind":"extension","id":"5"}, or null for none |
| `--holiday-destination JSON` | where calls go on a holiday, as JSON: {"kind":"extension","id":"5"}, or null for none |

Needs the permission number.edit; changes something, so the token needs read and write access. Calls `PATCH /api/dids/{id}`.

```sh
neopbx dids update 4 --destination '{"kind":"extension","id":"6"}'
```
