## call-flows

Call flows: voice applications built from components, with drafts, versions and test runs.

### neopbx call-flows check

Check a document without saving it and list its problems.

```sh
neopbx call-flows check --document JSON [flags]
```

| Flag | What it is |
|---|---|
| `--document JSON` | the document as JSON (required) |
| `--department DEPARTMENT` | the department whose destinations count |
| `--flow FLOW` | check it as this flow's draft, with the flow's secrets |

Needs the permission callflow.view; changes something, so the token needs read and write access. Calls `POST /api/call-flows/check`.

```sh
neopbx call-flows check --document "$(cat flow.json)"
```

### neopbx call-flows components

Show the designer's components, functions and built-in variables.

```sh
neopbx call-flows components [flags]
```

Needs the permission callflow.view; only reads. Calls `GET /api/call-flows/components`.

```sh
neopbx call-flows components
```

### neopbx call-flows create

Add a call flow with a number of the number space.

```sh
neopbx call-flows create --number NUMBER --name NAME [flags]
```

| Flag | What it is |
|---|---|
| `--number NUMBER` | the flow's internal number (required) |
| `--name NAME` | a name, such as Order line (required) |
| `--department DEPARTMENT` | the department the flow belongs to |
| `--description DESCRIPTION` | what the flow is for |
| `--template TEMPLATE` | start from a ready-made flow: menu, order_status or after_hours |
| `--document JSON` | start from a document (an export) as JSON |

Needs the permission callflow.edit; changes something, so the token needs read and write access. Calls `POST /api/call-flows`.

```sh
neopbx call-flows create --number 700 --name 'Order line' --template order_status
neopbx call-flows create --number 701 --name Imported --document "$(cat flow.json)"
```

### neopbx call-flows delete

Delete a call flow with its versions and secrets.

```sh
neopbx call-flows delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the flow's id, from neopbx call-flows list |

Needs the permission callflow.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/call-flows/{id}`.

```sh
neopbx call-flows delete 3 --yes
```

### neopbx call-flows delete-secret

Remove a secret of a flow.

```sh
neopbx call-flows delete-secret <id> <name> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the flow's id, from neopbx call-flows list |
| `<name>` | the secret's name, such as api_key |

Needs the permission callflow.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/call-flows/{id}/secrets/{name}`.

```sh
neopbx call-flows delete-secret 3 api_key --yes
```

### neopbx call-flows from-menu

Make a call flow that does what a voice menu does, publish it when it checks clean, and optionally move the menu's numbers to it.

```sh
neopbx call-flows from-menu --menu MENU --number NUMBER [flags]
```

| Flag | What it is |
|---|---|
| `--menu MENU` | the voice menu's id, from neopbx ivr-menus list (required) |
| `--number NUMBER` | the flow's internal number (required) |
| `--name NAME` | a name; empty takes the menu's |
| `--move-numbers` | send the numbers that point at the menu to the flow |

Needs the permission callflow.edit; changes something, so the token needs read and write access. Calls `POST /api/call-flows/from-menu`.

```sh
neopbx call-flows from-menu --menu 3 --number 702
neopbx call-flows from-menu --menu 3 --number 702 --move-numbers
```

### neopbx call-flows list

List the call flows.

```sh
neopbx call-flows list [flags]
```

| Flag | What it is |
|---|---|
| `--search SEARCH` | only flows whose name or number holds this |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission callflow.view; only reads. Calls `GET /api/call-flows`.

```sh
neopbx call-flows list
neopbx call-flows list --search order
```

### neopbx call-flows publish

Publish a flow's draft as its next version, which calls run from then on.

```sh
neopbx call-flows publish <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the flow's id, from neopbx call-flows list |

| Flag | What it is |
|---|---|
| `--note NOTE` | what changed, for the version list |

Needs the permission callflow.edit; changes something, so the token needs read and write access. Calls `POST /api/call-flows/{id}/publish`.

```sh
neopbx call-flows publish 3 --note 'New menu option'
```

### neopbx call-flows restore

Put a published version into the draft to edit it again.

```sh
neopbx call-flows restore <id> <version> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the flow's id, from neopbx call-flows list |
| `<version>` | the version's number, from neopbx call-flows versions |

Needs the permission callflow.edit; changes something, so the token needs read and write access. Calls `POST /api/call-flows/{id}/versions/{version}/restore`.

```sh
neopbx call-flows restore 3 2
```

### neopbx call-flows rollback

Publish an earlier version again as the next version.

