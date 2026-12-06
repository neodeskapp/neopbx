## meetings

Video meetings: your meetings and personal room, their participants, recordings and settings.

### neopbx meetings action

Lock, unlock, end or record a meeting, or admit its lobby.

```sh
neopbx meetings action <id> --action admit_all|lock|unlock|end|start_recording|stop_recording [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the meeting's id, from neopbx meetings list |

| Flag | What it is |
|---|---|
| `--action admit_all\|lock\|unlock\|end\|start_recording\|stop_recording` | what to do (required) |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `POST /api/meetings/{id}/actions`.

```sh
neopbx meetings action 12 --action lock
neopbx meetings action 12 --action end
```

### neopbx meetings create

Make a scheduled or ad hoc meeting.

```sh
neopbx meetings create [flags]
```

| Flag | What it is |
|---|---|
| `--kind scheduled\|instant` | scheduled or instant (the default) |
| `--title TITLE` | the title |
| `--description DESCRIPTION` | what the meeting is about |
| `--profile meeting\|webinar` | meeting or webinar |
| `--lobby` | participants wait until an organiser admits them |
| `--wait-for-organiser` | participants wait until an organiser is there |
| `--allow-guests` | people without an account may join by link |
| `--rights JSON` | what participants may send, as JSON: {"audio":true,"video":true,"screen_share":false,"chat":true} |
| `--starts-at STARTS_AT` | the start of a scheduled meeting, RFC 3339 |
| `--ends-at ENDS_AT` | the end of a scheduled meeting, RFC 3339 |
| `--time-zone TIME_ZONE` | the time zone of invitations, such as Europe/Berlin |
| `--passcode PASSCODE` | four to ten digits, or empty for none |
| `--invitees JSON` | who to invite, as JSON: [{"email":"kai@example.org","name":"Kai"}] |
| `--department DEPARTMENT` | the department |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `POST /api/meetings`.

```sh
neopbx meetings create --title "Planning" --kind scheduled --starts-at 2026-12-10T09:00:00Z --ends-at 2026-12-10T10:00:00Z --passcode 482913
```

### neopbx meetings delete

Delete a meeting.

```sh
neopbx meetings delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the meeting's id, from neopbx meetings list |

