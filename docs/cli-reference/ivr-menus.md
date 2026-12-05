## ivr-menus

Digital receptionists: IVR menus with greetings, keys and office hours.

### neopbx ivr-menus create

Add an IVR menu with a number of the number space.

```sh
neopbx ivr-menus create --number NUMBER --name NAME [flags]
```

| Flag | What it is |
|---|---|
| `--number NUMBER` | the menu's internal number (required) |
| `--name NAME` | a name, such as Main menu (required) |
| `--department DEPARTMENT` | the department the menu belongs to |
| `--language LANGUAGE` | the language for callers no rule and no key gave one, such as de |
| `--greetings JSON` | the greetings as JSON: [{"language":"","prompt":"ivr.welcome"}] |
| `--options JSON` | what each key does as JSON: [{"key":"1","action":"destination","destination":{"kind":"extension","id":"5"},"prompt":"ivr.option_sales"}] |
| `--language-rules JSON` | languages by the caller's number as JSON: [{"caller_pattern":"+43*","language":"de"}] |
| `--direct-dial` | callers may dial an extension during the menu |
| `--timeout-seconds N` | how long the menu waits for a key, 1 to 60 |
| `--repeats N` | how often the menu plays again without a key, 0 to 5 |
| `--max-invalid N` | how many wrong keys the menu takes, 1 to 10 |
| `--timeout-destination JSON` | where the call goes when no key came, as JSON: {"kind":"extension","id":"5"}, or null for none |
| `--invalid-destination JSON` | where the call goes after the last wrong key, as JSON: {"kind":"extension","id":"5"}, or null for none |
| `--schedule SCHEDULE` | the office hours calls follow (a schedule's id); empty for none |
| `--closed-destination JSON` | where calls go while the office hours are not open, as JSON: {"kind":"extension","id":"5"}, or null for none |
| `--break-destination JSON` | where calls go during a break, as JSON: {"kind":"extension","id":"5"}, or null for none |
| `--holiday-destination JSON` | where calls go on a holiday, as JSON: {"kind":"extension","id":"5"}, or null for none |

Needs the permission ivr.edit; changes something, so the token needs read and write access. Calls `POST /api/ivr-menus`.

```sh
neopbx ivr-menus create --number 500 --name 'Main menu' --direct-dial --options '[{"key":"1","action":"destination","destination":{"kind":"extension","id":"5"},"prompt":"ivr.option_sales"}]'
```

### neopbx ivr-menus delete

Delete an IVR menu nothing sends calls to, with its recordings.

```sh
neopbx ivr-menus delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the menu's id, from neopbx ivr-menus list |

Needs the permission ivr.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/ivr-menus/{id}`.

```sh
neopbx ivr-menus delete 2 --yes
```

### neopbx ivr-menus greeting

Save the recording of a greeting as a WAV file to listen to.

```sh
neopbx ivr-menus greeting <id> <language> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the menu's id, from neopbx ivr-menus list |
| `<language>` | a language code such as de, or default for the greeting of every language |

Needs the permission ivr.view; only reads. Calls `GET /api/ivr-menus/{id}/greetings/{language}/recording`.

```sh
neopbx ivr-menus greeting 2 default -o greeting.wav
```

### neopbx ivr-menus list

List the IVR menus.

```sh
neopbx ivr-menus list [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission ivr.view; only reads. Calls `GET /api/ivr-menus`.

```sh
neopbx ivr-menus list
```

### neopbx ivr-menus remove-greeting

Remove the recording of a greeting, so its prompt plays again.

```sh
neopbx ivr-menus remove-greeting <id> <language> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the menu's id, from neopbx ivr-menus list |
| `<language>` | a language code such as de, or default for the greeting of every language |

Needs the permission ivr.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/ivr-menus/{id}/greetings/{language}/recording`.

```sh
neopbx ivr-menus remove-greeting 2 de --yes
```

### neopbx ivr-menus show

Show an IVR menu.

```sh
neopbx ivr-menus show <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the menu's id, from neopbx ivr-menus list |

Needs the permission ivr.view; only reads. Calls `GET /api/ivr-menus/{id}`.

```sh
neopbx ivr-menus show 2
```

### neopbx ivr-menus update

Change an IVR menu. Give only what changes.

```sh
neopbx ivr-menus update <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the menu's id, from neopbx ivr-menus list |

| Flag | What it is |
|---|---|
| `--number NUMBER` | the menu's internal number |
| `--name NAME` | a name, such as Main menu |
| `--department DEPARTMENT` | the department the menu belongs to |
| `--language LANGUAGE` | the language for callers no rule and no key gave one, such as de |
| `--greetings JSON` | the greetings as JSON: [{"language":"","prompt":"ivr.welcome"}] |
| `--options JSON` | what each key does as JSON: [{"key":"1","action":"destination","destination":{"kind":"extension","id":"5"},"prompt":"ivr.option_sales"}] |
| `--language-rules JSON` | languages by the caller's number as JSON: [{"caller_pattern":"+43*","language":"de"}] |
| `--direct-dial` | callers may dial an extension during the menu |
| `--timeout-seconds N` | how long the menu waits for a key, 1 to 60 |
| `--repeats N` | how often the menu plays again without a key, 0 to 5 |
| `--max-invalid N` | how many wrong keys the menu takes, 1 to 10 |
| `--timeout-destination JSON` | where the call goes when no key came, as JSON: {"kind":"extension","id":"5"}, or null for none |
| `--invalid-destination JSON` | where the call goes after the last wrong key, as JSON: {"kind":"extension","id":"5"}, or null for none |
| `--schedule SCHEDULE` | the office hours calls follow (a schedule's id); empty for none |
| `--closed-destination JSON` | where calls go while the office hours are not open, as JSON: {"kind":"extension","id":"5"}, or null for none |
| `--break-destination JSON` | where calls go during a break, as JSON: {"kind":"extension","id":"5"}, or null for none |
| `--holiday-destination JSON` | where calls go on a holiday, as JSON: {"kind":"extension","id":"5"}, or null for none |

Needs the permission ivr.edit; changes something, so the token needs read and write access. Calls `PATCH /api/ivr-menus/{id}`.

```sh
neopbx ivr-menus update 2 --schedule 3 --closed-destination '{"kind":"extension","id":"7"}'
```

### neopbx ivr-menus upload-greeting

Upload a WAV recording of a greeting; it plays instead of the prompts.

```sh
neopbx ivr-menus upload-greeting <id> <language> --file PATH [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the menu's id, from neopbx ivr-menus list |
| `<language>` | a language code such as de, or default for the greeting of every language |

| Flag | What it is |
|---|---|
| `--file PATH` | the file to upload |

Needs the permission ivr.edit; changes something, so the token needs read and write access. Calls `PUT /api/ivr-menus/{id}/greetings/{language}/recording`.

```sh
neopbx ivr-menus upload-greeting 2 de --file begruessung.wav
```
