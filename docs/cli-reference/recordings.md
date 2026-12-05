## recordings

Call recordings: list, play, download and delete them, and the recording settings.

### neopbx recordings delete

Delete a recording, on the server and in the archive.

```sh
neopbx recordings delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the recording's id, from neopbx recordings list |

Needs the permission recording.delete; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/recordings/{id}`.

```sh
neopbx recordings delete 3f2a9c1e0b7d4a55 --yes
```

### neopbx recordings download

Download a recording as a file.

```sh
neopbx recordings download <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the recording's id, from neopbx recordings list |

Needs a signed-in account; only reads. Calls `GET /api/recordings/{id}/download`.

```sh
neopbx recordings download 3f2a9c1e0b7d4a55 -o call.wav
```

### neopbx recordings get

Show one recording.

```sh
neopbx recordings get <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the recording's id, from neopbx recordings list |

Needs a signed-in account; only reads. Calls `GET /api/recordings/{id}`.

```sh
neopbx recordings get 3f2a9c1e0b7d4a55
```

### neopbx recordings list

List the recordings, newest first.

```sh
neopbx recordings list [flags]
```

| Flag | What it is |
|---|---|
| `--extension EXTENSION` | recordings this extension took part in |
| `--direction DIRECTION` | internal, inbound, outbound or emergency |
| `--state STATE` | recording, processing, ready or failed |
| `--number NUMBER` | part of a number or name |
| `--call CALL` | the recordings of one call |
| `--from FROM` | started at or after, RFC 3339 |
| `--to TO` | started before, RFC 3339 |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs a signed-in account; only reads. Calls `GET /api/recordings`.

```sh
neopbx recordings list --direction inbound --from 2026-12-01T00:00:00.000Z
```

### neopbx recordings play

Save a recording's audio to listen to.

WAV with a party per channel in stereo. Write it to a file with -o.

```sh
neopbx recordings play <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the recording's id, from neopbx recordings list |

Needs a signed-in account; only reads. Calls `GET /api/recordings/{id}/audio`.

```sh
neopbx recordings play 3f2a9c1e0b7d4a55 -o call.wav
```

### neopbx recordings settings

Show the recording settings and the storage.

```sh
neopbx recordings settings [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/recordings/settings`.

```sh
neopbx recordings settings
```

### neopbx recordings update-settings

Change the recording settings. Give only what changes.

```sh
neopbx recordings update-settings [flags]
```

| Flag | What it is |
|---|---|
| `--stereo` | a party per channel in calls of two |
| `--retention-days N` | days a recording is kept when its rule says nothing; 0 keeps it |
| `--quota-bytes N` | what recordings may take; 0 for no cap |
| `--min-free-bytes N` | free disk to keep; below it no new call is recorded |
| `--encrypt` | encrypt new recordings with the server secret |
| `--archive-target ARCHIVE_TARGET` | the backup target to archive to; empty for none |
| `--archive-after-days N` | archive recordings older than this; 0 turns it off |
| `--archive-mode copy\|move` | copy keeps the file on the server, move does not |
| `--toggle-code TOGGLE_CODE` | the code that starts and stops a recording during a call |
| `--pause-code PAUSE_CODE` | the code that pauses and resumes it |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PATCH /api/recordings/settings`.

```sh
neopbx recordings update-settings --retention-days 30 --encrypt
```
