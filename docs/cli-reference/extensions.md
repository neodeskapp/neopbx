## extensions

Extensions: the internal numbers of people, with their departments and accounts.

### neopbx extensions check-many

Check what extensions create-many would do with each item, without making anything.

```sh
neopbx extensions check-many --items JSON [flags]
```

| Flag | What it is |
|---|---|
| `--items JSON` | the extensions as a JSON list, as for extensions create-many (required) |

Needs the permission extension.edit; changes something, so the token needs read and write access. Calls `POST /api/extensions/bulk/check`.

```sh
neopbx extensions check-many --items '[{"number":"210","name":"Reception"}]'
```

### neopbx extensions create

Add an extension.

```sh
neopbx extensions create --number NUMBER --name NAME [flags]
```

| Flag | What it is |
|---|---|
| `--number NUMBER` | the internal number, 2 to 8 digits (required) |
| `--name NAME` | the name callers see (required) |
| `--department DEPARTMENT` | the department's id; the default one when left out |
| `--account ACCOUNT` | the id of the account it belongs to; empty removes the link |
| `--enabled` | false keeps the extension but lets nobody call from it or to it |
| `--outbound-caller-id OUTBOUND_CALLER_ID` | the number (E.164) outside calls present |
| `--emergency-caller-id EMERGENCY_CALLER_ID` | the number (E.164) emergency calls carry |
| `--outbound-calls all\|national\|internal` | which outside numbers it may call |
| `--ring-seconds N` | how long its devices ring; 0 for the server's default |

Needs the permission extension.edit; changes something, so the token needs read and write access. Calls `POST /api/extensions`.

```sh
neopbx extensions create --number 210 --name Reception
neopbx extensions create --number 211 --name "Anna Wolf" --account 12
```

### neopbx extensions create-many

Add many extensions at once from a JSON list.

All or nothing: when one item is refused, none is made and the error names the item.

```sh
neopbx extensions create-many --items JSON [flags]
```

| Flag | What it is |
|---|---|
| `--items JSON` | the extensions as a JSON list of objects with number, name and the other fields (required) |

Needs the permission extension.edit; changes something, so the token needs read and write access. Calls `POST /api/extensions/bulk`.

```sh
neopbx extensions create-many --items '[{"number":"301","name":"Desk 1"},{"number":"302","name":"Desk 2"}]'
```

### neopbx extensions delete

Delete an extension with its devices.

```sh
neopbx extensions delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the extension's id, from neopbx extensions list |

Needs the permission extension.delete; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/extensions/{id}`.

```sh
neopbx extensions delete 5 --yes
```

### neopbx extensions list

List the extensions.

```sh
neopbx extensions list [flags]
```

| Flag | What it is |
|---|---|
| `--search SEARCH` | only extensions whose number or name holds this |
| `--department DEPARTMENT` | only this department's |
| `--account ACCOUNT` | only this account's extension |
| `--enabled` | true: only extensions that are on; false: only those that are off |
| `--linked` | true: only extensions with an account; false: only those without one |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission extension.view; only reads. Calls `GET /api/extensions`.

```sh
neopbx extensions list
neopbx extensions list --search 20 --value number
neopbx extensions list --linked false
```

### neopbx extensions show

Show one extension.

```sh
neopbx extensions show <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the extension's id, from neopbx extensions list |

Needs the permission extension.view; only reads. Calls `GET /api/extensions/{id}`.

```sh
neopbx extensions show 5
```

### neopbx extensions update

Change an extension. Give only what changes.

```sh
neopbx extensions update <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the extension's id, from neopbx extensions list |

| Flag | What it is |
|---|---|
| `--number NUMBER` | the internal number, 2 to 8 digits |
| `--name NAME` | the name callers see |
| `--department DEPARTMENT` | the department's id; the default one when left out |
| `--account ACCOUNT` | the id of the account it belongs to; empty removes the link |
| `--enabled` | false keeps the extension but lets nobody call from it or to it |
| `--outbound-caller-id OUTBOUND_CALLER_ID` | the number (E.164) outside calls present |
| `--emergency-caller-id EMERGENCY_CALLER_ID` | the number (E.164) emergency calls carry |
| `--outbound-calls all\|national\|internal` | which outside numbers it may call |
| `--ring-seconds N` | how long its devices ring; 0 for the server's default |

Needs the permission extension.edit; changes something, so the token needs read and write access. Calls `PATCH /api/extensions/{id}`.

```sh
neopbx extensions update 5 --outbound-calls national
```
