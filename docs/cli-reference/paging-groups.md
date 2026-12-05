## paging-groups

Paging groups: a number that speaks through its members' phones, one way.

### neopbx paging-groups create

Add a paging group.

```sh
neopbx paging-groups create --number NUMBER --name NAME [flags]
```

| Flag | What it is |
|---|---|
| `--number NUMBER` | the internal number, 2 to 8 digits (required) |
| `--name NAME` | the name callers see (required) |
| `--department DEPARTMENT` | the department's id; the default one when left out |
| `--senders everyone\|department\|listed` | who may page it |
| `--sender-ids A,B` | with --senders listed: the extension ids that may page, comma-separated |
| `--include-busy` | page devices that are in a call too (never one in an emergency call) |
| `--max-seconds N` | end a page after this long; 0 for no limit |
| `--members A,B` | the members' extension ids, comma-separated |

Needs the permission ringgroup.edit; changes something, so the token needs read and write access. Calls `POST /api/paging-groups`.

```sh
neopbx paging-groups create --number 650 --name Warehouse --members 7,8
neopbx paging-groups create --number 651 --name Reception --senders listed --sender-ids 4 --members 7
```

### neopbx paging-groups delete

Delete a paging group.

```sh
neopbx paging-groups delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the paging group's id, from neopbx paging-groups list |

Needs the permission ringgroup.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/paging-groups/{id}`.

```sh
neopbx paging-groups delete 2 --yes
```

### neopbx paging-groups list

List the paging groups.

```sh
neopbx paging-groups list [flags]
```

| Flag | What it is |
|---|---|
| `--search SEARCH` | only paging groups whose number or name holds this |
| `--department DEPARTMENT` | only this department's |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission ringgroup.view; only reads. Calls `GET /api/paging-groups`.

```sh
neopbx paging-groups list
```

### neopbx paging-groups show

Show one paging group.

```sh
neopbx paging-groups show <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the paging group's id, from neopbx paging-groups list |

Needs the permission ringgroup.view; only reads. Calls `GET /api/paging-groups/{id}`.

```sh
neopbx paging-groups show 2
```

### neopbx paging-groups update

Change a paging group. Give only what changes.

```sh
neopbx paging-groups update <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the paging group's id, from neopbx paging-groups list |

| Flag | What it is |
|---|---|
| `--number NUMBER` | the internal number, 2 to 8 digits |
| `--name NAME` | the name callers see |
| `--department DEPARTMENT` | the department's id; the default one when left out |
| `--senders everyone\|department\|listed` | who may page it |
| `--sender-ids A,B` | with --senders listed: the extension ids that may page, comma-separated |
| `--include-busy` | page devices that are in a call too (never one in an emergency call) |
| `--max-seconds N` | end a page after this long; 0 for no limit |
| `--members A,B` | the members' extension ids, comma-separated |

Needs the permission ringgroup.edit; changes something, so the token needs read and write access. Calls `PATCH /api/paging-groups/{id}`.

```sh
neopbx paging-groups update 2 --include-busy true
```
