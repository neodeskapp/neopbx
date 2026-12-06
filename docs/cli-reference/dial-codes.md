## dial-codes

The dial codes phones use to start features, such as *32 for do not disturb.

### neopbx dial-codes list

List the dial codes.

```sh
neopbx dial-codes list [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/feature-codes`.

```sh
neopbx dial-codes list
```

### neopbx dial-codes set

Change a dial code or switch it on or off.

```sh
neopbx dial-codes set <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the code's id, from neopbx dial-codes list |

| Flag | What it is |
|---|---|
| `--code CODE` | what phones dial: * or # and up to seven more of 0-9, * and # |
| `--enabled` | false switches the code off |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PATCH /api/feature-codes/{id}`.

```sh
neopbx dial-codes set 3 --code "*78"
neopbx dial-codes set 6 --enabled false
```
