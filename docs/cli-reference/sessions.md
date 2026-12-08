## sessions

Console sign-ins: the browsers an account is signed in on.

### neopbx sessions all

List active browser sessions you may manage.

```sh
neopbx sessions all [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs the permission account.sessions; only reads. Calls `GET /api/sessions`.

```sh
neopbx sessions all
```

### neopbx sessions end

Sign an account out on one browser.

```sh
neopbx sessions end <id> <session_id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the account's id, from neopbx users list |
| `<session_id>` | the session's id, from neopbx sessions list |

Needs the permission account.sessions; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; changes who may do what. Calls `DELETE /api/users/{id}/sessions/{session_id}`.

```sh
neopbx sessions end 15 3f2a9c0d41b7e8a6 --yes
```

### neopbx sessions end-all

Sign an account out on every browser.

Its API tokens keep working: revoke them with neopbx api-tokens revoke, or disable the account.

```sh
neopbx sessions end-all <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the account's id, from neopbx users list |

Needs the permission account.sessions; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given; changes who may do what. Calls `DELETE /api/users/{id}/sessions`.

```sh
neopbx sessions end-all 15 --yes
```

### neopbx sessions list

List the browsers an account is signed in on.

Your own sessions are not listed for API tokens: see Signed-in browsers in the console.

```sh
neopbx sessions list <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the account's id, from neopbx users list |

Needs the permission account.sessions; only reads. Calls `GET /api/users/{id}/sessions`.

```sh
neopbx sessions list 15
```
