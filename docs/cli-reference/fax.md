## fax

Fax: boxes, faxes received and sent, fax detection and the settings.

### neopbx fax box-create

Add a fax box.

A user's box needs the extension of its owner. The internal number is reserved in the number space; point a DID at the box with neopbx dids update --destination '{"kind":"fax","id":"<box>"}'.

```sh
neopbx fax box-create --name NAME [flags]
```

| Flag | What it is |
|---|---|
| `--name NAME` | the box's name (required) |
| `--kind user\|department\|shared` | who reads it |
| `--department DEPARTMENT` | the department it belongs to |
| `--extension EXTENSION` | the owner's extension, for a user's box |
| `--number NUMBER` | its internal number, empty for none |
| `--fax-number FAX_NUMBER` | its outside number in E.164, the caller ID of faxes sent from it |
| `--station-id STATION_ID` | the number sent as its own, up to 20 of digits, + and spaces |
| `--header HEADER` | the line at the top of each page sent |
| `--mail-to A,B` | addresses that get every received fax as a PDF, comma separated |
| `--mail-members` | mail received faxes to the people who read the box too |
| `--members A,B` | the accounts that read a shared box, comma separated ids |

Needs the permission fax.edit; changes something, so the token needs read and write access. Calls `POST /api/fax/boxes`.

```sh
neopbx fax box-create --name Office --kind department --number 888 --fax-number +493023125088 --mail-to office@example.com
```

### neopbx fax box-delete

Delete a fax box with its faxes.

```sh
neopbx fax box-delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the box's id, from neopbx fax box-list |

Needs the permission fax.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/fax/boxes/{id}`.

```sh
neopbx fax box-delete 3 --yes
```

### neopbx fax box-list

List the fax boxes you see.

```sh
neopbx fax box-list [flags]
```

| Flag | What it is |
|---|---|
| `--kind user\|department\|shared` | only boxes of this kind |
| `--department DEPARTMENT` | only this department's boxes |
| `--sendable` | only the boxes you may send from |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs a signed-in account; only reads. Calls `GET /api/fax/boxes`.

```sh
neopbx fax box-list
neopbx fax box-list --kind shared
neopbx fax box-list --sendable
```

### neopbx fax box-show

Show one fax box.

```sh
neopbx fax box-show <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the box's id, from neopbx fax box-list |

Needs a signed-in account; only reads. Calls `GET /api/fax/boxes/{id}`.

```sh
neopbx fax box-show 3
```

### neopbx fax box-update

Change a fax box. Give only what changes.

```sh
neopbx fax box-update <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the box's id, from neopbx fax box-list |

| Flag | What it is |
|---|---|
| `--name NAME` | the box's name |
| `--kind user\|department\|shared` | who reads it |
| `--department DEPARTMENT` | the department it belongs to |
| `--extension EXTENSION` | the owner's extension, for a user's box |
| `--number NUMBER` | its internal number, empty for none |
| `--fax-number FAX_NUMBER` | its outside number in E.164, the caller ID of faxes sent from it |
| `--station-id STATION_ID` | the number sent as its own, up to 20 of digits, + and spaces |
| `--header HEADER` | the line at the top of each page sent |
| `--mail-to A,B` | addresses that get every received fax as a PDF, comma separated |
| `--mail-members` | mail received faxes to the people who read the box too |
| `--members A,B` | the accounts that read a shared box, comma separated ids |

Needs the permission fax.edit; changes something, so the token needs read and write access. Calls `PATCH /api/fax/boxes/{id}`.

```sh
neopbx fax box-update 3 --header "Fernhill IT"
```

### neopbx fax cancel

Cancel a fax that waits to be sent.

```sh
neopbx fax cancel <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the fax's id, from neopbx fax list |

Needs a signed-in account; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `POST /api/faxes/{id}/cancel`.

```sh
neopbx fax cancel 18 --yes
```

### neopbx fax delete

Delete a fax with its PDF.

```sh
neopbx fax delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the fax's id, from neopbx fax list |

