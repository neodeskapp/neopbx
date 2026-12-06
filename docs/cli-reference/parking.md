## parking

Shared parking slots, the calls parked on them, and parking and retrieving calls.

### neopbx parking add

Add a parking slot.

```sh
neopbx parking add --number NUMBER --name NAME [flags]
```

| Flag | What it is |
|---|---|
| `--department DEPARTMENT` | the department's id; the default department when left out |
| `--number NUMBER` | the slot's internal number (required) |
| `--name NAME` | what people call the slot (required) |
| `--timeout-seconds N` | how long a call stays parked before it comes back, 10 to 3600 |
| `--capacity N` | how many calls the slot holds at once, 1 to 20 |
| `--music-class MUSIC_CLASS` | the music on hold class parked callers hear; empty for the call handling settings' class |
| `--return-to JSON` | where a call goes when its time is up, as {"kind":"extension","id":"5"}; null rings the parker |

Needs the permission parking.edit; changes something, so the token needs read and write access. Calls `POST /api/park-slots`.

```sh
neopbx parking add --number 701 --name "Front desk" --timeout-seconds 120
```

### neopbx parking delete

Delete a parking slot and free its number.

```sh
neopbx parking delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the slot's id, from neopbx parking list |

Needs the permission parking.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/park-slots/{id}`.

```sh
neopbx parking delete 2 --yes
```

### neopbx parking list

List the parking slots with the calls parked on them.

```sh
neopbx parking list [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission parking.view; only reads. Calls `GET /api/park-slots`.

```sh
neopbx parking list
```

### neopbx parking park

Park a call on a slot, or on the first free one.

Parks the other party of the extension's answered call. Acting for another extension needs call.control in its department.

```sh
neopbx parking park <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the call's id, from neopbx calls live |

| Flag | What it is |
|---|---|
| `--extension EXTENSION` | the extension that acts; your own when left out |
| `--slot SLOT` | the slot's id; the first free slot when left out |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/calls/{id}/park`.

```sh
neopbx parking park 3f2a9c1e0b7d4a55
neopbx parking park 3f2a9c1e0b7d4a55 --slot 2
```

### neopbx parking retrieve

Ring an extension with a call parked on a slot.

The extension's devices ring with the parked party; the first to answer talks with it.

```sh
neopbx parking retrieve <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the slot's id, from neopbx parking list |

| Flag | What it is |
|---|---|
| `--extension EXTENSION` | the extension that acts; your own when left out |
| `--call CALL` | the parked call's id; the one that waited longest when left out |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/park-slots/{id}/retrieve`.

```sh
neopbx parking retrieve 2
neopbx parking retrieve 2 --extension 7
```

### neopbx parking settings

Show the parking settings: the dial codes and the server's limit.

```sh
neopbx parking settings [flags]
```

Needs the permission parking.view; only reads. Calls `GET /api/parking/settings`.

```sh
neopbx parking settings
```

### neopbx parking show

Show a parking slot and the calls parked on it.

```sh
neopbx parking show <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the slot's id, from neopbx parking list |

Needs the permission parking.view; only reads. Calls `GET /api/park-slots/{id}`.

```sh
neopbx parking show 2
```

### neopbx parking update

Change a parking slot. Give only what changes.

```sh
neopbx parking update <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the slot's id, from neopbx parking list |

| Flag | What it is |
|---|---|
| `--department DEPARTMENT` | the department's id; the default department when left out |
| `--number NUMBER` | the slot's internal number |
| `--name NAME` | what people call the slot |
| `--timeout-seconds N` | how long a call stays parked before it comes back, 10 to 3600 |
| `--capacity N` | how many calls the slot holds at once, 1 to 20 |
| `--music-class MUSIC_CLASS` | the music on hold class parked callers hear; empty for the call handling settings' class |
| `--return-to JSON` | where a call goes when its time is up, as {"kind":"extension","id":"5"}; null rings the parker |

Needs the permission parking.edit; changes something, so the token needs read and write access. Calls `PATCH /api/park-slots/{id}`.

```sh
neopbx parking update 2 --capacity 3
neopbx parking update 2 --return-to null
```

### neopbx parking update-settings

Change the parking settings. Give only what changes.

```sh
neopbx parking update-settings [flags]
```

| Flag | What it is |
|---|---|
| `--park-code PARK_CODE` | the code that parks; followed by a slot's number it parks there |
| `--retrieve-code RETRIEVE_CODE` | the code that retrieves; followed by a slot's number it takes the call from there |
| `--max-parked-calls N` | how many calls may be parked on the server at once; 0 for no limit |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PATCH /api/parking/settings`.

```sh
neopbx parking update-settings --max-parked-calls 20
```
