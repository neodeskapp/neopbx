## backups

Backups of the whole server: make, download, restore and delete them, their schedule and the targets they are copied to.

### neopbx backups create

Start a backup of the whole server.

It runs in the background; neopbx backups status says when it is done. With a passphrase the backup is encrypted and holds the keys and the settings file.

```sh
neopbx backups create [flags]
```

| Flag | What it is |
|---|---|
| `--name NAME` | a name for the backup |
| `--passphrase-stdin` | read the passphrase from standard input (its first line), so it stays out of the command line |
| `--passphrase-fd N` | read the passphrase from the open file descriptor N, 3 or higher (its first line) |
| `--passphrase PASSPHRASE` | encrypts the backup; at least 12 characters |
| `--leave-out A,B` | optional groups to leave out (recordings) |
| `--target-ids A,B` | targets to copy it to |

Needs the permission backup.run; changes something, so the token needs read and write access. Calls `POST /api/backups`.

```sh
neopbx backups create --name "Before the update" --passphrase-stdin < passphrase.txt
```

### neopbx backups delete

Delete a backup from the server; copies on targets stay.

```sh
neopbx backups delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the backup's id, from neopbx backups list |

Needs the permission backup.run; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/backups/{id}`.

### neopbx backups download

Download a backup file.

A backup with keys also needs the permission backup.restore, which only the owner holds by default.

```sh
neopbx backups download <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the backup's id, from neopbx backups list |

Needs the permission backup.run; only reads; the answer holds secrets. Calls `GET /api/backups/{id}/download`.

```sh
neopbx backups download neopbx-20261205-023000-scheduled-1a2b3c -o backup.tar
```

### neopbx backups get

Show one backup: its version, contents and size.

```sh
neopbx backups get <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the backup's id, from neopbx backups list |

Needs the permission backup.view; only reads. Calls `GET /api/backups/{id}`.

### neopbx backups list

List the server's backups, newest first.

```sh
neopbx backups list [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission backup.view; only reads. Calls `GET /api/backups`.

```sh
neopbx backups list
neopbx backups list --all --value id
```

### neopbx backups restore

Restore a backup: the server checks it, makes a safety backup and restarts with it.

Every session ends and the accounts, settings and keys are the backup's. A backup of a newer NeoPBX or with a wrong passphrase changes nothing; neopbx backups status says why.

```sh
neopbx backups restore <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the backup's id, from neopbx backups list |

| Flag | What it is |
|---|---|
| `--passphrase-stdin` | read the passphrase from standard input (its first line), so it stays out of the command line |
| `--passphrase-fd N` | read the passphrase from the open file descriptor N, 3 or higher (its first line) |
| `--passphrase PASSPHRASE` | the backup's passphrase |
| `--secret-stdin` | read the secret from standard input (its first line), so it stays out of the command line |
| `--secret-fd N` | read the secret from the open file descriptor N, 3 or higher (its first line) |
| `--secret SECRET` | the old server's secret, for a backup without keys from another server |

Needs the permission backup.restore; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; runs something on the server or a phone; changes who may do what. Calls `POST /api/backups/{id}/restore`.

```sh
neopbx backups restore neopbx-20261205-023000-scheduled-1a2b3c --passphrase-stdin --yes < passphrase.txt
```

### neopbx backups schedule

Show the backup schedule.

```sh
neopbx backups schedule [flags]
```

Needs the permission backup.view; only reads. Calls `GET /api/backups/schedule`.

### neopbx backups schedule-set

Change the backup schedule; settings you leave out stay as they are.

```sh
neopbx backups schedule-set [flags]
```

| Flag | What it is |
|---|---|
| `--enabled` | true makes backups by themselves |
| `--frequency hourly\|daily\|weekly` | how often |
| `--time TIME` | HH:MM in the server's time zone; hourly uses the minutes |
| `--weekday N` | weekly: 0 Sunday to 6 Saturday |
| `--keep-count N` | how many scheduled backups to keep (0: any number) |
| `--keep-days N` | remove scheduled backups older than this many days (0: never) |
| `--leave-out A,B` | optional groups to leave out (recordings) |
| `--target-ids A,B` | targets to copy each backup to |
| `--passphrase-stdin` | read the passphrase from standard input (its first line), so it stays out of the command line |
| `--passphrase-fd N` | read the passphrase from the open file descriptor N, 3 or higher (its first line) |
| `--passphrase PASSPHRASE` | encrypts the scheduled backups; empty removes it |

Needs the permission backup.run; changes something, so the token needs read and write access. Calls `PUT /api/backups/schedule`.

```sh
neopbx backups schedule-set --enabled true --frequency daily --time 02:30 --keep-count 14
```

### neopbx backups status

Show what runs, what ran last, the next scheduled run and the last restore.

```sh
neopbx backups status [flags]
```

Needs the permission backup.view; only reads. Calls `GET /api/backups/status`.

```sh
neopbx backups status --value running
```

### neopbx backups target-add

Add a target backups are copied to: a folder, an SFTP server or S3-compatible storage.

```sh
neopbx backups target-add --name NAME --kind folder|sftp|s3 [flags]
```