Needs a signed-in account; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/faxes/{id}`.

```sh
neopbx fax delete 17 --yes
```

### neopbx fax delete-many

Delete several faxes at once, all or none.

```sh
neopbx fax delete-many --ids A,B [flags]
```

| Flag | What it is |
|---|---|
| `--ids A,B` | the faxes' ids, comma separated (required) |

Needs a signed-in account; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `POST /api/faxes/delete`.

```sh
neopbx fax delete-many --ids 17,18,19 --yes
```

### neopbx fax detection-list

List the DIDs that listen for fax machines.

```sh
neopbx fax detection-list [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission number.view; only reads. Calls `GET /api/fax/detection`.

```sh
neopbx fax detection-list
```

### neopbx fax detection-remove

Stop a DID listening for fax machines.

```sh
neopbx fax detection-remove <did> [flags]
```

| Argument | What it is |
|---|---|
| `<did>` | the DID's id, from neopbx dids list |

Needs the permission number.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/fax/detection/{did}`.

```sh
neopbx fax detection-remove 4 --yes
```

### neopbx fax detection-set

Let a DID listen for fax machines and send them to a box.

Calls to the DID are answered and checked for a fax machine's calling tone first; everything else goes to the DID's own destination.

```sh
neopbx fax detection-set <did> --box BOX [flags]
```

| Argument | What it is |
|---|---|
| `<did>` | the DID's id, from neopbx dids list |

| Flag | What it is |
|---|---|
| `--box BOX` | the box faxes go to (required) |

Needs the permission number.edit; changes something, so the token needs read and write access. Calls `PUT /api/fax/detection/{did}`.

```sh
neopbx fax detection-set 4 --box 3
```

### neopbx fax download

Save a fax as PDF.

Opening a received fax marks it read for the people who read its box. Write it to a file with -o.

```sh
neopbx fax download <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the fax's id, from neopbx fax list |

| Flag | What it is |
|---|---|
| `--download DOWNLOAD` | 1 asks for the file as an attachment |

Needs a signed-in account; only reads. Calls `GET /api/faxes/{id}/document`.

```sh
neopbx fax download 17 -o fax-17.pdf
```

### neopbx fax limits

Show what a file to send may be.

```sh
neopbx fax limits [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/fax/limits`.

```sh
neopbx fax limits
```

### neopbx fax list

List the faxes of the boxes you see, newest first.

```sh
neopbx fax list [flags]
```

| Flag | What it is |
|---|---|
| `--box BOX` | only this box's faxes |
| `--direction in\|out` | received or sent faxes |
| `--status receiving\|received\|queued\|sending\|sent\|failed\|cancelled` | only faxes in this state |
| `--unread` | only received faxes nobody opened |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs a signed-in account; only reads. Calls `GET /api/faxes`.

```sh
neopbx fax list --box 3 --direction in
neopbx fax list --status failed --all
```

### neopbx fax mail

Show the settings of mail to fax and the last reading of the mailbox.

```sh
neopbx fax mail [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/fax/mail-to-fax`.

```sh
neopbx fax mail
```

### neopbx fax mail-address

Show the address you send faxes by mail to, with your secret.

```sh
neopbx fax mail-address [flags]
```

Needs a signed-in account; only reads; the answer holds secrets. Calls `GET /api/fax/mail-to-fax/me`.

```sh
neopbx fax mail-address
```

### neopbx fax mail-check

Sign in to the fax mailbox with the stored settings and open its folder.

```sh
neopbx fax mail-check [flags]
```

Needs the permission server.config; changes something, so the token needs read and write access. Calls `POST /api/fax/mail-to-fax/check`.

```sh
neopbx fax mail-check
```

### neopbx fax mail-new-secret

Make a new secret for your faxes by mail; the old one stops working.

```sh
neopbx fax mail-new-secret [flags]
```

Needs a signed-in account; changes something, so the token needs read and write access; the answer holds secrets. Calls `POST /api/fax/mail-to-fax/me/secret`.

```sh
neopbx fax mail-new-secret
```

### neopbx fax mail-set

Change the settings of mail to fax. Give only what changes.

A mail becomes a fax only when it comes from the address of an account that reads a fax box and has an extension, and when the receiving mail server's checks (--authserv-id) or the person's secret prove the address. A new host, port, security or user name needs the password again.

```sh
neopbx fax mail-set [flags]
```

| Flag | What it is |
|---|---|
| `--enabled` | read the mailbox and send its mails as faxes |
| `--host HOST` | the IMAP server |
| `--port N` | the IMAP port: 993 for TLS, 143 for STARTTLS |
| `--security tls\|starttls` | how the connection is encrypted |
| `--username USERNAME` | the mailbox's user name |
| `--password-stdin` | read the password from standard input (its first line), so it stays out of the command line |
| `--password-fd N` | read the password from the open file descriptor N, 3 or higher (its first line) |
| `--password PASSWORD` | the mailbox's password; prefer --password-stdin |
| `--folder FOLDER` | the folder to read, INBOX by default |
| `--address ADDRESS` | the mailbox's address, such as fax@example.com |
| `--number-in address\|subject` | where the fax number is |
| `--authserv-id AUTHSERV_ID` | the receiving server's name in its Authentication-Results header; empty trusts none |
| `--secrets` | a person's secret in the address proves their mails |
| `--cover` | the mail's text becomes the cover page |
| `--max-per-hour N` | the most faxes a person sends by mail in an hour |
| `--poll-seconds N` | how often the mailbox is read |
| `--delete` | delete handled mails; false only marks them read |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PATCH /api/fax/mail-to-fax`.

```sh
neopbx fax mail-set --host imap.example.com --username fax@example.com --password-stdin --address fax@example.com --authserv-id mx.example.com --enabled
neopbx fax mail-set --enabled=false
```

### neopbx fax mark-read

Mark a received fax read.

```sh
neopbx fax mark-read <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the fax's id, from neopbx fax list |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `POST /api/faxes/{id}/read`.

```sh
neopbx fax mark-read 17
```

### neopbx fax retry

Send a fax that failed or was cancelled again.

```sh
neopbx fax retry <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the fax's id, from neopbx fax list |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `POST /api/faxes/{id}/retry`.

```sh
neopbx fax retry 18
```

### neopbx fax send

Send a PDF or an image as a fax.

The file becomes fax pages on the server before anything is stored. The fax goes out through the outbound rules with your extension's rights and the box's number, and is tried again as the fax settings say; to a fax box of this server it arrives at once.

```sh
neopbx fax send --box BOX --number NUMBER --file PATH [flags]
```

| Flag | What it is |
|---|---|
| `--box BOX` | the box it goes out from (required) |
| `--number NUMBER` | the recipient's number, or the internal number of a fax box (required) |
| `--recipient-name RECIPIENT_NAME` | the recipient's name, for the cover page |
| `--subject SUBJECT` | the subject |
| `--note NOTE` | a note on the cover page |
| `--cover` | put a cover page first |
| `--file PATH` | the file to upload |

Needs a signed-in account; changes something, so the token needs read and write access. Calls `POST /api/faxes`.

```sh
neopbx fax send --box 3 --number 030 23125950 --file invoice.pdf
neopbx fax send --box 3 --number +493023125950 --cover --subject Offer --file offer.png
```

### neopbx fax settings

Show the fax settings.

```sh
neopbx fax settings [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/fax/settings`.

```sh
neopbx fax settings
```

### neopbx fax settings-set

Change the fax settings. Give only what changes.

```sh
neopbx fax settings-set [flags]
```

| Flag | What it is |
|---|---|
| `--ecm` | error correction |
| `--min-rate 2400\|4800\|7200\|9600\|12000\|14400` | the lowest speed in bit/s |
| `--max-rate 2400\|4800\|7200\|9600\|12000\|14400` | the highest speed in bit/s |
| `--t38` | use T.38 where the trunk and the other end offer it |
| `--adapter-t38` | T.38 on analogue adapters |
| `--resolution fine\|normal` | the resolution of pages sent |
| `--retention-days N` | delete faxes older than this, 0 keeps them |
| `--max-upload-bytes N` | the largest file to send |
| `--max-pages N` | the most pages of a file to send |
| `--attempts N` | how often a fax is tried |
| `--retry-minutes N` | the pause between tries |
| `--detect-seconds N` | how long fax detection listens |
| `--cover-template COVER_TEMPLATE` | the cover page's text with placeholders; empty for the built-in one |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PATCH /api/fax/settings`.

```sh
neopbx fax settings-set --attempts 5 --retry-minutes 10
neopbx fax settings-set --t38=false
```

### neopbx fax show

Show one fax.

```sh
neopbx fax show <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the fax's id, from neopbx fax list |

Needs a signed-in account; only reads. Calls `GET /api/faxes/{id}`.

```sh
neopbx fax show 17
```