```sh
neopbx call-flows rollback <id> <version> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the flow's id, from neopbx call-flows list |
| `<version>` | the version's number, from neopbx call-flows versions |

| Flag | What it is |
|---|---|
| `--note NOTE` | why, for the version list |

Needs the permission callflow.edit; changes something, so the token needs read and write access. Calls `POST /api/call-flows/{id}/versions/{version}/publish`.

```sh
neopbx call-flows rollback 3 2 --note 'Back to the old menu'
```

### neopbx call-flows save-draft

Replace a flow's draft with a document; the answer lists its problems.

```sh
neopbx call-flows save-draft <id> --document JSON [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the flow's id, from neopbx call-flows list |

| Flag | What it is |
|---|---|
| `--document JSON` | the document as JSON (required) |

Needs the permission callflow.edit; changes something, so the token needs read and write access. Calls `PUT /api/call-flows/{id}/draft`.

```sh
neopbx call-flows save-draft 3 --document "$(cat flow.json)"
```

### neopbx call-flows schema

Show the JSON Schema of the call flow document.

```sh
neopbx call-flows schema [flags]
```

Needs the permission callflow.view; only reads. Calls `GET /api/call-flows/schema`.

```sh
neopbx call-flows schema --value '$schema'
neopbx call-flows schema --json > call-flow.schema.json
```

### neopbx call-flows secrets

List the names of a flow's secrets and the host each may go to.

```sh
neopbx call-flows secrets <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the flow's id, from neopbx call-flows list |

Needs the permission callflow.view; only reads. Calls `GET /api/call-flows/{id}/secrets`.

```sh
neopbx call-flows secrets 3
```

### neopbx call-flows set-secret

Keep a secret that the flow's HTTP requests name as {{secret.NAME}}.

```sh
neopbx call-flows set-secret <id> <name> (--secret-stdin | --secret-fd N | --secret SECRET) [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the flow's id, from neopbx call-flows list |
| `<name>` | the secret's name, such as api_key |

| Flag | What it is |
|---|---|
| `--secret-stdin` | read the secret from standard input (its first line), so it stays out of the command line |
| `--secret-fd N` | read the secret from the open file descriptor N, 3 or higher (its first line) |
| `--secret SECRET` | the secret (this, --secret-stdin or --secret-fd is required) |
| `--host HOST` | the one host requests may send it to; without it the host of the draft's requests that name it |

Needs the permission callflow.edit; changes something, so the token needs read and write access. Calls `PUT /api/call-flows/{id}/secrets/{name}`.

```sh
neopbx call-flows set-secret 3 api_key --secret-stdin < key.txt
```

### neopbx call-flows settings

Show which networks the HTTP requests of flows may reach.

```sh
neopbx call-flows settings [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/call-flows/settings`.

```sh
neopbx call-flows settings
```

### neopbx call-flows settings-update

Change which networks the HTTP requests of flows may reach.

```sh
neopbx call-flows settings-update [flags]
```

| Flag | What it is |
|---|---|
| `--allowed-networks A,B` | private addresses or networks requests may reach, comma-separated |
| `--plain-http` | allow plain http besides https |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PATCH /api/call-flows/settings`.

```sh
neopbx call-flows settings-update --allowed-networks 10.20.0.0/16 --plain-http=false
```

### neopbx call-flows show

Show a call flow with its draft and the draft's problems.

```sh
neopbx call-flows show <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the flow's id, from neopbx call-flows list |

Needs the permission callflow.view; only reads. Calls `GET /api/call-flows/{id}`.

```sh
neopbx call-flows show 3
neopbx call-flows show 3 --value draft > flow.json
```

### neopbx call-flows templates

List the ready-made flows a new flow can start from.

```sh
neopbx call-flows templates [flags]
```

Needs the permission callflow.view; only reads. Calls `GET /api/call-flows/templates`.

```sh
neopbx call-flows templates
```

### neopbx call-flows test

Run a flow against a simulated Asterisk with a scripted caller and show the trace.

```sh
neopbx call-flows test <id> --script JSON [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the flow's id, from neopbx call-flows list |

| Flag | What it is |
|---|---|
| `--source draft\|published` | which document runs |
| `--script JSON` | the caller and the answers as JSON: {"inputs":["2","4711#"],"responses":[{"node_id":"shop","status":200,"body":"{}"}]} (required) |

Needs the permission callflow.edit; changes something, so the token needs read and write access. Calls `POST /api/call-flows/{id}/test`.

```sh
neopbx call-flows test 3 --script '{"inputs":["1"]}'
```

### neopbx call-flows update

Change a call flow's number, name, description or department. Give only what changes.

```sh
neopbx call-flows update <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the flow's id, from neopbx call-flows list |

| Flag | What it is |
|---|---|
| `--number NUMBER` | the flow's internal number |
| `--name NAME` | a name |
| `--department DEPARTMENT` | the department the flow belongs to |
| `--description DESCRIPTION` | what the flow is for |

Needs the permission callflow.edit; changes something, so the token needs read and write access. Calls `PATCH /api/call-flows/{id}`.

```sh
neopbx call-flows update 3 --name 'Orders'
```

### neopbx call-flows version

Show a published version with its document.

```sh
neopbx call-flows version <id> <version> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the flow's id, from neopbx call-flows list |
| `<version>` | the version's number, from neopbx call-flows versions |

Needs the permission callflow.view; only reads. Calls `GET /api/call-flows/{id}/versions/{version}`.

```sh
neopbx call-flows version 3 2 --value document > v2.json
```

### neopbx call-flows versions

List a flow's published versions, newest first.

```sh
neopbx call-flows versions <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the flow's id, from neopbx call-flows list |

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission callflow.view; only reads. Calls `GET /api/call-flows/{id}/versions`.

```sh
neopbx call-flows versions 3
```