| Flag | What it is |
|---|---|
| `--name NAME` | a name for the target (required) |
| `--kind folder\|sftp\|s3` | where the copies go (required) |
| `--enabled` | false keeps the target without copying to it |
| `--path PATH` | folder: an absolute path on the server |
| `--host HOST` | sftp: the server's name or address |
| `--port N` | sftp: its port (22) |
| `--user USER` | sftp: the user name |
| `--folder FOLDER` | sftp: the folder on the server |
| `--host-key HOST_KEY` | sftp: the server's public key to trust, as backups target-test names it |
| `--password-stdin` | read the password from standard input (its first line), so it stays out of the command line |
| `--password-fd N` | read the password from the open file descriptor N, 3 or higher (its first line) |
| `--password PASSWORD` | sftp: the password |
| `--private-key-stdin` | read the private key from standard input (its first line), so it stays out of the command line |
| `--private-key-fd N` | read the private key from the open file descriptor N, 3 or higher (its first line) |
| `--private-key PRIVATE_KEY` | sftp: an unencrypted private key in PEM |
| `--endpoint ENDPOINT` | s3: https://host[:port] of the storage |
| `--region REGION` | s3: the region (us-east-1) |
| `--bucket BUCKET` | s3: the bucket |
| `--prefix PREFIX` | s3: a folder in the bucket |
| `--path-style` | s3: the bucket in the path, as MinIO and most servers want |
| `--access-key-id ACCESS_KEY_ID` | s3: the access key |
| `--secret-access-key-stdin` | read the secret access key from standard input (its first line), so it stays out of the command line |
| `--secret-access-key-fd N` | read the secret access key from the open file descriptor N, 3 or higher (its first line) |
| `--secret-access-key SECRET_ACCESS_KEY` | s3: the secret key |
| `--allowed-networks A,B` | private networks the target may reach (192.168.10.0/24) |

Needs the permission backup.run; changes something, so the token needs read and write access. Calls `POST /api/backup-targets`.

```sh
neopbx backups target-add --name NAS --kind folder --path /mnt/nas/neopbx
neopbx backups target-add --name Offsite --kind s3 --endpoint https://s3.eu-central-1.amazonaws.com --region eu-central-1 --bucket fernhill-pbx --access-key-id AKIA... --secret-access-key-stdin
```

### neopbx backups target-change

Change a backup target; settings you leave out stay as they are.

```sh
neopbx backups target-change <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the target's id, from neopbx backups target-list |

| Flag | What it is |
|---|---|
| `--name NAME` | a name for the target |
| `--kind folder\|sftp\|s3` | where the copies go |
| `--enabled` | false keeps the target without copying to it |
| `--path PATH` | folder: an absolute path on the server |
| `--host HOST` | sftp: the server's name or address |
| `--port N` | sftp: its port (22) |
| `--user USER` | sftp: the user name |
| `--folder FOLDER` | sftp: the folder on the server |
| `--host-key HOST_KEY` | sftp: the server's public key to trust, as backups target-test names it |
| `--password-stdin` | read the password from standard input (its first line), so it stays out of the command line |
| `--password-fd N` | read the password from the open file descriptor N, 3 or higher (its first line) |
| `--password PASSWORD` | sftp: the password |
| `--private-key-stdin` | read the private key from standard input (its first line), so it stays out of the command line |
| `--private-key-fd N` | read the private key from the open file descriptor N, 3 or higher (its first line) |
| `--private-key PRIVATE_KEY` | sftp: an unencrypted private key in PEM |
| `--endpoint ENDPOINT` | s3: https://host[:port] of the storage |
| `--region REGION` | s3: the region (us-east-1) |
| `--bucket BUCKET` | s3: the bucket |
| `--prefix PREFIX` | s3: a folder in the bucket |
| `--path-style` | s3: the bucket in the path, as MinIO and most servers want |
| `--access-key-id ACCESS_KEY_ID` | s3: the access key |
| `--secret-access-key-stdin` | read the secret access key from standard input (its first line), so it stays out of the command line |
| `--secret-access-key-fd N` | read the secret access key from the open file descriptor N, 3 or higher (its first line) |
| `--secret-access-key SECRET_ACCESS_KEY` | s3: the secret key |
| `--allowed-networks A,B` | private networks the target may reach (192.168.10.0/24) |

Needs the permission backup.run; changes something, so the token needs read and write access. Calls `PATCH /api/backup-targets/{id}`.

### neopbx backups target-delete

Remove a backup target; the files on it stay.

```sh
neopbx backups target-delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the target's id, from neopbx backups target-list |

Needs the permission backup.run; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/backup-targets/{id}`.

### neopbx backups target-get

Show one backup target.

```sh
neopbx backups target-get <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the target's id, from neopbx backups target-list |

Needs the permission backup.view; only reads. Calls `GET /api/backup-targets/{id}`.

### neopbx backups target-list

List the targets backups are copied to.

```sh
neopbx backups target-list [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission backup.view; only reads. Calls `GET /api/backup-targets`.

### neopbx backups target-test

Connect to a backup target and count the backups there.

An SFTP server whose host key is not trusted yet answers with the key it showed; compare its fingerprint and pass the key to backups target-change --host-key.

```sh
neopbx backups target-test <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the target's id, from neopbx backups target-list |

Needs the permission backup.run; changes something, so the token needs read and write access. Calls `POST /api/backup-targets/{id}/test`.
