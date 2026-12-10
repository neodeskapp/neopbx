## oidc

Sign-in through OpenID Connect identity providers: the providers and their settings.

### neopbx oidc add

Add an OpenID Connect provider.

PKCE is on unless --use-pkce false is given. Rules that give a system role need the owner's token.

```sh
neopbx oidc add --name NAME --issuer-url ISSUER_URL --client-id CLIENT_ID [flags]
```

| Flag | What it is |
|---|---|
| `--name NAME` | the text of the sign-in button (required) |
| `--enabled` | whether the sign-in page offers the provider |
| `--position N` | order of the sign-in buttons, lowest first |
| `--issuer-url ISSUER_URL` | the provider's issuer; https, or http when private networks are allowed (required) |
| `--client-id CLIENT_ID` | the client ID the provider gave (required) |
| `--client-secret-stdin` | read the client secret from standard input (its first line), so it stays out of the command line |
| `--client-secret-fd N` | read the client secret from the open file descriptor N, 3 or higher (its first line) |
| `--client-secret CLIENT_SECRET` | the client secret the provider gave; "" removes it |
| `--scopes SCOPES` | scopes separated by spaces; openid is always sent |
| `--use-pkce` | PKCE with S256 (on by default) |
| `--authorization-url AUTHORIZATION_URL` | an authorization endpoint that wins over discovery |
| `--token-url TOKEN_URL` | a token endpoint that wins over discovery |
| `--userinfo-url USERINFO_URL` | a userinfo endpoint that wins over discovery |
| `--jwks-url JWKS_URL` | a key set address that wins over discovery |
| `--end-session-url END_SESSION_URL` | a sign-out endpoint that wins over discovery |
| `--allowed-networks A,B` | private addresses and networks the server may reach the provider in |
| `--claim-username CLAIM_USERNAME` | the claim of the username |
| `--claim-email CLAIM_EMAIL` | the claim of the e-mail address |
| `--claim-name CLAIM_NAME` | the claim of the display name |
| `--claim-groups CLAIM_GROUPS` | the claim of the groups |
| `--auto-provision` | make an account at the first sign-in |
| `--link-by-email` | link the local account with the person's verified e-mail address |
| `--default-department DEFAULT_DEPARTMENT` | the department id of people no rule matches |
| `--default-role DEFAULT_ROLE` | the department role of people no rule matches |
| `--group-map JSON` | rules as JSON: [{"group":"...","role":"...","department_id":"..."}] |
| `--sign-out-at-provider` | send the browser to the provider's sign-out after the console's |
| `--fresh-sign-in-days N` | make accounts sign in at the provider again within this many days, else their passkeys, sessions and tokens stop; 0 is off |

Needs the permission integration.edit; changes something, so the token needs read and write access; changes who may do what. Calls `POST /api/settings/oidc/providers`.

```sh
printf '%s' "$SECRET" | neopbx oidc add --name 'Fernhill Login' --issuer-url https://login.example.com/realms/fernhill --client-id neopbx --client-secret-stdin --enabled true
```

### neopbx oidc change

Change an OpenID Connect provider; only the flags given change.

