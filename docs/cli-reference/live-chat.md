## live-chat

The live chat widget on websites: widgets, their embed code, visitors and department visitor blocks.

### neopbx live-chat block

Block a visitor's address from this department's live chat widgets.

Shuts the visitor's address out of the widget's department's live chat widgets (chat and guest calls) until the block ends, without touching the console, SIP or other departments' widgets. Ends active sessions and guest call grants from that address in this department.

```sh
neopbx live-chat block <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the visitor's id, from neopbx live-chat visitors |

| Flag | What it is |
|---|---|
| `--reason REASON` | why, at most 200 characters |
| `--hours N` | 1 to 720; 24 when left out |

Needs the permission chat.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `POST /api/live-chat/visitors/{id}/block`.

```sh
neopbx live-chat block 12 --hours 48 --reason spam --yes
```

### neopbx live-chat blocks

List the active live chat visitor blocks.

```sh
neopbx live-chat blocks [flags]
```

| Flag | What it is |
|---|---|
| `--department DEPARTMENT` | only this department's |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission chat.edit; only reads. Calls `GET /api/live-chat/blocks`.

```sh
neopbx live-chat blocks
neopbx live-chat blocks --department 2
```

### neopbx live-chat busy

List the widgets that hold as many chats nobody answered as they may.

New visitors of these widgets are asked to try later until an agent takes a chat or one ends.

```sh
neopbx live-chat busy [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs a signed-in account; only reads. Calls `GET /api/live-chat/busy`.

### neopbx live-chat conversation-visitor

Show the visitor behind a chat conversation.

```sh
neopbx live-chat conversation-visitor <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the conversation's id |

Needs a signed-in account; only reads. Calls `GET /api/live-chat/conversations/{id}/visitor`.

```sh
neopbx live-chat conversation-visitor 40
```

### neopbx live-chat create

Add a live chat widget.

```sh
neopbx live-chat create --name NAME [flags]
```

| Flag | What it is |
|---|---|
| `--name NAME` | the widget's name, at most 80 characters (required) |
| `--department DEPARTMENT` | the department's id; the default one when left out |
| `--enabled` | whether the widget answers visitors |
| `--destination JSON` | where chats go, as JSON: {"kind":"queue","id":"2"}, or null |
| `--call` | offer a call from the browser |
| `--call-destination JSON` | where calls go, as JSON: {"kind":"ring_group","id":"1"}, or null |
| `--schedule SCHEDULE` | the office hours' id; empty is always open |
| `--language LANGUAGE` | a fixed language; empty follows the visitor's browser |
| `--origins A,B` | the sites the widget answers, comma-separated: https://www.example.com |
| `--look JSON` | colour, position, style, theme, show_on_mobile, agent_display, agent_name as JSON |
| `--texts JSON` | the widget's own texts by language as JSON: {"de":{"title":"..."}} |
| `--prechat JSON` | name, email and phone: off, optional or required, as JSON |
| `--offline-form` | show a form when nobody is there |
| `--offline-mail-to OFFLINE_MAIL_TO` | where offline messages are mailed |
| `--ratings` | ask visitors to rate the chat |
| `--transcript` | let visitors have the chat mailed |
| `--challenge proof_of_work\|off` | what a browser must do before a session |
| `--limits JSON` | the limits per address and widget as JSON |

Needs the permission chat.edit; changes something, so the token needs read and write access. Calls `POST /api/live-chat/widgets`.

```sh
neopbx live-chat create --name Website --destination '{"kind":"queue","id":"2"}' --origins https://www.example.com
```

### neopbx live-chat delete

Delete a live chat widget.

```sh
neopbx live-chat delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the widget's id, from neopbx live-chat list |

Needs the permission chat.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/live-chat/widgets/{id}`.

```sh
neopbx live-chat delete 1 --yes
```

### neopbx live-chat embed

Show the embed code of a widget.

```sh
neopbx live-chat embed <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the widget's id, from neopbx live-chat list |

Needs the permission chat.edit; only reads. Calls `GET /api/live-chat/widgets/{id}/embed`.

```sh
neopbx live-chat embed 1 --value snippet
```

### neopbx live-chat end

End a visitor's chat.

```sh
neopbx live-chat end <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the visitor's id, from neopbx live-chat visitors |

Needs a signed-in account; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `POST /api/live-chat/visitors/{id}/end`.

```sh
neopbx live-chat end 12 --yes
```

### neopbx live-chat list

List the live chat widgets.

```sh
neopbx live-chat list [flags]
```

| Flag | What it is |
|---|---|
| `--search SEARCH` | only widgets whose name holds this |
| `--department DEPARTMENT` | only this department's |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission chat.edit; only reads. Calls `GET /api/live-chat/widgets`.

```sh
neopbx live-chat list
neopbx live-chat list --value public_key
```

### neopbx live-chat new-key

Give a widget a new public key; the old embed code stops working.

```sh
neopbx live-chat new-key <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the widget's id, from neopbx live-chat list |

Needs the permission chat.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `POST /api/live-chat/widgets/{id}/key`.

```sh
neopbx live-chat new-key 1 --yes
```

### neopbx live-chat show

Show one live chat widget.

```sh
neopbx live-chat show <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the widget's id, from neopbx live-chat list |

Needs the permission chat.edit; only reads. Calls `GET /api/live-chat/widgets/{id}`.

```sh
neopbx live-chat show 1
```

### neopbx live-chat unblock

Lift a department live chat visitor block.

```sh
neopbx live-chat unblock <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the block's id, from neopbx live-chat blocks |

Needs the permission chat.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/live-chat/blocks/{id}`.

```sh
neopbx live-chat unblock 5 --yes
```

### neopbx live-chat update

Change a live chat widget. Give only what changes.

--origins replaces the list of sites.

```sh
neopbx live-chat update <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the widget's id, from neopbx live-chat list |

| Flag | What it is |
|---|---|
| `--name NAME` | the widget's name, at most 80 characters |
| `--department DEPARTMENT` | the department's id; the default one when left out |
| `--enabled` | whether the widget answers visitors |
| `--destination JSON` | where chats go, as JSON: {"kind":"queue","id":"2"}, or null |
| `--call` | offer a call from the browser |
| `--call-destination JSON` | where calls go, as JSON: {"kind":"ring_group","id":"1"}, or null |
| `--schedule SCHEDULE` | the office hours' id; empty is always open |
| `--language LANGUAGE` | a fixed language; empty follows the visitor's browser |
| `--origins A,B` | the sites the widget answers, comma-separated: https://www.example.com |
| `--look JSON` | colour, position, style, theme, show_on_mobile, agent_display, agent_name as JSON |
| `--texts JSON` | the widget's own texts by language as JSON: {"de":{"title":"..."}} |
| `--prechat JSON` | name, email and phone: off, optional or required, as JSON |
| `--offline-form` | show a form when nobody is there |
| `--offline-mail-to OFFLINE_MAIL_TO` | where offline messages are mailed |
| `--ratings` | ask visitors to rate the chat |
| `--transcript` | let visitors have the chat mailed |
| `--challenge proof_of_work\|off` | what a browser must do before a session |
| `--limits JSON` | the limits per address and widget as JSON |

Needs the permission chat.edit; changes something, so the token needs read and write access. Calls `PATCH /api/live-chat/widgets/{id}`.

```sh
neopbx live-chat update 1 --origins https://www.example.com,https://shop.example.com
neopbx live-chat update 1 --enabled false
```

### neopbx live-chat visitor

Show one visitor.

```sh
neopbx live-chat visitor <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the visitor's id, from neopbx live-chat visitors |

Needs a signed-in account; only reads. Calls `GET /api/live-chat/visitors/{id}`.

```sh
neopbx live-chat visitor 12
```

### neopbx live-chat visitors

List the visitors of the widgets.

```sh
neopbx live-chat visitors [flags]
```

| Flag | What it is |
|---|---|
| `--widget WIDGET` | only this widget's |
| `--active` | only visitors on the site now |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs a signed-in account; only reads. Calls `GET /api/live-chat/visitors`.

```sh
neopbx live-chat visitors --active
neopbx live-chat visitors --widget 1 --all
```
