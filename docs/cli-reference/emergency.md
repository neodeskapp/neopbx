## emergency

The emergency route and the calling settings: country, area code, journal retention.

### neopbx emergency countries

List the countries with a number plan and their emergency numbers.

```sh
neopbx emergency countries [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission server.config; only reads. Calls `GET /api/calling/countries`.

```sh
neopbx emergency countries
```

### neopbx emergency dry-run

Show where an emergency call from an extension would go.

Nothing is dialled.

```sh
neopbx emergency dry-run --extension EXTENSION --number NUMBER [flags]
```

| Flag | What it is |
|---|---|
| `--extension EXTENSION` | the extension that dials (required) |
| `--number NUMBER` | the number as dialled (required) |
| `--device DEVICE` | the device that dials, for its emergency caller ID |
| `--anonymous` | hide the caller's number |

Needs the permission route.view; changes something, so the token needs read and write access. Calls `POST /api/emergency/dry-run`.

```sh
neopbx emergency dry-run --extension 5 --number 112
```

### neopbx emergency set

Set the server's emergency trunk and caller ID.

```sh
neopbx emergency set [flags]
```

| Flag | What it is |
|---|---|
| `--trunk TRUNK` | the emergency trunk's id |
| `--caller-id CALLER_ID` | the number (E.164) emergency calls carry |

Needs the permission trunk.edit; changes something, so the token needs read and write access. Calls `PUT /api/emergency`.

```sh
neopbx emergency set --trunk 2 --caller-id +493023125000
```

### neopbx emergency set-department

Set a department's own emergency trunk and caller ID.

```sh
neopbx emergency set-department <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the department's id |

| Flag | What it is |
|---|---|
| `--trunk TRUNK` | its emergency trunk's id; empty for the server's |
| `--caller-id CALLER_ID` | its emergency caller ID; empty for the server's |

Needs the permission route.edit; changes something, so the token needs read and write access. Calls `PUT /api/emergency/departments/{id}`.

```sh
neopbx emergency set-department 3 --caller-id +493023125300
```

### neopbx emergency settings

Show the calling settings: country, area code, journal retention, inbound fallback.

```sh
neopbx emergency settings [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/calling/settings`.

```sh
neopbx emergency settings
```

### neopbx emergency show

Show the emergency route of the server and the departments.

```sh
neopbx emergency show [flags]
```

Needs the permission route.view; only reads. Calls `GET /api/emergency`.

```sh
neopbx emergency show
```

### neopbx emergency update-settings

Change the calling settings.

```sh
neopbx emergency update-settings [flags]
```

| Flag | What it is |
|---|---|
| `--country COUNTRY` | the country whose number plan applies, DE |
| `--area-code AREA_CODE` | the area code for local numbers, 30 |
| `--journal-retention-days N` | how long calls stay in the journal; 0 keeps them |
| `--fallback-extension FALLBACK_EXTENSION` | the extension the failsafe rings for inbound calls |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PATCH /api/calling/settings`.

```sh
neopbx emergency update-settings --area-code 30 --journal-retention-days 180
```