```sh
neopbx oidc change <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the provider's id, from neopbx oidc list |

| Flag | What it is |
|---|---|
| `--name NAME` | the text of the sign-in button |
| `--enabled` | whether the sign-in page offers the provider |
| `--position N` | order of the sign-in buttons, lowest first |
| `--issuer-url ISSUER_URL` | the provider's issuer; https, or http when private networks are allowed |
| `--client-id CLIENT_ID` | the client ID the provider gave |
| `--client-secret-stdin` | read the client secret from standard input (its first line), so it stays out of the command line |
| `--client-secret-fd N` | read the client secret from the open file descriptor N, 3 or higher (its first line) |
| `--client-secret CLIENT_SECRET` | the client secret the provider gave; "" removes it |
| `--scopes SCOPES` | scopes separated by spaces; openid is always sent |
| `--use-pkce` | PKCE with S256 (on by default) |
| `--authorization-url AUTHORIZATION_URL` | an authorization endpoint that wins over discovery |
| `--token-url TOKEN_URL` | a token endpoint that wins over discovery |
| `--userinfo-url USERINFO_URL` | a userinfo endpoint that wins over discovery |
| `--jwks-url JWKS_URL` | a key set address that wins over discovery |
| `--end-session-url END_SESSION_URL` | a sign-out endpoint that wins over discovery |
| `--allowed-networks A,B` | private addresses and networks the server may reach the provider in |
| `--claim-username CLAIM_USERNAME` | the claim of the username |
| `--claim-email CLAIM_EMAIL` | the claim of the e-mail address |
| `--claim-name CLAIM_NAME` | the claim of the display name |
| `--claim-groups CLAIM_GROUPS` | the claim of the groups |
| `--auto-provision` | make an account at the first sign-in |
| `--link-by-email` | link the local account with the person's verified e-mail address |
| `--default-department DEFAULT_DEPARTMENT` | the department id of people no rule matches |
| `--default-role DEFAULT_ROLE` | the department role of people no rule matches |
| `--group-map JSON` | rules as JSON: [{"group":"...","role":"...","department_id":"..."}] |
| `--sign-out-at-provider` | send the browser to the provider's sign-out after the console's |
| `--fresh-sign-in-days N` | make accounts sign in at the provider again within this many days, else their passkeys, sessions and tokens stop; 0 is off |

Needs the permission integration.edit; changes something, so the token needs read and write access; changes who may do what. Calls `PATCH /api/settings/oidc/providers/{id}`.

```sh
neopbx oidc change 1 --enabled false
neopbx oidc change 1 --group-map '[{"group":"phone-admins","role":"manager","department_id":"1"}]'
```

### neopbx oidc discover

Read a provider's discovery document and keys without saving anything.

```sh
neopbx oidc discover --issuer-url ISSUER_URL [flags]
```

| Flag | What it is |
|---|---|
| `--issuer-url ISSUER_URL` | the provider's issuer; https, or http when private networks are allowed (required) |
| `--authorization-url AUTHORIZATION_URL` | an authorization endpoint that wins over discovery |
| `--token-url TOKEN_URL` | a token endpoint that wins over discovery |
| `--userinfo-url USERINFO_URL` | a userinfo endpoint that wins over discovery |
| `--jwks-url JWKS_URL` | a key set address that wins over discovery |
| `--end-session-url END_SESSION_URL` | a sign-out endpoint that wins over discovery |
| `--allowed-networks A,B` | private addresses and networks the server may reach the provider in |

Needs the permission integration.edit; changes something, so the token needs read and write access. Calls `POST /api/settings/oidc/discover`.

```sh
neopbx oidc discover --issuer-url https://login.example.com/realms/fernhill
```

### neopbx oidc get

Show one OpenID Connect provider, its callback address and whether it has a sign-in icon.

```sh
neopbx oidc get <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the provider's id, from neopbx oidc list |

Needs the permission integration.view; only reads. Calls `GET /api/settings/oidc/providers/{id}`.

```sh
neopbx oidc get 1
neopbx oidc get 1 --value redirect_url
```

### neopbx oidc icon

Download a provider's sign-in button icon (use --output).

```sh
neopbx oidc icon <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the provider's id, from neopbx oidc list |

Needs the permission integration.view; only reads. Calls `GET /api/settings/oidc/providers/{id}/icon`.

```sh
neopbx oidc icon 1 --output icon.svg
```

### neopbx oidc list

List the OpenID Connect providers in sign-in button order.

Client secrets are never shown, only whether one is set.

```sh
neopbx oidc list [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission integration.view; only reads. Calls `GET /api/settings/oidc/providers`.

```sh
neopbx oidc list
neopbx oidc list --value redirect_url
```

### neopbx oidc options

Show what the sign-in page offers: the enabled providers and whether the directory signs in.

```sh
neopbx oidc options [flags]
```

Needs no token; only reads. Calls `GET /api/auth/sign-in-options`.

```sh
neopbx oidc options
```

### neopbx oidc remove

Remove an OpenID Connect provider no account signs in through.

```sh
neopbx oidc remove <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the provider's id, from neopbx oidc list |

Needs the permission integration.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; changes who may do what. Calls `DELETE /api/settings/oidc/providers/{id}`.

```sh
neopbx oidc remove 2 --yes
```

### neopbx oidc remove-icon

Remove a provider's sign-in button icon.

```sh
neopbx oidc remove-icon <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the provider's id, from neopbx oidc list |

Needs the permission integration.edit; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; changes who may do what. Calls `DELETE /api/settings/oidc/providers/{id}/icon`.

```sh
neopbx oidc remove-icon 1 --yes
```

### neopbx oidc set-icon

Upload a sign-in button icon as SVG, PNG or WebP, up to 128 KiB.

```sh
neopbx oidc set-icon <id> --file PATH [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the provider's id, from neopbx oidc list |

| Flag | What it is |
|---|---|
| `--file PATH` | the file to upload |

Needs the permission integration.edit; changes something, so the token needs read and write access; changes who may do what. Calls `PUT /api/settings/oidc/providers/{id}/icon`.

```sh
neopbx oidc set-icon 1 --file icon.svg
```
