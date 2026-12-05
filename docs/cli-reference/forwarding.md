## forwarding

Where an extension's calls go per status on no answer, busy and not registered, its exceptions and its status schedule.

### neopbx forwarding add-exception

Add a forwarding exception at the end of the list.

```sh
neopbx forwarding add-exception <id> --destination JSON [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the extension's id, from neopbx extensions list or neopbx statuses mine |

| Flag | What it is |
|---|---|
| `--name NAME` | a name people see |
| `--caller-pattern CALLER_PATTERN` | the callers it takes: a number, anonymous, *, or digits with * at the start or end |
| `--did DID` | only calls to this number (E.164) |
| `--hours JSON` | days and times as JSON: {"days":[1,2,3,4,5],"from":"09:00","to":"17:00"} |
| `--destination JSON` | where the calls go as JSON: {"kind":"extension","id":"7"} (required) |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `POST /api/extensions/{id}/forwarding/exceptions`.

```sh
neopbx forwarding add-exception 5 --caller-pattern "+4940*" --destination '{"kind":"extension","id":"7"}'
```

### neopbx forwarding add-schedule

Set an extension's status at a time of the week.

```sh
neopbx forwarding add-schedule <id> --time TIME --status available|away|dnd|custom_1|custom_2 [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the extension's id, from neopbx extensions list or neopbx statuses mine |

| Flag | What it is |
|---|---|
| `--days JSON` | ISO weekdays as a JSON list, [1,2,3,4,5] for Monday to Friday; [] for every day |
| `--time TIME` | HH:MM in the zone of the extension's department (required) |
| `--status available\|away\|dnd\|custom_1\|custom_2` | the status it sets (required) |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `POST /api/extensions/{id}/status-schedule`.

```sh
neopbx forwarding add-schedule 5 --days '[1,2,3,4,5]' --time 12:00 --status custom_1
```

### neopbx forwarding change-exception

Change a forwarding exception.

```sh
neopbx forwarding change-exception <id> <exception_id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the extension's id, from neopbx extensions list or neopbx statuses mine |
| `<exception_id>` | the exception's id, from neopbx forwarding exceptions |

| Flag | What it is |
|---|---|
| `--name NAME` | a name people see |
| `--position N` | its place in the list, 1 for the first |
| `--caller-pattern CALLER_PATTERN` | the callers it takes |
| `--did DID` | only calls to this number (E.164) |
| `--hours JSON` | days and times as JSON |
| `--destination JSON` | where the calls go as JSON |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `PATCH /api/extensions/{id}/forwarding/exceptions/{exception_id}`.

```sh
neopbx forwarding change-exception 5 3 --position 1
```

### neopbx forwarding delete-exception

Delete a forwarding exception.

```sh
neopbx forwarding delete-exception <id> <exception_id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the extension's id, from neopbx extensions list or neopbx statuses mine |
| `<exception_id>` | the exception's id, from neopbx forwarding exceptions |

Needs a signed-in account; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/extensions/{id}/forwarding/exceptions/{exception_id}`.

```sh
neopbx forwarding delete-exception 5 3 --yes
```

### neopbx forwarding delete-schedule

Delete an entry of an extension's status schedule.

```sh
neopbx forwarding delete-schedule <id> <entry_id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the extension's id, from neopbx extensions list or neopbx statuses mine |
| `<entry_id>` | the entry's id, from neopbx forwarding schedule |

Needs a signed-in account; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/extensions/{id}/status-schedule/{entry_id}`.

```sh
neopbx forwarding delete-schedule 5 2 --yes
```

### neopbx forwarding exceptions

List an extension's forwarding exceptions in order.

```sh
neopbx forwarding exceptions <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the extension's id, from neopbx extensions list or neopbx statuses mine |

Needs a signed-in account; only reads. Calls `GET /api/extensions/{id}/forwarding/exceptions`.

```sh
neopbx forwarding exceptions 5
```

### neopbx forwarding get

Show an extension's forwarding settings for every status.

```sh
neopbx forwarding get <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the extension's id, from neopbx extensions list or neopbx statuses mine |

Needs a signed-in account; only reads. Calls `GET /api/extensions/{id}/forwarding`.

```sh
neopbx forwarding get 5 --json
```

### neopbx forwarding schedule

List an extension's status schedule.

```sh
neopbx forwarding schedule <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the extension's id, from neopbx extensions list or neopbx statuses mine |

Needs a signed-in account; only reads. Calls `GET /api/extensions/{id}/status-schedule`.

```sh
neopbx forwarding schedule 5
```

### neopbx forwarding set

Change an extension's mobile number, custom status names or status profiles.

Each profile sent replaces that status's profile; get the current ones with neopbx forwarding get ID --json first.

```sh
neopbx forwarding set <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the extension's id, from neopbx extensions list or neopbx statuses mine |

| Flag | What it is |
|---|---|
| `--mobile-number MOBILE_NUMBER` | the mobile number "my mobile" rings; empty for none |
| `--mobile-confirm` | the mobile must accept a call with 1 first |
| `--custom-1-name CUSTOM_1_NAME` | this extension's name of the first custom status |
| `--custom-2-name CUSTOM_2_NAME` | this extension's name of the second custom status |
| `--profiles JSON` | status profiles as a JSON list, as forwarding get shows them |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `PATCH /api/extensions/{id}/forwarding`.

```sh
neopbx forwarding set 5 --mobile-number "0171 3920001" --mobile-confirm true
```
