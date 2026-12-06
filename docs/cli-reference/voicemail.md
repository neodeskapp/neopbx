## voicemail

Voicemail: boxes, messages, greetings and the settings.

### neopbx voicemail box

Show one voicemail box.

```sh
neopbx voicemail box <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the box's id, from neopbx voicemail boxes or neopbx voicemail mine |

Needs a signed-in account; only reads. Calls `GET /api/voicemail/boxes/{id}`.

### neopbx voicemail boxes

List the voicemail boxes.

```sh
neopbx voicemail boxes [flags]
```

| Flag | What it is |
|---|---|
| `--kind extension\|shared` | only boxes of extensions or only shared boxes |
| `--department DEPARTMENT` | only this department's |
| `--search SEARCH` | part of the number or the name |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission voicemail.view; only reads. Calls `GET /api/voicemail/boxes`.

```sh
neopbx voicemail boxes --kind shared
neopbx voicemail boxes --search 20
```

### neopbx voicemail create-box

Make a shared box with a number of its own.

```sh
neopbx voicemail create-box --number NUMBER --name NAME [flags]
```

| Flag | What it is |
|---|---|
| `--number NUMBER` | a free internal number (required) |
| `--name NAME` | the box's name (required) |
| `--department DEPARTMENT` | the department; default the default department |
| `--delivery none\|notify\|attach\|attach_delete` | mail about new messages |
| `--members A,B` | extension ids that listen to the box |

Needs the permission voicemail.edit; changes something, so the token needs read and write access. Calls `POST /api/voicemail/boxes`.

```sh
neopbx voicemail create-box --number 690 --name Support --members 4,7
```

### neopbx voicemail delete

Delete a message.

```sh
neopbx voicemail delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the message's id, from neopbx voicemail messages |

Needs a signed-in account; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/voicemail/messages/{id}`.

### neopbx voicemail delete-box

Delete a shared box with its messages and greetings.

```sh
neopbx voicemail delete-box <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the box's id, from neopbx voicemail boxes or neopbx voicemail mine |

Needs the permission voicemail.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/voicemail/boxes/{id}`.

### neopbx voicemail delete-greeting

Delete a greeting; the box plays its default again.

```sh
neopbx voicemail delete-greeting <id> <kind> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the box's id, from neopbx voicemail boxes or neopbx voicemail mine |
| `<kind>` | unavailable, busy, temporary or name |

