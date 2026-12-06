## calls

The call journal, the calls up now, and making, holding, transferring, merging and ending calls.

### neopbx calls divert

Send a call that rings or waits in a queue to another number.

A divert to your own number picks the call up. A call ringing at your extension needs no permission; any other needs call.control.

```sh
neopbx calls divert <id> --number NUMBER [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the call's id, from neopbx calls live |

| Flag | What it is |
|---|---|
| `--number NUMBER` | where the call goes (required) |
| `--extension EXTENSION` | the extension whose rights the number is dialled with; yours when left out |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/calls/{id}/divert`.

```sh
neopbx calls divert 3f2a9c1e0b7d4a55 --number 201
```

### neopbx calls dtmf

Send DTMF digits into a call: the other parties hear them.

```sh
neopbx calls dtmf <id> --digits DIGITS [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the call's id, from neopbx calls live |

| Flag | What it is |
|---|---|
| `--digits DIGITS` | 0-9, A-D, * and # (required) |
| `--extension EXTENSION` | the extension whose part of the call sends them; your own when left out |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/calls/{id}/dtmf`.

```sh
neopbx calls dtmf 3f2a9c1e0b7d4a55 --digits 1#
```

### neopbx calls export

Export the call journal as a CSV file, newest first.

Takes the filters of neopbx calls list and writes at most 100000 calls. Use -o to save the file. The export is written to the audit log.

```sh
neopbx calls export [flags]
```

| Flag | What it is |
|---|---|
| `--extension EXTENSION` | calls of this extension |
| `--direction DIRECTION` | internal, inbound, outbound or emergency |
| `--outcome OUTCOME` | answered, no_answer, busy |
| `--trunk TRUNK` | calls on this trunk |
| `--number NUMBER` | part of a number |
| `--department DEPARTMENT` | calls of this department |
| `--ended-by ENDED_BY` | caller, callee or system |
| `--from FROM` | started at or after, RFC 3339 |
| `--to TO` | started before, RFC 3339 |

Needs a signed-in account; only reads. Calls `GET /api/calls/export`.

```sh
neopbx calls export --direction inbound --from 2026-12-01T00:00:00.000Z -o calls.csv
```

### neopbx calls filters

List the departments, extensions and trunks the call log can filter by.

```sh
neopbx calls filters [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/calls/filters`.

```sh
neopbx calls filters --json
```

### neopbx calls handling

Show the call handling settings: music on hold class, transfer ring time, ring back.

```sh
neopbx calls handling [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/calling/call-handling`.

```sh
neopbx calls handling
```

### neopbx calls hangup

End a live call.

```sh
neopbx calls hangup <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the call's id, from neopbx calls live |

Needs a signed-in account; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; runs something on the server or a phone. Calls `POST /api/calls/{id}/hangup`.

```sh
neopbx calls hangup 3f2a9c1e0b7d4a55 --yes
```

### neopbx calls hold

Put a call on hold: the other party hears music on hold.

Only in an answered call of two. The extension's device hears nothing until neopbx calls resume. Acting for another extension needs call.control in its department.

```sh
neopbx calls hold <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the call's id, from neopbx calls live |

