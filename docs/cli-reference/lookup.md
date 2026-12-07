## lookup

Lookup providers: the systems the server asks who a number belongs to, NeoDesk first.

### neopbx lookup add

Add a lookup provider.

A provider from a template takes its mapping and sign-in unless flags name them. The secret is bound to the address's host.

```sh
neopbx lookup add --name NAME --base-url BASE_URL [flags]
```

| Flag | What it is |
|---|---|
| `--name NAME` | what people see next to a contact the provider found (required) |
| `--template TEMPLATE` | the template to start from: neodesk, rest_json or custom |
| `--enabled` | whether calls are looked up there |
| `--base-url BASE_URL` | the provider's address; https, or http when private networks are allowed (required) |
| `--auth-kind none\|api_key\|bearer\|basic` | how the server signs in |
| `--auth-header AUTH_HEADER` | the header that carries an API key |
| `--auth-query AUTH_QUERY` | the query parameter that carries an API key, instead of a header |
| `--auth-username AUTH_USERNAME` | the user name of basic authentication |
| `--secret-stdin` | read the secret from standard input (its first line), so it stays out of the command line |
| `--secret-fd N` | read the secret from the open file descriptor N, 3 or higher (its first line) |
| `--secret SECRET` | the API key, token or password; "" removes it |
| `--allowed-networks A,B` | private addresses and networks the provider may be in |
| `--departments A,B` | department ids whose calls use the provider; none for all |
| `--timeout-ms N` | how long one request may take, 200 to 10000 |
| `--cache-seconds N` | how long an answer is kept, 0 to 3600 |
| `--log-calls` | send the journal request when a call ends |
| `--mapping JSON` | the requests and paths as JSON (docs/lookup.md) |

Needs the permission integration.edit; changes something, so the token needs read and write access. Calls `POST /api/lookup/providers`.

```sh
printf '%s' "$NEODESK_TOKEN" | neopbx lookup add --name NeoDesk --template neodesk --base-url https://desk.example.com --secret-stdin
```

### neopbx lookup change

Change a lookup provider; only the flags given change.

A new address needs the secret again.

```sh
neopbx lookup change <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the provider's id, from neopbx lookup list |

| Flag | What it is |
|---|---|
| `--name NAME` | what people see next to a contact the provider found |
| `--enabled` | whether calls are looked up there |
| `--base-url BASE_URL` | the provider's address; https, or http when private networks are allowed |
| `--auth-kind none\|api_key\|bearer\|basic` | how the server signs in |
| `--auth-header AUTH_HEADER` | the header that carries an API key |
| `--auth-query AUTH_QUERY` | the query parameter that carries an API key, instead of a header |
| `--auth-username AUTH_USERNAME` | the user name of basic authentication |
| `--secret-stdin` | read the secret from standard input (its first line), so it stays out of the command line |
| `--secret-fd N` | read the secret from the open file descriptor N, 3 or higher (its first line) |
| `--secret SECRET` | the API key, token or password; "" removes it |
| `--allowed-networks A,B` | private addresses and networks the provider may be in |
| `--departments A,B` | department ids whose calls use the provider; none for all |
| `--timeout-ms N` | how long one request may take, 200 to 10000 |
| `--cache-seconds N` | how long an answer is kept, 0 to 3600 |
| `--log-calls` | send the journal request when a call ends |
| `--mapping JSON` | the requests and paths as JSON (docs/lookup.md) |

Needs the permission integration.edit; changes something, so the token needs read and write access. Calls `PATCH /api/lookup/providers/{id}`.

```sh
neopbx lookup change 1 --enabled false
neopbx lookup change 2 --log-calls true --departments 1,3
```

### neopbx lookup create-contact

Make a contact at a lookup provider for a number nobody knows.

```sh
neopbx lookup create-contact <id> --number NUMBER [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the provider's id, from neopbx lookup list |

| Flag | What it is |
|---|---|
| `--number NUMBER` | the contact's number as people dial it (required) |
| `--first-name FIRST_NAME` | the first name |
| `--last-name LAST_NAME` | the last name |
| `--company COMPANY` | the company |
| `--email EMAIL` | the e-mail address |

Needs the permission lookup.search; changes something, so the token needs read and write access. Calls `POST /api/lookup/providers/{id}/contacts`.

```sh
neopbx lookup create-contact 2 --number 03023125799 --first-name Pia --last-name Krause --company 'Krause Bau'
```

### neopbx lookup get

Show one lookup provider with its mapping and what it did lately.

```sh
neopbx lookup get <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the provider's id, from neopbx lookup list |

Needs the permission integration.view; only reads. Calls `GET /api/lookup/providers/{id}`.

```sh
neopbx lookup get 1
neopbx lookup get 1 --value status
```

### neopbx lookup list

List the lookup providers in their order.

Secrets are never shown, only whether one is set.

```sh
neopbx lookup list [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission integration.view; only reads. Calls `GET /api/lookup/providers`.

```sh
neopbx lookup list
```

### neopbx lookup order

Put the lookup providers in an order; the first that knows a number names it.

```sh
neopbx lookup order --ids A,B [flags]
```

| Flag | What it is |
|---|---|
| `--ids A,B` | every provider's id, in the new order (required) |

Needs the permission integration.edit; changes something, so the token needs read and write access. Calls `PUT /api/lookup/providers/order`.

```sh
neopbx lookup order --ids 2,1
```

### neopbx lookup remove

Remove a lookup provider.

```sh
neopbx lookup remove <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the provider's id, from neopbx lookup list |

Needs the permission integration.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/lookup/providers/{id}`.

```sh
neopbx lookup remove 2 --yes
```

### neopbx lookup search

Search the lookup providers of your departments for contacts.

```sh
neopbx lookup search --q Q [flags]
```

| Flag | What it is |
|---|---|
| `--q Q` | two to 100 characters of a name or company (required) |
| `--per-provider N` | how many contacts each provider may answer, up to 25 |

Needs the permission lookup.search; only reads. Calls `GET /api/lookup/search`.

```sh
neopbx lookup search --q vogel
neopbx lookup search --q vogel --per-provider 5
```

### neopbx lookup templates

List the shipped lookup templates with their mapping.

```sh
neopbx lookup templates [flags]
```

Needs the permission integration.view; only reads. Calls `GET /api/lookup/templates`.

```sh
neopbx lookup templates
neopbx lookup templates --value mapping
```

### neopbx lookup test

Ask a lookup provider about a number, with every request it took.

Skips the cache and works on a provider that is off.

```sh
neopbx lookup test <id> --number NUMBER [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the provider's id, from neopbx lookup list |

| Flag | What it is |
|---|---|
| `--number NUMBER` | the number as people dial it (required) |

Needs the permission integration.edit; changes something, so the token needs read and write access. Calls `POST /api/lookup/providers/{id}/test`.

```sh
neopbx lookup test 1 --number '+49 30 23125700'
neopbx lookup test 1 --number 03023125700 --value requests
```
