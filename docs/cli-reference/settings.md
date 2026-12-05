## settings

Server settings: sign-in, sessions and the lockout.

### neopbx settings accounts

Show the sign-in settings: second factor, sessions, lockout, the console's allow list.

Changing them needs a step-up in the browser (Settings, Sign-in), which API tokens cannot do.

```sh
neopbx settings accounts [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/settings/accounts`.

```sh
neopbx settings accounts
neopbx settings accounts --value session_idle_seconds
```

### neopbx settings mail

Show the mail settings: server, connection, sender and which security notices go out.

The password is never shown; password_set says whether one is stored. Changing the settings needs a step-up in the browser (Settings, Mail), which API tokens cannot do.

```sh
neopbx settings mail [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/settings/mail`.

```sh
neopbx settings mail
neopbx settings mail --value configured
```

### neopbx settings mail-outbox

List the mail queue, newest first: what was sent, what waits and what failed.

A mail is tried up to eight times over about a day. Rows stay 30 days.

```sh
neopbx settings mail-outbox [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission server.config; only reads. Calls `GET /api/settings/mail/outbox`.

```sh
neopbx settings mail-outbox
neopbx settings mail-outbox --all --json
```

### neopbx settings mail-test

Send a test mail now and show the mail server's refusal if there is one.

Without --to the mail goes to the address of the account the token acts as.

```sh
neopbx settings mail-test [flags]
```

| Flag | What it is |
|---|---|
| `--to TO` | the address to send the test mail to |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `POST /api/settings/mail/test`.

```sh
neopbx settings mail-test --to it@example.com
```