Needs a signed-in account; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/meetings/{id}`.

```sh
neopbx meetings delete 12 --yes
```

### neopbx meetings dial-out

Call a phone into a live meeting with your extension's rules.

```sh
neopbx meetings dial-out <id> --number NUMBER [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the meeting's id, from neopbx meetings list |

| Flag | What it is |
|---|---|
| `--number NUMBER` | the number to call (required) |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/meetings/{id}/dial-out`.

```sh
neopbx meetings dial-out 12 --number 030 23125017
```

### neopbx meetings get

Show a meeting.

```sh
neopbx meetings get <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the meeting's id, from neopbx meetings list |

Needs a signed-in account; only reads; the answer holds secrets. Calls `GET /api/meetings/{id}`.

```sh
neopbx meetings get 12
```

### neopbx meetings ics

Save the calendar invitation of a scheduled meeting (use --output).

```sh
neopbx meetings ics <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the meeting's id, from neopbx meetings list |

Needs a signed-in account; only reads. Calls `GET /api/meetings/{id}/invitation.ics`.

```sh
neopbx meetings ics 12 -o meeting.ics
```

### neopbx meetings invite

Mail the invitations of a scheduled meeting.

```sh
neopbx meetings invite <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the meeting's id, from neopbx meetings list |

| Flag | What it is |
|---|---|
| `--emails A,B` | only these invitees |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `POST /api/meetings/{id}/invitations`.

```sh
neopbx meetings invite 12
```

### neopbx meetings list

List your meetings.

--everyone adds the meetings of the departments meeting.view reaches.

```sh
neopbx meetings list [flags]
```

| Flag | What it is |
|---|---|
| `--everyone mine\|all` | also the meetings of the departments you may see |
| `--kind personal\|scheduled\|instant` | only this kind |
| `--search SEARCH` | part of the title or the meeting number |
| `--upcoming true\|false` | only meetings still to come |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs a signed-in account; only reads. Calls `GET /api/meetings`.

```sh
neopbx meetings list --upcoming true
neopbx meetings list --everyone all --search budget
```

### neopbx meetings participant-action

Admit, deny, remove or mute a participant.

```sh
neopbx meetings participant-action <id> <pid> --action admit|deny|remove|mute_audio|mute_video|stop_screen_share|make_co_organiser|make_participant|lower_hand [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the meeting's id, from neopbx meetings list |
| `<pid>` | the participant's id, from neopbx meetings participants |

| Flag | What it is |
|---|---|
| `--action admit\|deny\|remove\|mute_audio\|mute_video\|stop_screen_share\|make_co_organiser\|make_participant\|lower_hand` | what to do (required) |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `POST /api/meetings/{id}/participants/{pid}/actions`.

```sh
neopbx meetings participant-action 12 40 --action admit
```

### neopbx meetings participants

List the participants of a meeting's current session.

```sh
neopbx meetings participants <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the meeting's id, from neopbx meetings list |

Needs a signed-in account; only reads. Calls `GET /api/meetings/{id}/participants`.

```sh
neopbx meetings participants 12
```

### neopbx meetings personal

Show your personal room.

```sh
neopbx meetings personal [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/meetings/personal`.

```sh
neopbx meetings personal
```

### neopbx meetings personal-setup

Set up your personal room, or show the one you have.

```sh
neopbx meetings personal-setup [flags]
```

Needs a signed-in account; changes something, so the token needs read and write access. Calls `POST /api/meetings/personal`.

```sh
neopbx meetings personal-setup
```

### neopbx meetings recording-delete

Delete a recording.

```sh
neopbx meetings recording-delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the recording's id, from neopbx meetings recordings |

Needs a signed-in account; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/meetings/recordings/{id}`.

```sh
neopbx meetings recording-delete 3 --yes
```

### neopbx meetings recording-download

Save a recording (use --output).

```sh
neopbx meetings recording-download <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the recording's id, from neopbx meetings recordings |

Needs a signed-in account; only reads. Calls `GET /api/meetings/recordings/{id}/file`.

```sh
neopbx meetings recording-download 3 -o meeting.mp4
```

### neopbx meetings recordings

List a meeting's recordings.

```sh
neopbx meetings recordings <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the meeting's id, from neopbx meetings list |

Needs a signed-in account; only reads. Calls `GET /api/meetings/{id}/recordings`.

```sh
neopbx meetings recordings 12
```

### neopbx meetings settings

Show the meeting settings.

```sh
neopbx meetings settings [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/meetings/settings`.

```sh
neopbx meetings settings
```

### neopbx meetings settings-set

Change the meeting settings.

```sh
neopbx meetings settings-set [flags]
```

| Flag | What it is |
|---|---|
| `--max-participants N` | the most people in one meeting, 2 to 1000 |
| `--recording-retention-days N` | how long recordings are kept, 0 for ever |
| `--dial-in-number DIAL_IN_NUMBER` | the number invitations name for dial-in |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PUT /api/meetings/settings`.

```sh
neopbx meetings settings-set --max-participants 50 --dial-in-number +493023125100
```

### neopbx meetings status

Show whether the server runs meetings and whether the SFU answers.

```sh
neopbx meetings status [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/meetings/status`.

```sh
neopbx meetings status
```

### neopbx meetings update

Change a meeting.

```sh
neopbx meetings update <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the meeting's id, from neopbx meetings list |

| Flag | What it is |
|---|---|
| `--title TITLE` | the title |
| `--description DESCRIPTION` | what the meeting is about |
| `--profile meeting\|webinar` | meeting or webinar |
| `--lobby` | participants wait until an organiser admits them |
| `--wait-for-organiser` | participants wait until an organiser is there |
| `--allow-guests` | people without an account may join by link |
| `--rights JSON` | what participants may send, as JSON: {"audio":true,"video":true,"screen_share":false,"chat":true} |
| `--starts-at STARTS_AT` | the start of a scheduled meeting, RFC 3339 |
| `--ends-at ENDS_AT` | the end of a scheduled meeting, RFC 3339 |
| `--time-zone TIME_ZONE` | the time zone of invitations, such as Europe/Berlin |
| `--passcode PASSCODE` | four to ten digits, or empty for none |
| `--invitees JSON` | who to invite, as JSON: [{"email":"kai@example.org","name":"Kai"}] |
| `--locked` | only organisers may join |
| `--department DEPARTMENT` | the department |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `PATCH /api/meetings/{id}`.

```sh
neopbx meetings update 12 --lobby true
```
