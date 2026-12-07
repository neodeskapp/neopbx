## queues

Call queues: callers wait with music while agents are offered their calls.

### neopbx queues agent

Log an agent into or out of a queue on their behalf.

```sh
neopbx queues agent <id> <extension_id> --logged-in [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the queue's id, from neopbx queues list |
| `<extension_id>` | the agent's extension id |

| Flag | What it is |
|---|---|
| `--logged-in` | true logs in, false logs out (required) |

Needs the permission queue.agents; changes something, so the token needs read and write access. Calls `PATCH /api/queues/{id}/agents/{extension_id}`.

```sh
neopbx queues agent 3 5 --logged-in=false
```

### neopbx queues agent-state

Show your agent state: queues, logins and break.

```sh
neopbx queues agent-state [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/me/agent`.

### neopbx queues break-reasons

List configured queue break reasons.

```sh
neopbx queues break-reasons [flags]
```

| Flag | What it is |
|---|---|
| `--department DEPARTMENT` | only break reasons of this department id |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission queue.view; only reads. Calls `GET /api/queues/break-reasons`.

### neopbx queues create

Add a queue.

```sh
neopbx queues create --number NUMBER --name NAME [flags]
```

| Flag | What it is |
|---|---|
| `--number NUMBER` | the queue's internal number, 2 to 8 digits (required) |
| `--name NAME` | the queue's name (required) |
| `--department DEPARTMENT` | the department's id; the default one when left out |
| `--strategy ring_all\|hunt\|hunt_random_start\|round_robin\|longest_waiting\|least_talk_time\|fewest_answered\|hunt_by_threes_random\|hunt_by_threes_prioritized\|skills_ring_all\|skills_hunt_random_start\|skills_round_robin\|skills_fewest_answered` | which agents a waiting caller is offered to |
| `--escalation availability\|time\|cumulative` | how skills-based strategies reach the next skill level |
| `--escalation-seconds N` | the wait after which the next skill level joins |
| `--ring-seconds N` | how long one offer rings an agent, 5 to 600 |
| `--max-wait-seconds N` | the longest wait before the timeout destination; 0 is no limit |
| `--max-callers N` | how many callers may wait; 0 is no limit |
| `--wrap-up-seconds N` | the pause after a queue call before the agent's next one |
| `--priority N` | agents in several queues get this queue's callers first when it is higher, 0 to 100 |
| `--sla-seconds N` | the wait the queue aims to answer within; 0 sets none |
| `--missed-calls-logout N` | log an agent out after this many offers in a row they missed; 0 never |
| `--music-class MUSIC_CLASS` | the music on hold class; empty for the default |
| `--language LANGUAGE` | the prompts' language; empty for the server's |
| `--intro-prompt INTRO_PROMPT` | a prompt played when the caller enters |
| `--intro-full` | offer the caller only after the intro played |
| `--position-interval-seconds N` | announce the caller's place this often; 0 never |
| `--announce-wait` | add the expected wait to the position announcement |
| `--comfort-prompts A,B` | prompts played while the caller waits, in order |
| `--comfort-interval-seconds N` | how often a comfort prompt plays; 0 never |
| `--comfort-random` | play the comfort prompts in random order |
| `--callback off\|offer` | offer: callers can book a callback and keep their place |
| `--callback-after-seconds N` | the wait before the callback is offered |
| `--callback-key CALLBACK_KEY` | the key that books the callback |
| `--callback-on-timeout` | book a callback instead of the timeout destination |
| `--callback-prefix CALLBACK_PREFIX` | digits dialled before a callback number that is not in E.164 |
| `--priority-callers A,B` | caller number patterns that wait ahead, like +4930* or *1234 |
| `--timeout-destination JSON` | where callers go after the maximum wait, as {"kind":"extension","id":"5"} or null |
| `--full-destination JSON` | where callers go when the queue is full, or null |
| `--no-agents-destination JSON` | where callers go when no agent is logged in, or null to let them wait |
| `--stats-reset never\|daily\|weekly\|monthly` | when the live counters start again |
| `--agents JSON` | the agents in order, as [{"extension_id":"5","skill":1}] |

Needs the permission queue.edit; changes something, so the token needs read and write access. Calls `POST /api/queues`.

```sh
neopbx queues create --number 801 --name Support --strategy round_robin --agents '[{"extension_id":"5"},{"extension_id":"6"}]'
```

### neopbx queues create-break-reason

Add a configured queue break reason.

```sh
neopbx queues create-break-reason --name NAME [flags]
```

| Flag | What it is |
|---|---|
| `--name NAME` | display name of the break reason (required) |
| `--department DEPARTMENT` | department id; omit for a server-wide break reason |
| `--position N` | sort position (0 to 1000) |

Needs the permission queue.edit; changes something, so the token needs read and write access. Calls `POST /api/queues/break-reasons`.

```sh
neopbx queues create-break-reason --name Lunch --position 1
```

### neopbx queues delete

Delete a queue; callers waiting in it are let go.

```sh
neopbx queues delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the queue's id, from neopbx queues list |

Needs the permission queue.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/queues/{id}`.

### neopbx queues delete-break-reason

Delete a configured queue break reason.

```sh
neopbx queues delete-break-reason <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the break reason's id, from neopbx queues break-reasons |

Needs the permission queue.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/queues/break-reasons/{id}`.

### neopbx queues get

Show one queue with its settings and agents.

```sh
neopbx queues get <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the queue's id, from neopbx queues list |

Needs the permission queue.view; only reads. Calls `GET /api/queues/{id}`.

### neopbx queues list

List the queues with their live numbers.

```sh
neopbx queues list [flags]
```

| Flag | What it is |
|---|---|
| `--search SEARCH` | only queues whose number or name holds this |
| `--department DEPARTMENT` | only this department's queues |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission queue.view; only reads. Calls `GET /api/queues`.

```sh
neopbx queues list
neopbx queues list --all --value number
```

### neopbx queues live

Show who waits in a queue and what its agents do now.

```sh
neopbx queues live <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the queue's id, from neopbx queues list |

Needs the permission queue.view; only reads. Calls `GET /api/queues/{id}/live`.

```sh
neopbx queues live 3
neopbx queues live 3 --json
```

### neopbx queues login

Log your extension into or out of one queue.

```sh
neopbx queues login <id> --logged-in [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the queue's id, from neopbx queues list |

| Flag | What it is |
|---|---|
| `--logged-in` | true logs in, false logs out (required) |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `PATCH /api/me/queues/{id}`.

```sh
neopbx queues login 3 --logged-in=true
```

### neopbx queues mine

List the queues your extension is an agent of.

```sh
neopbx queues mine [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs a signed-in account; only reads. Calls `GET /api/me/queues`.

### neopbx queues reset-counters

Start a queue's live counters again.

```sh
neopbx queues reset-counters <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the queue's id, from neopbx queues list |

Needs the permission queue.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `POST /api/queues/{id}/counters/reset`.

### neopbx queues set-agent-state

Take or end a break, or log into or out of all your queues.

```sh
neopbx queues set-agent-state [flags]
```

| Flag | What it is |
|---|---|
| `--on-break` | true starts a break, false ends it |
| `--logged-in` | true logs into every queue, false out of every one |
| `--reason REASON` | free-text break reason |
| `--reason-id REASON_ID` | configured break reason id |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `PATCH /api/me/agent`.

```sh
neopbx queues set-agent-state --on-break=true --reason Lunch
```

### neopbx queues set-supervisors

Replace a queue's supervisors.

```sh
neopbx queues set-supervisors <id> --extensions A,B [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the queue's id, from neopbx queues list or neopbx supervisor queues |

| Flag | What it is |
|---|---|
| `--extensions A,B` | the supervisors' extension ids, comma-separated; empty for none (required) |

Needs the permission queue.edit; changes something, so the token needs read and write access. Calls `PUT /api/queues/{id}/supervisors`.

```sh
neopbx queues set-supervisors 3 --extensions 4,9
```

### neopbx queues supervisors

List a queue's supervisors.

```sh
neopbx queues supervisors <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the queue's id, from neopbx queues list or neopbx supervisor queues |

Needs the permission queue.view; only reads. Calls `GET /api/queues/{id}/supervisors`.

```sh
neopbx queues supervisors 3
```

### neopbx queues update

Change a queue. Give only what changes.

```sh
neopbx queues update <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the queue's id, from neopbx queues list |

| Flag | What it is |
|---|---|
| `--number NUMBER` | the queue's internal number, 2 to 8 digits |
| `--name NAME` | the queue's name |
| `--department DEPARTMENT` | the department's id; the default one when left out |
| `--strategy ring_all\|hunt\|hunt_random_start\|round_robin\|longest_waiting\|least_talk_time\|fewest_answered\|hunt_by_threes_random\|hunt_by_threes_prioritized\|skills_ring_all\|skills_hunt_random_start\|skills_round_robin\|skills_fewest_answered` | which agents a waiting caller is offered to |
| `--escalation availability\|time\|cumulative` | how skills-based strategies reach the next skill level |
| `--escalation-seconds N` | the wait after which the next skill level joins |
| `--ring-seconds N` | how long one offer rings an agent, 5 to 600 |
| `--max-wait-seconds N` | the longest wait before the timeout destination; 0 is no limit |
| `--max-callers N` | how many callers may wait; 0 is no limit |
| `--wrap-up-seconds N` | the pause after a queue call before the agent's next one |
| `--priority N` | agents in several queues get this queue's callers first when it is higher, 0 to 100 |
| `--sla-seconds N` | the wait the queue aims to answer within; 0 sets none |
| `--missed-calls-logout N` | log an agent out after this many offers in a row they missed; 0 never |
| `--music-class MUSIC_CLASS` | the music on hold class; empty for the default |
| `--language LANGUAGE` | the prompts' language; empty for the server's |
| `--intro-prompt INTRO_PROMPT` | a prompt played when the caller enters |
| `--intro-full` | offer the caller only after the intro played |
| `--position-interval-seconds N` | announce the caller's place this often; 0 never |
| `--announce-wait` | add the expected wait to the position announcement |
| `--comfort-prompts A,B` | prompts played while the caller waits, in order |
| `--comfort-interval-seconds N` | how often a comfort prompt plays; 0 never |
| `--comfort-random` | play the comfort prompts in random order |
| `--callback off\|offer` | offer: callers can book a callback and keep their place |
| `--callback-after-seconds N` | the wait before the callback is offered |
| `--callback-key CALLBACK_KEY` | the key that books the callback |
| `--callback-on-timeout` | book a callback instead of the timeout destination |
| `--callback-prefix CALLBACK_PREFIX` | digits dialled before a callback number that is not in E.164 |
| `--priority-callers A,B` | caller number patterns that wait ahead, like +4930* or *1234 |
| `--timeout-destination JSON` | where callers go after the maximum wait, as {"kind":"extension","id":"5"} or null |
| `--full-destination JSON` | where callers go when the queue is full, or null |
| `--no-agents-destination JSON` | where callers go when no agent is logged in, or null to let them wait |
| `--stats-reset never\|daily\|weekly\|monthly` | when the live counters start again |
| `--agents JSON` | the agents in order, as [{"extension_id":"5","skill":1}] |

Needs the permission queue.edit; changes something, so the token needs read and write access. Calls `PATCH /api/queues/{id}`.

```sh
neopbx queues update 3 --wrap-up-seconds 30 --sla-seconds 20
```

### neopbx queues update-break-reason

Change a configured queue break reason.

```sh
neopbx queues update-break-reason <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the break reason's id, from neopbx queues break-reasons |

| Flag | What it is |
|---|---|
| `--name NAME` | new display name |
| `--position N` | new sort position (0 to 1000) |

Needs the permission queue.edit; changes something, so the token needs read and write access. Calls `PATCH /api/queues/break-reasons/{id}`.
