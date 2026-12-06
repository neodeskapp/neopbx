## report-schedules

Reports mailed on a schedule as CSV or PDF, and their runs.

### neopbx report-schedules create

Schedule a report by mail.

Each run covers the day, week or month before it in each recipient's time zone and goes to each recipient in their language. The report runs with what you may see.

```sh
neopbx report-schedules create --name NAME --report REPORT --frequency daily|weekly|monthly --recipients A,B [flags]
```

| Flag | What it is |
|---|---|
| `--name NAME` | the schedule's name (required) |
| `--report REPORT` | the report's id, from neopbx reports list (required) |
| `--params JSON` | the report's parameters as a JSON object of query names, such as {"department_id":"2"} |
| `--format csv\|pdf` | the file the mail carries |
| `--frequency daily\|weekly\|monthly` | how often it goes out (required) |
| `--hour N` | the hour it goes out, 0 to 23 |
| `--weekday N` | for weekly: 1 is Monday, 7 Sunday |
| `--month-day N` | for monthly: the day, 1 to 28 |
| `--time-zone TIME_ZONE` | the time zone of the hour; empty is the server's |
| `--enabled` | whether it goes out |
| `--department DEPARTMENT` | the department the schedule belongs to |
| `--recipients A,B` | the accounts that get it, comma-separated ids (required) |

Needs the permission report.schedule; changes something, so the token needs read and write access. Calls `POST /api/report-schedules`.

```sh
neopbx report-schedules create --name 'Queues weekly' --report queue_performance --frequency weekly --weekday 1 --hour 7 --format pdf --recipients 4,7
```

### neopbx report-schedules delete

Delete a scheduled report with its runs.

```sh
neopbx report-schedules delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the schedule's id, from neopbx report-schedules list |

Needs the permission report.schedule; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/report-schedules/{id}`.

```sh
neopbx report-schedules delete 3 --yes
```

### neopbx report-schedules get

Show a scheduled report.

```sh
neopbx report-schedules get <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the schedule's id, from neopbx report-schedules list |

Needs the permission report.schedule; only reads. Calls `GET /api/report-schedules/{id}`.

```sh
neopbx report-schedules get 3
```

### neopbx report-schedules list

List the scheduled reports.

```sh
neopbx report-schedules list [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission report.schedule; only reads. Calls `GET /api/report-schedules`.

```sh
neopbx report-schedules list
```

### neopbx report-schedules runs

List the runs of a scheduled report, newest first.

```sh
neopbx report-schedules runs <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the schedule's id, from neopbx report-schedules list |

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission report.schedule; only reads. Calls `GET /api/report-schedules/{id}/runs`.

```sh
neopbx report-schedules runs 3
```

### neopbx report-schedules send

Send a scheduled report now.

Covers the period the next run would cover and queues the mails; shows the run, with why it sent nothing when it did not.

```sh
neopbx report-schedules send <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the schedule's id, from neopbx report-schedules list |

Needs the permission report.schedule; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/report-schedules/{id}/send`.

```sh
neopbx report-schedules send 3
```

### neopbx report-schedules update

Change a scheduled report. Give only what changes.

```sh
neopbx report-schedules update <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the schedule's id, from neopbx report-schedules list |

| Flag | What it is |
|---|---|
| `--name NAME` | the schedule's name |
| `--report REPORT` | the report's id, from neopbx reports list |
| `--params JSON` | the report's parameters as a JSON object of query names, such as {"department_id":"2"} |
| `--format csv\|pdf` | the file the mail carries |
| `--frequency daily\|weekly\|monthly` | how often it goes out |
| `--hour N` | the hour it goes out, 0 to 23 |
| `--weekday N` | for weekly: 1 is Monday, 7 Sunday |
| `--month-day N` | for monthly: the day, 1 to 28 |
| `--time-zone TIME_ZONE` | the time zone of the hour; empty is the server's |
| `--enabled` | whether it goes out |
| `--department DEPARTMENT` | the department the schedule belongs to |
| `--recipients A,B` | the accounts that get it, comma-separated ids |

Needs the permission report.schedule; changes something, so the token needs read and write access. Calls `PATCH /api/report-schedules/{id}`.

```sh
neopbx report-schedules update 3 --enabled=false
neopbx report-schedules update 3 --recipients 4,7,9
```
