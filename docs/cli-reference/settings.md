## settings

Server settings: general, network for calls, appearance, sign-in.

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

### neopbx settings appearance

Show the console's appearance: product name, theme, accents, pictures and themes.

```sh
neopbx settings appearance [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/settings/appearance`.

```sh
neopbx settings appearance
neopbx settings appearance --value themes
```

### neopbx settings appearance-set

Change the console's appearance. Give only what changes.

Colours that break the console's contrast rule are refused with the pair that fails.

```sh
neopbx settings appearance-set [flags]
```

| Flag | What it is |
|---|---|
| `--app-name APP_NAME` | the product name; empty for NeoPBX |
| `--app-description APP_DESCRIPTION` | a short description of the console |
| `--footer-text FOOTER_TEXT` | the line under the navigation |
| `--theme-mode light\|dark\|system` | the console's default theme |
| `--theme-id THEME_ID` | the theme in use, from neopbx settings appearance; empty for the built-in one |
| `--accent-light ACCENT_LIGHT` | the accent on the light theme, #rrggbb; empty for the theme's own |
| `--accent-dark ACCENT_DARK` | the accent on the dark theme, #rrggbb; empty for the theme's own |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PATCH /api/settings/appearance`.

```sh
neopbx settings appearance-set --app-name 'Fernhill Phone' --accent-light '#0b5c2e'
```

### neopbx settings general

Show the general settings: server name, default language, time zone, formats.

```sh
neopbx settings general [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/settings/general`.

```sh
neopbx settings general
neopbx settings general --value time_zone
```

### neopbx settings general-set

Change the general settings. Give only what changes; each applies right away.

```sh
neopbx settings general-set [flags]
```

| Flag | What it is |
|---|---|
| `--server-name SERVER_NAME` | a name for this server, shown on the sign-in page |
| `--default-language DEFAULT_LANGUAGE` | the language of a request that names none (de, en) |
| `--time-zone TIME_ZONE` | the server's time zone (Europe/Berlin) |
| `--default-formats DEFAULT_FORMATS` | the locale for dates and numbers of accounts that chose none (de-DE); empty for the language's |
| `--default-clock DEFAULT_CLOCK` | 12h, 24h, or empty for what the formats say |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PATCH /api/settings/general`.

```sh
neopbx settings general-set --time-zone Europe/Berlin --default-language de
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

### neopbx settings network

Show the network settings for calls: SIP ports, audio ports, external address, local networks.

Automatic local networks list the server addresses Asterisk uses to rewrite private audio addresses for calls outside your local networks.

```sh
neopbx settings network [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/settings/network`.

```sh
neopbx settings network
neopbx settings network --value automatic_local_networks
```

### neopbx settings network-set

Change the network settings for calls. Give only what changes.

The server checks the values, saves them and applies Asterisk's configuration at once. The SIP ports, the external address and the local networks take effect after a restart of Asterisk: the answer's apply.restart_needed says so; run neopbx pbx restart.

```sh
neopbx settings network-set [flags]
```

| Flag | What it is |
|---|---|
| `--sip-port N` | SIP over UDP and TCP |
| `--sip-tls-port N` | SIP over TLS |
| `--rtp-port-start N` | the first UDP port for audio |
| `--rtp-port-end N` | the last UDP port for audio |
| `--external-address EXTERNAL_ADDRESS` | the public IPv4 address or host name with an IPv4 address (empty clears it) |
| `--local-networks A,B` | networks in CIDR form that reach the server without NAT |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PATCH /api/settings/network`.

```sh
neopbx settings network-set --external-address 203.0.113.10 --local-networks 192.168.10.0/24,10.0.0.0/8
```

### neopbx settings picture-remove

Remove an uploaded logo or the favicon; the console shows NeoPBX's again.

```sh
neopbx settings picture-remove <kind> [flags]
```

| Argument | What it is |
|---|---|
| `<kind>` | logo, logo_dark or favicon |

Needs the permission server.config; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/settings/appearance/files/{kind}`.

```sh
neopbx settings picture-remove logo_dark --yes
```

### neopbx settings picture-upload

Upload a logo or the favicon.

Logos: SVG, PNG, JPEG or WebP up to 512 KiB. The favicon: SVG or PNG up to 128 KiB. SVG files with scripts or outside links are refused with those parts named.

```sh
neopbx settings picture-upload <kind> --content-type image/svg+xml|image/png|image/jpeg|image/webp --data-base64 DATA_BASE64 [flags]
```

| Argument | What it is |
|---|---|
| `<kind>` | logo, logo_dark or favicon |

| Flag | What it is |
|---|---|
| `--content-type image/svg+xml\|image/png\|image/jpeg\|image/webp` | the file's type (required) |
| `--data-base64 DATA_BASE64` | the file in base64 (required) |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PUT /api/settings/appearance/files/{kind}`.

```sh
neopbx settings picture-upload logo --content-type image/svg+xml --data-base64 "$(base64 -w0 logo.svg)"
```

### neopbx settings push-relay

Show the mobile push relay settings and delivery status.

```sh
neopbx settings push-relay [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/settings/push-relay`.

### neopbx settings push-relay-set

Change the mobile push relay settings.

```sh
neopbx settings push-relay-set [flags]
```

| Flag | What it is |
|---|---|
| `--mode MODE` | default, off or own |
| `--relay-url RELAY_URL` | HTTPS origin of your relay |
| `--register` | register this server with the relay now |
| `--registration-key-stdin` | read the registration key from standard input (its first line), so it stays out of the command line |
| `--registration-key-fd N` | read the registration key from the open file descriptor N, 3 or higher (its first line) |
| `--registration-key REGISTRATION_KEY` | registration key for a closed relay |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PATCH /api/settings/push-relay`.

```sh
neopbx settings push-relay-set --mode off
neopbx settings push-relay-set --mode own --relay-url https://relay.example.com --register true --registration-key-stdin
```

### neopbx settings theme-create

Make a theme from the colours of a light and a dark palette.

Every colour of both palettes as #rrggbb; neopbx settings appearance --value builtin shows the built-in ones to start from.

```sh
neopbx settings theme-create --name NAME --light JSON --dark JSON [flags]
```

| Flag | What it is |
|---|---|
| `--name NAME` | the theme's name (required) |
| `--light JSON` | the light palette as JSON (required) |
| `--dark JSON` | the dark palette as JSON (required) |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `POST /api/settings/appearance/themes`.

```sh
neopbx settings theme-create --name Fernhill --light "$(cat light.json)" --dark "$(cat dark.json)"
```

### neopbx settings theme-delete

Delete a theme that is not in use.

```sh
neopbx settings theme-delete <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the theme's id, from neopbx settings appearance |

Needs the permission server.config; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/settings/appearance/themes/{id}`.

```sh
neopbx settings theme-delete 3 --yes
```

### neopbx settings theme-update

Change a theme's name or colours.

```sh
neopbx settings theme-update <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the theme's id, from neopbx settings appearance |

| Flag | What it is |
|---|---|
| `--name NAME` | the theme's name |
| `--light JSON` | the light palette as JSON |
| `--dark JSON` | the dark palette as JSON |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PATCH /api/settings/appearance/themes/{id}`.

```sh
neopbx settings theme-update 3 --name 'Fernhill green'
```
