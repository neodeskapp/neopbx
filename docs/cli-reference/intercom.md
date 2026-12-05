## intercom

Intercom: the code that calls an extension and lets it answer by itself.

### neopbx intercom set

Change the intercom settings.

```sh
neopbx intercom set [flags]
```

| Flag | What it is |
|---|---|
| `--code CODE` | * or # and one to three digits, dialled before an extension's number |
| `--scope off\|department\|everyone` | who may call whom over intercom |

Needs the permission ringgroup.edit; changes something, so the token needs read and write access. Calls `PATCH /api/intercom/settings`.

```sh
neopbx intercom set --code '*9' --scope department
```

### neopbx intercom show

Show the intercom code and who may call whom.

```sh
neopbx intercom show [flags]
```

Needs the permission ringgroup.view; only reads. Calls `GET /api/intercom/settings`.

```sh
neopbx intercom show
```
