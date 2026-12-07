## mail-templates

The texts of the mails the server sends, per mail and language.

### neopbx mail-templates list

List the mails the server sends, with how many texts are changed.

```sh
neopbx mail-templates list [flags]
```

| Flag | What it is |
|---|---|
| `--lang LANG` | the language, the server's default when left out |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission server.config; only reads. Calls `GET /api/mail-templates`.

```sh
neopbx mail-templates list --lang de
```

### neopbx mail-templates preview

Lay a mail out with sample values, with texts that are not saved yet.

```sh
neopbx mail-templates preview <name> --texts JSON [flags]
```

| Argument | What it is |
|---|---|
| `<name>` | the mail |

| Flag | What it is |
|---|---|
| `--lang LANG` | the language |
| `--texts JSON` | texts to try, as JSON; {} for the saved ones (required) |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `POST /api/mail-templates/{name}/preview`.

```sh
neopbx mail-templates preview welcome --lang de --texts '{}' --value subject
```

### neopbx mail-templates reset

Take back every changed text of a mail in one language.

```sh
neopbx mail-templates reset <name> [flags]
```

| Argument | What it is |
|---|---|
| `<name>` | the mail |

| Flag | What it is |
|---|---|
| `--lang LANG` | the language |

Needs the permission server.config; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/mail-templates/{name}`.

```sh
neopbx mail-templates reset welcome --lang de --yes
```

### neopbx mail-templates show

Show a mail's texts with their defaults and variables.

```sh
neopbx mail-templates show <name> [flags]
```

| Argument | What it is |
|---|---|
| `<name>` | the mail, from neopbx mail-templates list |

| Flag | What it is |
|---|---|
| `--lang LANG` | the language |

Needs the permission server.config; only reads. Calls `GET /api/mail-templates/{name}`.

```sh
neopbx mail-templates show welcome --lang de
```

### neopbx mail-templates update

Change a mail's texts in one language; an empty text goes back to the default.

```sh
neopbx mail-templates update <name> --texts JSON [flags]
```

| Argument | What it is |
|---|---|
| `<name>` | the mail |

| Flag | What it is |
|---|---|
| `--lang LANG` | the language |
| `--texts JSON` | the texts by key, as JSON (required) |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PUT /api/mail-templates/{name}`.

```sh
neopbx mail-templates update welcome --lang de --texts '{"server.mail.welcome.subject": "Willkommen bei Fernhill"}'
```