Needs a signed-in account; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/voicemail/boxes/{id}/greetings/{kind}`.

### neopbx voicemail forward

Put a copy of a message into another box.

```sh
neopbx voicemail forward <id> --box BOX [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the message's id, from neopbx voicemail messages |

| Flag | What it is |
|---|---|
| `--box BOX` | the target box's id (required) |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `POST /api/voicemail/messages/{id}/forward`.

### neopbx voicemail greeting-audio

Save a greeting as a WAV file.

```sh
neopbx voicemail greeting-audio <id> <kind> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the box's id, from neopbx voicemail boxes or neopbx voicemail mine |
| `<kind>` | unavailable, busy, temporary or name |

| Flag | What it is |
|---|---|
| `--original` | the file as it was uploaded |

Needs a signed-in account; only reads. Calls `GET /api/voicemail/boxes/{id}/greetings/{kind}/audio`.

```sh
neopbx voicemail greeting-audio 3 busy -o busy.wav
```

### neopbx voicemail greetings

List the recorded greetings of a box.

```sh
neopbx voicemail greetings <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the box's id, from neopbx voicemail boxes or neopbx voicemail mine |

Needs a signed-in account; only reads. Calls `GET /api/voicemail/boxes/{id}/greetings`.

### neopbx voicemail listen

Save a message's recording as a WAV file.

Write it to a file with -o.

```sh
neopbx voicemail listen <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the message's id, from neopbx voicemail messages |

Needs a signed-in account; only reads. Calls `GET /api/voicemail/messages/{id}/audio`.

```sh
neopbx voicemail listen 41 -o message.wav
```

### neopbx voicemail mark

Mark a message heard or new.

```sh
neopbx voicemail mark <id> --heard [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the message's id, from neopbx voicemail messages |

| Flag | What it is |
|---|---|
| `--heard` | true for heard, false for new (required) |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `PATCH /api/voicemail/messages/{id}`.

```sh
neopbx voicemail mark 41 --heard true
```

### neopbx voicemail message

Show one message.

```sh
neopbx voicemail message <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the message's id, from neopbx voicemail messages |

Needs a signed-in account; only reads. Calls `GET /api/voicemail/messages/{id}`.

### neopbx voicemail messages

List the messages of a box, newest first.

```sh
neopbx voicemail messages <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the box's id, from neopbx voicemail boxes or neopbx voicemail mine |

| Flag | What it is |
|---|---|
| `--heard new\|heard` | only new or only heard messages |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs a signed-in account; only reads. Calls `GET /api/voicemail/boxes/{id}/messages`.

```sh
neopbx voicemail messages 3 --heard new
```

### neopbx voicemail mine

List your own box and the shared boxes you listen to.

```sh
neopbx voicemail mine [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs a signed-in account; only reads. Calls `GET /api/voicemail/my-boxes`.

```sh
neopbx voicemail mine
```

### neopbx voicemail move

Move a message to another box you reach.

```sh
neopbx voicemail move <id> --box BOX [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the message's id, from neopbx voicemail messages |

| Flag | What it is |
|---|---|
| `--box BOX` | the target box's id (required) |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `POST /api/voicemail/messages/{id}/move`.

### neopbx voicemail record-greeting

Ring your phone to record a greeting after the tone.

```sh
neopbx voicemail record-greeting <id> <kind> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the box's id, from neopbx voicemail boxes or neopbx voicemail mine |
| `<kind>` | unavailable, busy, temporary or name |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/voicemail/boxes/{id}/greetings/{kind}/record`.

### neopbx voicemail set-box

Change a voicemail box.

The owner changes the own settings; name, number, operator, max messages and members need voicemail.edit.

```sh
neopbx voicemail set-box <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the box's id, from neopbx voicemail boxes or neopbx voicemail mine |

| Flag | What it is |
|---|---|
| `--enabled` | callers can leave messages |
| `--take-unanswered` | unanswered calls of the extension end in the box |
| `--skip-pin-own-device` | own phones open the menu without the PIN |
| `--play-caller-id` | the menu says who called |
| `--play-received-at` | the menu says when a message came |
| `--language LANGUAGE` | the prompts' language (en, de); empty follows the department |
| `--temporary-greeting` | play the temporary greeting |
| `--temporary-until TEMPORARY_UNTIL` | when the temporary greeting stops, RFC 3339 |
| `--clear-temporary-until` | take the end of the temporary greeting away |
| `--delivery none\|notify\|attach\|attach_delete` | mail about new messages |
| `--mail-address MAIL_ADDRESS` | where the mails go; empty for the account's address |
| `--name NAME` | a shared box's name |
| `--number NUMBER` | a shared box's number |
| `--operator JSON` | where * during the greeting goes, as {"kind":"extension","id":"4"} |
| `--max-messages N` | messages the box keeps; 0 for the server's setting |
| `--members A,B` | extension ids of a shared box's members |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `PATCH /api/voicemail/boxes/{id}`.

```sh
neopbx voicemail set-box 3 --delivery attach --mail-address clara@fernhill-it.example
```

### neopbx voicemail set-pin

Set the PIN of a box for the dial-in menu.

```sh
neopbx voicemail set-pin <id> (--pin-stdin | --pin-fd N | --pin PIN) [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the box's id, from neopbx voicemail boxes or neopbx voicemail mine |

| Flag | What it is |
|---|---|
| `--pin-stdin` | read the pin from standard input (its first line), so it stays out of the command line |
| `--pin-fd N` | read the pin from the open file descriptor N, 3 or higher (its first line) |
| `--pin PIN` | digits; nothing trivial (this, --pin-stdin or --pin-fd is required) |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `PUT /api/voicemail/boxes/{id}/pin`.

```sh
neopbx voicemail set-pin 3 --pin-stdin
```

### neopbx voicemail set-settings

Change the voicemail settings.

```sh
neopbx voicemail set-settings [flags]
```

| Flag | What it is |
|---|---|
| `--max-message-seconds N` | the longest message |
| `--min-message-seconds N` | shorter messages are discarded |
| `--silence-seconds N` | silence that ends a recording; 0 never |
| `--max-messages N` | messages a box keeps |
| `--pin-min-length N` | the shortest PIN |
| `--pin-max-failures N` | wrong PINs before the lockout |
| `--pin-lockout-seconds N` | how long the lockout lasts |
| `--retention-days N` | delete older messages; 0 keeps them |
| `--quota-bytes N` | all voicemail together; 0 is no limit |
| `--warn-percent N` | mail the admins at this share of the quota |
| `--callback` | the menu may call a caller back from the box's own extension's phones |
| `--callback-outside` | the menu may call back also when reached from outside or another extension |
| `--attach-max-bytes N` | larger recordings go by link |
| `--default-delivery none\|notify\|attach\|attach_delete` | the delivery of new boxes |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PATCH /api/voicemail/settings`.

```sh
neopbx voicemail set-settings --retention-days 90 --callback true
```

### neopbx voicemail settings

Show the voicemail settings.

```sh
neopbx voicemail settings [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/voicemail/settings`.

### neopbx voicemail unlock

End the lockout of a box after wrong PINs.

```sh
neopbx voicemail unlock <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the box's id, from neopbx voicemail boxes or neopbx voicemail mine |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `POST /api/voicemail/boxes/{id}/unlock`.

### neopbx voicemail upload-greeting

Upload a WAV or MP3 file as a greeting of a box.

```sh
neopbx voicemail upload-greeting <id> <kind> --file PATH [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the box's id, from neopbx voicemail boxes or neopbx voicemail mine |
| `<kind>` | unavailable, busy, temporary or name |

| Flag | What it is |
|---|---|
| `--file PATH` | the file to upload |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `PUT /api/voicemail/boxes/{id}/greetings/{kind}`.

```sh
neopbx voicemail upload-greeting 3 unavailable --file greeting.wav
```

### neopbx voicemail usage

Show how much voicemail the server holds.

```sh
neopbx voicemail usage [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/voicemail/usage`.
