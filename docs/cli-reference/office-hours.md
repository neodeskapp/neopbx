## office-hours

Office hours: weekly hours, breaks, holidays and public holiday sets, opened or closed by hand.

### neopbx office-hours create

Add office hours.

```sh
neopbx office-hours create --name NAME [flags]
```

| Flag | What it is |
|---|---|
| `--name NAME` | a name, such as Office (required) |
| `--department DEPARTMENT` | the department the office hours belong to |
| `--time-zone TIME_ZONE` | an IANA zone such as Europe/Berlin; empty takes the department's |
| `--department-hours` | these are the department's own office hours |
| `--code CODE` | 1 to 4 digits for the feature codes *31*, *32* and *33*; empty for none |
| `--hours JSON` | the weekly hours as JSON: [{"day":"monday","start":"08:00","end":"17:00"}] |
| `--breaks JSON` | the breaks, in the form of --hours |
| `--holidays JSON` | their own holidays as JSON: [{"name":"Company outing","date":"2027-06-09","end_date":"","yearly":false}] |
| `--holiday-sets A,B` | public holiday sets, such as de,de-by |

Needs the permission officehours.edit; changes something, so the token needs read and write access. Calls `POST /api/schedules`.

```sh
neopbx office-hours create --name Office --holiday-sets de,de-be --hours '[{"day":"monday","start":"08:00","end":"17:00"}]'
```

### neopbx office-hours delete

Delete office hours nothing follows any more.

```sh
neopbx office-hours delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the schedule's id, from neopbx office-hours list |

Needs the permission officehours.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/schedules/{id}`.

```sh
neopbx office-hours delete 3 --yes
```

### neopbx office-hours holiday-set

Show a public holiday set with its days in a year and its sources.

```sh
neopbx office-hours holiday-set <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the set's id, such as de-by |

| Flag | What it is |
|---|---|
| `--year N` | the year; the current one when left out |

Needs the permission officehours.view; only reads. Calls `GET /api/holiday-sets/{id}`.

```sh
neopbx office-hours holiday-set de-by --year 2027
```

### neopbx office-hours holiday-sets

List the public holiday sets: Germany by state, and other countries.

```sh
neopbx office-hours holiday-sets [flags]
```

| Flag | What it is |
|---|---|
| `--country COUNTRY` | only this country's, such as DE |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission officehours.view; only reads. Calls `GET /api/holiday-sets`.

```sh
neopbx office-hours holiday-sets --country DE
```

### neopbx office-hours holidays

List the holidays of office hours in a year, their own and their public sets'.

```sh
neopbx office-hours holidays <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the schedule's id, from neopbx office-hours list |

| Flag | What it is |
|---|---|
| `--year N` | the year; the current one when left out |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission officehours.view; only reads. Calls `GET /api/schedules/{id}/holidays`.

```sh
neopbx office-hours holidays 3 --year 2027
```

### neopbx office-hours list

List the office hours with their state now.

```sh
neopbx office-hours list [flags]
```

| Flag | What it is |
|---|---|
| `--department DEPARTMENT` | only this department's |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission officehours.view; only reads. Calls `GET /api/schedules`.

```sh
neopbx office-hours list
neopbx office-hours list --all --value id
```

### neopbx office-hours override

Open or close office hours by hand, until a time or until taken back.

```sh
neopbx office-hours override <id> --state open|closed|break|holiday [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the schedule's id, from neopbx office-hours list |

| Flag | What it is |
|---|---|
| `--state open\|closed\|break\|holiday` | the state to hold (required) |
| `--until UNTIL` | when it ends, RFC 3339; left out, it holds until taken back |

Needs the permission officehours.override; changes something, so the token needs read and write access. Calls `PUT /api/schedules/{id}/override`.

```sh
neopbx office-hours override 3 --state closed
neopbx office-hours override 3 --state open --until 2027-03-03T18:00:00Z
```

### neopbx office-hours resume

Take an override back: the office hours follow their rules again.

```sh
neopbx office-hours resume <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the schedule's id, from neopbx office-hours list |

Needs the permission officehours.override; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/schedules/{id}/override`.

```sh
neopbx office-hours resume 3 --yes
```

### neopbx office-hours show

Show office hours with their state now and what follows them.

```sh
neopbx office-hours show <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the schedule's id, from neopbx office-hours list |

Needs the permission officehours.view; only reads. Calls `GET /api/schedules/{id}`.

```sh
neopbx office-hours show 3
```

### neopbx office-hours update

Change office hours. Give only what changes.

```sh
neopbx office-hours update <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the schedule's id, from neopbx office-hours list |

| Flag | What it is |
|---|---|
| `--name NAME` | a name, such as Office |
| `--department DEPARTMENT` | the department the office hours belong to |
| `--time-zone TIME_ZONE` | an IANA zone such as Europe/Berlin; empty takes the department's |
| `--department-hours` | these are the department's own office hours |
| `--code CODE` | 1 to 4 digits for the feature codes *31*, *32* and *33*; empty for none |
| `--hours JSON` | the weekly hours as JSON: [{"day":"monday","start":"08:00","end":"17:00"}] |
| `--breaks JSON` | the breaks, in the form of --hours |
| `--holidays JSON` | their own holidays as JSON: [{"name":"Company outing","date":"2027-06-09","end_date":"","yearly":false}] |
| `--holiday-sets A,B` | public holiday sets, such as de,de-by |

Needs the permission officehours.edit; changes something, so the token needs read and write access. Calls `PATCH /api/schedules/{id}`.

```sh
neopbx office-hours update 3 --holiday-sets de,de-by
neopbx office-hours update 3 --code 1
```
