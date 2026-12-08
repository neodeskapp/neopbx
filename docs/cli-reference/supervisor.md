## supervisor

The live queue monitor: queues, their agents and who waits.

### neopbx supervisor live

Show the live board: the calls up now you may see, with callers waiting, queues, agents and parked calls in the answer.

```sh
neopbx supervisor live [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/supervisor/live`.

```sh
neopbx supervisor live
neopbx supervisor live --json
```

### neopbx supervisor queue

Show a queue's callers and agents with their calls.

```sh
neopbx supervisor queue <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the queue's id, from neopbx queues list or neopbx supervisor queues |

Needs a signed-in account; only reads. Calls `GET /api/supervisor/queues/{id}`.

```sh
neopbx supervisor queue 3
neopbx supervisor queue 3 --json
```

### neopbx supervisor queues

List the queues you may watch, with what you may do in each.

```sh
neopbx supervisor queues [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/supervisor/queues`.

```sh
neopbx supervisor queues
```

### neopbx supervisor set-agent

Log an agent into or out of a queue, or start or end their break.

```sh
neopbx supervisor set-agent <id> <extension_id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the queue's id, from neopbx queues list or neopbx supervisor queues |
| `<extension_id>` | the agent's extension id, from neopbx supervisor queue |

| Flag | What it is |
|---|---|
| `--logged-in` | true logs the agent into this queue, false out |
| `--on-break` | true starts the agent's break in every queue, false ends it |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `PATCH /api/supervisor/queues/{id}/agents/{extension_id}`.

```sh
neopbx supervisor set-agent 3 6 --logged-in false
neopbx supervisor set-agent 3 6 --on-break true
```