| Flag | What it is |
|---|---|
| `--extension EXTENSION` | the extension whose part of the call acts; your own when left out |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/calls/{id}/hold`.

```sh
neopbx calls hold 3f2a9c1e0b7d4a55
```

### neopbx calls list

List the call journal, newest first.

```sh
neopbx calls list [flags]
```

| Flag | What it is |
|---|---|
| `--extension EXTENSION` | calls of this extension |
| `--direction DIRECTION` | internal, inbound, outbound or emergency |
| `--outcome OUTCOME` | answered, no_answer, busy |
| `--trunk TRUNK` | calls on this trunk |
| `--number NUMBER` | part of a number |
| `--department DEPARTMENT` | calls of this department |
| `--ended-by ENDED_BY` | caller, callee or system |
| `--from FROM` | started at or after, RFC 3339 |
| `--to TO` | started before, RFC 3339 |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs a signed-in account; only reads. Calls `GET /api/calls`.

```sh
neopbx calls list --direction inbound --limit 20
```

### neopbx calls live

List the calls up now.

```sh
neopbx calls live [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/calls/live`.

```sh
neopbx calls live
```

### neopbx calls make

Make a call for an extension: its device rings, then the number is dialled.

```sh
neopbx calls make --number NUMBER [flags]
```

| Flag | What it is |
|---|---|
| `--number NUMBER` | the number to call (required) |
| `--extension EXTENSION` | the extension; your own when left out |
| `--device DEVICE` | only this device rings |
| `--anonymous` | hide the caller's number |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/calls`.

```sh
neopbx calls make --number 03023125999
```

### neopbx calls merge

Merge two calls of the extension into a conference of three.

The other party of the call named with --call joins this call, and that call ends. The three talk until fewer than two are left.

```sh
neopbx calls merge <id> --call CALL [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the call's id, from neopbx calls live |

| Flag | What it is |
|---|---|
| `--call CALL` | the extension's other call (required) |
| `--extension EXTENSION` | the extension whose part of the call acts; your own when left out |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/calls/{id}/merge`.

```sh
neopbx calls merge 3f2a9c1e0b7d4a55 --call 9b1d0e7c2a4f6e81
```

### neopbx calls record

Start, pause, resume or stop the recording of a live call.

A party may do it as its rules allow; anyone else needs call.control in the call's department.

```sh
neopbx calls record <id> --action start|pause|resume|stop [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the call's id, from neopbx calls live |

| Flag | What it is |
|---|---|
| `--action start\|pause\|resume\|stop` | what to do (required) |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/calls/{id}/recording`.

```sh
neopbx calls record 3f2a9c1e0b7d4a55 --action pause
```

### neopbx calls recording

Show how a live call is recorded.

```sh
neopbx calls recording <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the call's id, from neopbx calls live |

Needs a signed-in account; only reads. Calls `GET /api/calls/{id}/recording`.

```sh
neopbx calls recording 3f2a9c1e0b7d4a55
```

### neopbx calls resume

Take a call off the hold neopbx calls hold put it on.

```sh
neopbx calls resume <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the call's id, from neopbx calls live |

| Flag | What it is |
|---|---|
| `--extension EXTENSION` | the extension whose part of the call acts; your own when left out |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/calls/{id}/resume`.

```sh
neopbx calls resume 3f2a9c1e0b7d4a55
```

### neopbx calls show

Show a call of the journal with its legs.

```sh
neopbx calls show <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the call's id |

Needs a signed-in account; only reads. Calls `GET /api/calls/{id}`.

```sh
neopbx calls show 3f2a9c1e0b7d4a55
```

### neopbx calls state

Show the calls, devices and extensions you may see, as the events socket sends them.

```sh
neopbx calls state [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/call-control/state`.

```sh
neopbx calls state --json
```

### neopbx calls transfer

Transfer a call to a number, or join it with another call of the extension.

With --number the other party is handed to the number, which is dialled with the extension's rights, and the extension leaves the call; when nobody answers, the extension rings again if the call handling settings say so. With --call the other parties of the two calls talk to each other and the extension leaves both (an attended transfer). Give one of the two.

```sh
neopbx calls transfer <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the call's id, from neopbx calls live |

| Flag | What it is |
|---|---|
| `--number NUMBER` | the number to hand the call to |
| `--call CALL` | the extension's other call, whose other party takes this one |
| `--extension EXTENSION` | the extension whose part of the call acts; your own when left out |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/calls/{id}/transfer`.

```sh
neopbx calls transfer 3f2a9c1e0b7d4a55 --number 203
neopbx calls transfer 3f2a9c1e0b7d4a55 --call 9b1d0e7c2a4f6e81
```

### neopbx calls update-handling

Change the call handling settings. Give only what changes.

```sh
neopbx calls update-handling [flags]
```

| Flag | What it is |
|---|---|
| `--music-class MUSIC_CLASS` | the music on hold class held parties hear |
| `--transfer-ring-seconds N` | how long the target of a blind transfer rings; 0 for its own ring time |
| `--transfer-ring-back` | ring the transferring extension again when nobody answers |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PATCH /api/calling/call-handling`.

```sh
neopbx calls update-handling --transfer-ring-seconds 25 --transfer-ring-back=false
```
